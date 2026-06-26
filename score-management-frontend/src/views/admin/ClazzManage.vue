<template>
  <div>
    <el-card>
      <div style="margin-bottom: 16px; display: flex; gap: 12px; flex-wrap: wrap">
        <el-input v-model="keyword" placeholder="搜索班级名称" style="width: 200px" clearable @clear="search" />
        <el-select v-model="majorFilter" placeholder="所属专业" style="width: 200px" clearable @change="search">
          <el-option v-for="m in majorList" :key="m.id" :label="m.majorName" :value="m.id" />
        </el-select>
        <el-button type="primary" @click="search">搜索</el-button>
        <el-button type="success" @click="showDialog()">新增班级</el-button>
      </div>
      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="clazzName" label="班级名称" />
        <el-table-column label="所属专业">
          <template #default="{ row }">{{ getMajorName(row.majorId) }}</template>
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑班级' : '新增班级'" width="400px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="班级名称" prop="clazzName">
          <el-input v-model="form.clazzName" />
        </el-form-item>
        <el-form-item label="所属专业" prop="majorId">
          <el-select v-model="form.majorId" style="width: 100%">
            <el-option v-for="m in majorList" :key="m.id" :label="m.majorName" :value="m.id" />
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
import { getClazzPage, addClazz, updateClazz, deleteClazz } from '../../api/clazz'
import { getMajorList } from '../../api/major'

const majorList = ref([])
const keyword = ref('')
const majorFilter = ref(null)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const isEdit = ref(false)
const formRef = ref(null)
const form = reactive({ id: null, clazzName: '', majorId: null })
const rules = {
  clazzName: [{ required: true, message: '请输入班级名称', trigger: 'blur' }],
  majorId: [{ required: true, message: '请选择专业', trigger: 'change' }]
}

function getMajorName(id) { const m = majorList.value.find(x => x.id === id); return m ? m.majorName : id }

onMounted(async () => {
  const res = await getMajorList()
  majorList.value = res.data
  fetchData()
})

async function fetchData() {
  loading.value = true
  const res = await getClazzPage({ pageNum: pageNum.value, pageSize: pageSize.value, keyword: keyword.value, majorId: majorFilter.value })
  tableData.value = res.data.records
  total.value = res.data.total
  loading.value = false
}

function search() { pageNum.value = 1; fetchData() }

function showDialog(row) {
  isEdit.value = !!row
  if (row) { form.id = row.id; form.clazzName = row.clazzName; form.majorId = row.majorId }
  else { form.id = null; form.clazzName = ''; form.majorId = null }
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  try {
    if (isEdit.value) await updateClazz(form)
    else await addClazz(form)
    ElMessage.success('操作成功')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
}

async function handleDelete(id) {
  try {
    await deleteClazz(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch (e) {}
}
</script>
