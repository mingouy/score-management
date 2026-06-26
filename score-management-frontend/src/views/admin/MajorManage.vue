<template>
  <div>
    <el-card>
      <div style="margin-bottom: 16px; display: flex; gap: 12px; flex-wrap: wrap">
        <el-input v-model="keyword" placeholder="搜索专业名称" style="width: 200px" clearable @clear="search" />
        <el-select v-model="collegeFilter" placeholder="所属学院" style="width: 200px" clearable @change="search">
          <el-option v-for="c in collegeList" :key="c.id" :label="c.collegeName" :value="c.id" />
        </el-select>
        <el-button type="primary" @click="search">搜索</el-button>
        <el-button type="success" @click="showDialog()">新增专业</el-button>
      </div>
      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="majorName" label="专业名称" />
        <el-table-column label="所属学院" width="150">
          <template #default="{ row }">{{ getCollegeName(row.collegeId) }}</template>
        </el-table-column>
        <el-table-column label="操作" width="200">
          <template #default="{ row }">
            <el-button size="small" @click="showDialog(row)">编辑</el-button>
            <el-popconfirm title="确定删除?" @confirm="handleDelete(row.id)">
              <template #reference>
                <el-button size="small" type="danger">删除</el-button>
              </template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
        v-model:current-page="pageNum" v-model:page-size="pageSize" :total="total"
        layout="total, prev, pager, next" style="margin-top: 16px; justify-content: flex-end" @current-change="fetchData"
      />
    </el-card>

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑专业' : '新增专业'" width="400px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="专业名称" prop="majorName">
          <el-input v-model="form.majorName" />
        </el-form-item>
        <el-form-item label="所属学院" prop="collegeId">
          <el-select v-model="form.collegeId" style="width: 100%">
            <el-option v-for="c in collegeList" :key="c.id" :label="c.collegeName" :value="c.id" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSave">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getMajorPage, addMajor, updateMajor, deleteMajor } from '../../api/major'
import { getCollegeList } from '../../api/college'

const collegeList = ref([])
const keyword = ref('')
const collegeFilter = ref(null)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const isEdit = ref(false)
const formRef = ref(null)
const form = reactive({ id: null, majorName: '', collegeId: null })
const rules = {
  majorName: [{ required: true, message: '请输入专业名称', trigger: 'blur' }],
  collegeId: [{ required: true, message: '请选择学院', trigger: 'change' }]
}

function getCollegeName(id) { const c = collegeList.value.find(x => x.id === id); return c ? c.collegeName : id }

onMounted(async () => {
  const res = await getCollegeList()
  collegeList.value = res.data
  fetchData()
})

async function fetchData() {
  loading.value = true
  const res = await getMajorPage({ pageNum: pageNum.value, pageSize: pageSize.value, keyword: keyword.value, collegeId: collegeFilter.value })
  tableData.value = res.data.records
  total.value = res.data.total
  loading.value = false
}

function search() { pageNum.value = 1; fetchData() }

function showDialog(row) {
  isEdit.value = !!row
  if (row) { form.id = row.id; form.majorName = row.majorName; form.collegeId = row.collegeId }
  else { form.id = null; form.majorName = ''; form.collegeId = null }
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  try {
    if (isEdit.value) await updateMajor(form)
    else await addMajor(form)
    ElMessage.success('操作成功')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
}

async function handleDelete(id) {
  try {
    await deleteMajor(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch (e) {}
}
</script>
