<template>
  <div>
    <el-card>
      <div style="margin-bottom: 16px; display: flex; gap: 12px; flex-wrap: wrap">
        <el-input v-model="keyword" placeholder="搜索账号/姓名" style="width: 200px" clearable @clear="search" />
        <el-select v-model="roleFilter" placeholder="角色" style="width: 120px" clearable @change="search">
          <el-option label="管理员" :value="1" />
          <el-option label="教师" :value="2" />
          <el-option label="学生" :value="3" />
        </el-select>
        <el-select v-model="statusFilter" placeholder="状态" style="width: 120px" clearable @change="search">
          <el-option label="正常" :value="1" />
          <el-option label="禁用" :value="0" />
        </el-select>
        <el-button type="primary" @click="search">搜索</el-button>
        <el-button type="success" @click="showDialog()">新增用户</el-button>
      </div>
      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="60" />
        <el-table-column prop="username" label="账号" width="120" />
        <el-table-column prop="name" label="姓名" width="100" />
        <el-table-column label="角色" width="80">
          <template #default="{ row }">
            <el-tag :type="row.role === 1 ? 'danger' : row.role === 2 ? 'primary' : 'success'" size="small">{{ row.roleName }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="80">
          <template #default="{ row }">
            <el-switch :model-value="row.status === 1" @change="toggleStatus(row)" />
          </template>
        </el-table-column>
        <el-table-column prop="studentNo" label="学号" width="120" />
        <el-table-column prop="clazzName" label="班级" />
        <el-table-column prop="gender" label="性别" width="60" />
        <el-table-column label="操作" width="280">
          <template #default="{ row }">
            <el-button size="small" @click="showDialog(row)">编辑</el-button>
            <el-popconfirm title="确定重置密码为123456？" @confirm="handleResetPassword(row.id)">
              <template #reference>
                <el-button size="small" type="warning">重置密码</el-button>
              </template>
            </el-popconfirm>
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

    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑用户' : '新增用户'" width="500px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="账号" prop="username">
          <el-input v-model="form.username" :disabled="isEdit" />
        </el-form-item>
        <el-form-item label="姓名" prop="name">
          <el-input v-model="form.name" />
        </el-form-item>
        <el-form-item label="角色" prop="role">
          <el-select v-model="form.role" style="width: 100%" :disabled="isEdit" @change="onRoleChange">
            <el-option label="管理员" :value="1" />
            <el-option label="教师" :value="2" />
            <el-option label="学生" :value="3" />
          </el-select>
        </el-form-item>
        <el-form-item v-if="!isEdit" label="初始密码">
          <el-input :model-value="'123456'" disabled>
            <template #append><el-tag size="small" type="info">默认密码</el-tag></template>
          </el-input>
        </el-form-item>
        <template v-if="form.role === 3">
          <el-form-item label="学号" prop="studentNo">
            <el-input v-model="form.studentNo" />
          </el-form-item>
          <el-form-item label="班级" prop="clazzId">
            <el-select v-model="form.clazzId" style="width: 100%">
              <el-option v-for="c in clazzList" :key="c.id" :label="c.clazzName" :value="c.id" />
            </el-select>
          </el-form-item>
          <el-form-item label="性别" prop="gender">
            <el-select v-model="form.gender" style="width: 100%">
              <el-option label="男" value="男" />
              <el-option label="女" value="女" />
            </el-select>
          </el-form-item>
          <el-form-item label="入学年份" prop="enrollmentYear">
            <el-input-number v-model="form.enrollmentYear" :min="2020" :max="2030" />
          </el-form-item>
        </template>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="saving" @click="handleSave">{{ isEdit ? '保存' : '创建' }}</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getUserPage, addUser, updateUser, deleteUser, switchUserStatus, resetUserPassword } from '../../api/user'
import { getClazzList } from '../../api/clazz'

const clazzList = ref([])
const keyword = ref('')
const roleFilter = ref(null)
const statusFilter = ref(null)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const isEdit = ref(false)
const formRef = ref(null)

const saving = ref(false)

const form = reactive({
  id: null, username: '', name: '', role: 3, studentNo: '', clazzId: null, gender: '男', enrollmentYear: 2024
})

function onRoleChange() {
  if (form.role !== 3) {
    form.studentNo = ''; form.clazzId = null; form.gender = '男'; form.enrollmentYear = 2024
  }
}
const rules = {
  username: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  name: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  role: [{ required: true, message: '请选择角色', trigger: 'change' }],
  studentNo: [{ required: true, message: '请输入学号', trigger: 'blur' }],
  clazzId: [{ required: true, message: '请选择班级', trigger: 'change' }]
}

onMounted(async () => {
  const res = await getClazzList()
  clazzList.value = res.data
  fetchData()
})

async function fetchData() {
  loading.value = true
  const res = await getUserPage({ pageNum: pageNum.value, pageSize: pageSize.value, keyword: keyword.value, role: roleFilter.value, status: statusFilter.value })
  tableData.value = res.data.records
  total.value = res.data.total
  loading.value = false
}

function search() { pageNum.value = 1; fetchData() }

function showDialog(row) {
  isEdit.value = !!row
  if (row) {
    form.id = row.id; form.username = row.username; form.name = row.name; form.role = row.role
    form.studentNo = row.studentNo || ''; form.clazzId = row.clazzId; form.gender = row.gender || '男'
    form.enrollmentYear = row.enrollmentYear || 2024
  } else {
    form.id = null; form.username = ''; form.name = ''; form.role = 3
    form.studentNo = ''; form.clazzId = null; form.gender = '男'; form.enrollmentYear = 2024
  }
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  saving.value = true
  try {
    if (isEdit.value) await updateUser(form)
    else await addUser(form)
    ElMessage.success(isEdit.value ? '用户信息已更新' : '用户创建成功')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
  saving.value = false
}

async function handleDelete(id) {
  try {
    await deleteUser(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch (e) {}
}

async function toggleStatus(row) {
  try {
    const newStatus = row.status === 1 ? 0 : 1
    await switchUserStatus(row.id, newStatus)
    ElMessage.success(newStatus === 1 ? '账号已启用' : '账号已禁用')
    fetchData()
  } catch (e) {}
}

async function handleResetPassword(id) {
  try {
    await resetUserPassword(id)
    ElMessage.success('密码已重置为 123456')
  } catch (e) {}
}
</script>
