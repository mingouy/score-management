<template>
  <div class="page-container">
    <el-card>
      <div class="search-bar">
        <el-input v-model="searchForm.keyword" placeholder="请输入课程名称/编号" style="width: 240px" clearable />
        <el-button type="primary" @click="getList">查询</el-button>
        <el-button @click="resetSearch">重置</el-button>
        <el-button type="success" style="margin-left: auto" @click="handleAdd">新增课程</el-button>
      </div>

      <el-table :data="tableData" border stripe style="width: 100%; margin-top: 15px">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="courseName" label="课程名称" />
        <el-table-column prop="courseNo" label="课程编号" width="150" />
        <el-table-column prop="credit" label="学分" width="100" />
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="scope">
            <el-button size="small" type="primary" link @click="handleEdit(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" link @click="handleDelete(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
          v-model:current-page="pagination.pageNum"
          v-model:page-size="pagination.pageSize"
          :total="pagination.total"
          style="margin-top: 15px; justify-content: flex-end"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="getList"
          @current-change="getList"
      />
    </el-card>

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="500px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="课程名称" prop="courseName">
          <el-input v-model="form.courseName" placeholder="请输入课程名称" />
        </el-form-item>
        <el-form-item label="课程编号" prop="courseNo">
          <el-input v-model="form.courseNo" placeholder="请输入课程编号" />
        </el-form-item>
        <el-form-item label="学分" prop="credit">
          <el-input-number v-model="form.credit" :min="0.5" :max="10" :step="0.5" style="width: 100%" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getCoursePage, addCourse, updateCourse, deleteCourse } from '../../api/course'

const formRef = ref()
const tableData = ref([])
const dialogVisible = ref(false)
const dialogTitle = ref('新增课程')
const isEdit = ref(false)

const searchForm = reactive({
  keyword: ''
})

const pagination = reactive({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const form = reactive({
  id: null,
  courseName: '',
  courseNo: '',
  credit: 2
})

const rules = {
  courseName: [{ required: true, message: '请输入课程名称', trigger: 'blur' }],
  courseNo: [{ required: true, message: '请输入课程编号', trigger: 'blur' }],
  credit: [{ required: true, message: '请输入学分', trigger: 'blur' }]
}

const getList = () => {
  getCoursePage({ ...pagination, ...searchForm }).then(res => {
    tableData.value = res.data.records
    pagination.total = res.data.total
  })
}

const resetSearch = () => {
  searchForm.keyword = ''
  pagination.pageNum = 1
  getList()
}

const handleAdd = () => {
  isEdit.value = false
  dialogTitle.value = '新增课程'
  form.id = null
  form.courseName = ''
  form.courseNo = ''
  form.credit = 2
  dialogVisible.value = true
}

const handleEdit = (row) => {
  isEdit.value = true
  dialogTitle.value = '编辑课程'
  form.id = row.id
  form.courseName = row.courseName
  form.courseNo = row.courseNo
  form.credit = row.credit
  dialogVisible.value = true
}

const submitForm = () => {
  formRef.value.validate((valid) => {
    if (!valid) return
    const api = isEdit.value ? updateCourse : addCourse
    api(form).then(() => {
      ElMessage.success(isEdit.value ? '修改成功' : '新增成功')
      dialogVisible.value = false
      getList()
    })
  })
}

const handleDelete = (row) => {
  ElMessageBox.confirm('确定要删除该课程吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    deleteCourse(row.id).then(() => {
      ElMessage.success('删除成功')
      getList()
    })
  })
}

onMounted(() => {
  getList()
})
</script>

<style scoped>
.page-container { padding: 0; }
.search-bar { display: flex; gap: 10px; align-items: center; }
</style>