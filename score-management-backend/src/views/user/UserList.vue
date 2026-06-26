<template>
  <div class="page-container">
    <el-card>
      <div class="search-bar">
        <el-input v-model="searchForm.keyword" placeholder="账号/姓名" style="width: 180px" clearable />
        <el-select v-model="searchForm.role" placeholder="角色" style="width: 120px" clearable>
          <el-option label="管理员" :value="1" />
          <el-option label="教师" :value="2" />
          <el-option label="学生" :value="3" />
        </el-select>
        <el-select v-model="searchForm.status" placeholder="状态" style="width: 120px" clearable>
          <el-option label="正常" :value="1" />
          <el-option label="禁用" :value="0" />
        </el-select>
        <el-button type="primary" @click="getList">查询</el-button>
        <el-button @click="resetSearch">重置</el-button>
        <el-button type="success" style="margin-left: auto" @click="handleAdd">新增用户</el-button>
      </div>

      <el-table :data="tableData" border stripe style="width: 100%; margin-top: 15px">
        <el-table-column prop="id" label="ID" width="60" />
        <el-table-column prop="username" label="账号" width="130" />
        <el-table-column prop="name" label="姓名" width="100" />
        <el-table-column prop="roleName" label="角色" width="80" />
        <el-table-column prop="studentNo" label="学号" width="130" v-if="searchForm.role === 3 || !searchForm.role" />
        <el-table-column prop="clazzName" label="班级" width="130" v-if="searchForm.role === 3 || !searchForm.role" />
        <el-table-column label="状态" width="80">
          <template #default="scope">
            <el-tag :type="scope.row.status === 1 ? 'success' : 'danger'">
              {{ scope.row.status === 1 ? '正常' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="scope">
            <el-button size="small" type="primary" link @click="handleEdit(scope.row)">编辑</el-button>
            <el-button size="small" :type="scope.row.status === 1 ? 'warning' : 'success'" link @click="handleSwitchStatus(scope.row)">
              {{ scope.row.status === 1 ? '禁用' : '启用' }}
            </el-button>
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

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="550px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="账号" prop="username">
          <el-input v-model="form.username" :disabled="isEdit" placeholder="请输入账号" />
        </el-form-item>
        <el-form-item label="姓名" prop="name">
          <el-input v-model="form.name" placeholder="请输入姓名" />
        </el-form-item>
        <el-form-item label="角色" prop="role">
          <el-select v-model="form.role" placeholder="请选择角色" style="width: 100%" @change="roleChange">
            <el-option label="管理员" :value="1" />
            <el-option label="教师" :value="2" />
            <el-option label="学生" :value="3" />
          </el-select>
        </el-form-item>

        <!-- 学生专属字段 -->
        <template v-if="form.role === 3">
          <el-form-item label="学号" prop="studentNo">
            <el-input v-model="form.studentNo" placeholder="请输入学号" />
          </el-form-item>
          <el-form-item label="班级" prop="clazzId">
            <el-select v-model="form.clazzId" placeholder="请选择班级" style="width: 100%">
              <el-option v-for="item in clazzList" :key="item.id" :label="item.clazzName" :value="item.id" />
            </el-select>
          </el-form-item>
          <el-form-item label="性别" prop="gender">
            <el-radio-group v-model="form.gender">
              <el-radio value="男">男</el-radio>
              <el-radio value="女">女</el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="入学年份" prop="enrollmentYear">
            <el-input v-model="form.enrollmentYear" type="number" placeholder="请输入入学年份" />
          </el-form-item>
        </template>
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
import { getUserPage, addUser, updateUser, deleteUser, switchUserStatus } from '../../api/user'
import { getClazzList } from '../../api/clazz'

const formRef = ref()
const tableData = ref([])
const clazzList = ref([])
const dialogVisible = ref(false)
const dialogTitle = ref('新增用户')
const isEdit = ref(false)

const searchForm = reactive({
  keyword: '',
  role: null,
  status: null
})

const pagination = reactive({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const form = reactive({
  id: null,
  username: '',
  name: '',
  role: null,
  studentNo: '',
  clazzId: null,
  gender: '男',
  enrollmentYear: 2024
})

const rules = {
  username: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  name: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  role: [{ required: true, message: '请选择角色', trigger: 'change' }]
}

const getClazzOptions = () => {
  getClazzList().then(res => {
    clazzList.value = res.data
  })
}

const getList = () => {
  getUserPage({ ...pagination, ...searchForm }).then(res => {
    tableData.value = res.data.records
    pagination.total = res.data.total
  })
}

const resetSearch = () => {
  searchForm.keyword = ''
  searchForm.role = null
  searchForm.status = null
  pagination.pageNum = 1
  getList()
}

const roleChange = () => {
  // 切换角色清空学生字段
  if (form.role !== 3) {
    form.studentNo = ''
    form.clazzId = null
    form.gender = '男'
    form.enrollmentYear = null
  }
}

const handleAdd = () => {
  isEdit.value = false
  dialogTitle.value = '新增用户'
  Object.assign(form, { id: null, username: '', name: '', role: null, studentNo: '', clazzId: null, gender: '男', enrollmentYear: 2024 })
  dialogVisible.value = true
}

const handleEdit = (row) => {
  isEdit.value = true
  dialogTitle.value = '编辑用户'
  Object.assign(form, row)
  dialogVisible.value = true
}

const submitForm = () => {
  formRef.value.validate((valid) => {
    if (!valid) return
    const api = isEdit.value ? updateUser : addUser
    api(form).then(() => {
      ElMessage.success(isEdit.value ? '修改成功' : '新增成功')
      dialogVisible.value = false
      getList()
    })
  })
}

const handleSwitchStatus = (row) => {
  const text = row.status === 1 ? '禁用' : '启用'
  ElMessageBox.confirm(`确定要${text}该用户吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    switchUserStatus(row.id, row.status === 1 ? 0 : 1).then(() => {
      ElMessage.success(`${text}成功`)
      getList()
    })
  })
}

const handleDelete = (row) => {
  ElMessageBox.confirm('确定要删除该用户吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    deleteUser(row.id).then(() => {
      ElMessage.success('删除成功')
      getList()
    })
  })
}

onMounted(() => {
  getClazzOptions()
  getList()
})
</script>

<style scoped>
.page-container { padding: 0; }
.search-bar { display: flex; gap: 10px; align-items: center; }
</style>