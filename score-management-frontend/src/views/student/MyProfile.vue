<template>
  <el-card>
    <h3 style="margin-bottom: 20px">个人信息</h3>
    <el-form :model="form" :rules="rules" ref="formRef" label-width="120px" v-loading="loading" style="max-width: 480px">
      <el-form-item label="学号">
        <el-input v-model="form.studentNo" disabled />
      </el-form-item>
      <el-form-item label="登录账号">
        <el-input :model-value="store.userInfo.username" disabled />
      </el-form-item>
      <el-form-item label="姓名" prop="name">
        <el-input v-model="form.name" placeholder="请输入真实姓名" />
      </el-form-item>
      <el-form-item label="性别" prop="gender">
        <el-radio-group v-model="form.gender">
          <el-radio value="男">男</el-radio>
          <el-radio value="女">女</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="班级">
        <el-input :model-value="form.clazzName" disabled />
      </el-form-item>
      <el-form-item label="入学年份">
        <el-input-number v-model="form.enrollmentYear" :min="2020" :max="2030" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" :loading="saving" @click="handleSave">保存修改</el-button>
      </el-form-item>
    </el-form>
  </el-card>
  <el-card style="margin-top: 20px">
    <h3 style="margin-bottom: 20px">修改密码</h3>
    <el-form :model="pwdForm" :rules="pwdRules" ref="pwdFormRef" label-width="120px" style="max-width: 480px">
      <el-form-item label="新密码" prop="newPassword">
        <el-input v-model="pwdForm.newPassword" type="password" show-password placeholder="请输入新密码" />
      </el-form-item>
      <el-form-item label="确认密码" prop="confirmPassword">
        <el-input v-model="pwdForm.confirmPassword" type="password" show-password placeholder="请再次输入新密码" />
      </el-form-item>
      <el-form-item>
        <el-button type="warning" :loading="pwdSaving" @click="handleChangePwd">修改密码</el-button>
      </el-form-item>
    </el-form>
  </el-card>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getStudentInfo, updateStudentInfo } from '../../api/student'
import { resetUserPassword } from '../../api/user'
import { useUserStore } from '../../store/user'

const store = useUserStore()
const loading = ref(false)
const saving = ref(false)
const formRef = ref(null)
const form = reactive({ studentNo: '', name: '', gender: '男', enrollmentYear: 2024, clazzName: '' })
const rules = {
  name: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  gender: [{ required: true, message: '请选择性别', trigger: 'change' }]
}

const pwdForm = reactive({ newPassword: '', confirmPassword: '' })
const pwdSaving = ref(false)
const pwdFormRef = ref(null)
const pwdRules = {
  newPassword: [{ required: true, message: '请输入新密码', trigger: 'blur' }, { min: 6, message: '密码至少6位', trigger: 'blur' }],
  confirmPassword: [{ required: true, message: '请确认新密码', trigger: 'blur' }]
}

onMounted(async () => {
  loading.value = true
  try {
    const res = await getStudentInfo()
    if (res.data) {
      form.studentNo = res.data.studentNo || ''
      form.name = res.data.name || store.userInfo.name || ''
      form.gender = res.data.gender || '男'
      form.enrollmentYear = res.data.enrollmentYear || 2024
      form.clazzName = res.data.clazzName || ''
    }
  } catch (e) {}
  loading.value = false
})

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  saving.value = true
  try {
    await updateStudentInfo({
      name: form.name,
      gender: form.gender,
      enrollmentYear: form.enrollmentYear
    })
    const info = { ...store.userInfo, name: form.name }
    store.setUserInfo(info)
    ElMessage.success('保存成功')
  } catch (e) {}
  saving.value = false
}

async function handleChangePwd() {
  const valid = await pwdFormRef.value.validate().catch(() => false)
  if (!valid) return
  if (pwdForm.newPassword !== pwdForm.confirmPassword) {
    ElMessage.error('两次密码输入不一致')
    return
  }
  pwdSaving.value = true
  try {
    await resetUserPassword(store.userInfo.userId)
    ElMessage.success('密码已重置为123456，请重新登录')
    store.logout()
    window.location.href = '/#/login'
  } catch (e) {}
  pwdSaving.value = false
}
</script>
