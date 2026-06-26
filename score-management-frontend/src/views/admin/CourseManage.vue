<template>
  <div>
    <el-card>
      <div style="margin-bottom: 16px; display: flex; gap: 12px">
        <el-input v-model="keyword" placeholder="搜索课程名称/编号" style="width: 240px" clearable @clear="search" />
        <el-button type="primary" @click="search">搜索</el-button>
        <el-button type="success" @click="showDialog()">新增课程</el-button>
      </div>
      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="courseName" label="课程名称" />
        <el-table-column prop="courseNo" label="课程编号" />
        <el-table-column prop="credit" label="学分" width="80" />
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑课程' : '新增课程'" width="400px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="课程名称" prop="courseName">
          <el-input v-model="form.courseName" />
        </el-form-item>
        <el-form-item label="课程编号" prop="courseNo">
          <el-input v-model="form.courseNo" />
        </el-form-item>
        <el-form-item label="学分" prop="credit">
          <el-input-number v-model="form.credit" :min="0.5" :max="10" :step="0.5" />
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
import { getCoursePage, addCourse, updateCourse, deleteCourse } from '../../api/course'

const keyword = ref('')
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const isEdit = ref(false)
const formRef = ref(null)
const form = reactive({ id: null, courseName: '', courseNo: '', credit: 3 })
const rules = {
  courseName: [{ required: true, message: '请输入课程名称', trigger: 'blur' }],
  courseNo: [{ required: true, message: '请输入课程编号', trigger: 'blur' }],
  credit: [{ required: true, message: '请输入学分', trigger: 'blur' }]
}

onMounted(() => fetchData())

async function fetchData() {
  loading.value = true
  const res = await getCoursePage({ pageNum: pageNum.value, pageSize: pageSize.value, keyword: keyword.value })
  tableData.value = res.data.records
  total.value = res.data.total
  loading.value = false
}

function search() { pageNum.value = 1; fetchData() }

function showDialog(row) {
  isEdit.value = !!row
  if (row) { form.id = row.id; form.courseName = row.courseName; form.courseNo = row.courseNo; form.credit = row.credit }
  else { form.id = null; form.courseName = ''; form.courseNo = ''; form.credit = 3 }
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  try {
    if (isEdit.value) await updateCourse(form)
    else await addCourse(form)
    ElMessage.success('操作成功')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
}

async function handleDelete(id) {
  try {
    await deleteCourse(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch (e) {}
}
</script>
