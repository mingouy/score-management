<template>
  <div class="login-container">
    <div class="login-card">
      <div class="login-header">
        <h2>高校学生成绩管理系统</h2>
        <p class="subtitle">Student Score Management System</p>
      </div>
      <el-form :model="form" :rules="rules" ref="formRef" label-width="0">
        <el-form-item prop="username">
          <el-input v-model="form.username" placeholder="请输入账号" size="large" prefix-icon="User" />
        </el-form-item>
        <el-form-item prop="password">
          <el-input v-model="form.password" type="password" show-password placeholder="请输入密码" size="large" prefix-icon="Lock" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleLogin" :loading="loading" style="width: 100%; height: 44px; font-size: 16px">
            {{ loading ? '登录中...' : '登 录' }}
          </el-button>
        </el-form-item>
      </el-form>
      <div class="test-accounts">
        <p class="test-title">测试账号（密码统一 123456）</p>
        <div class="account-item" @click="quickFill('admin', '123456')">
          <el-tag type="danger" size="small">管理员</el-tag>
          <span>admin</span>
        </div>
        <div class="account-item" @click="quickFill('teacher01', '123456')">
          <el-tag type="primary" size="small">教师</el-tag>
          <span>teacher01</span>
        </div>
        <div class="account-item" @click="quickFill('202400001', '123456')">
          <el-tag type="success" size="small">学生</el-tag>
          <span>202400001</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { login } from '../../api/auth'
import { useUserStore } from '../../store/user'

const router = useRouter()
const store = useUserStore()
const formRef = ref(null)
const loading = ref(false)

const form = reactive({ username: '', password: '' })
const rules = {
  username: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}

function quickFill(username, password) {
  form.username = username
  form.password = password
}

async function handleLogin() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  loading.value = true
  try {
    const res = await login(form)
    store.setUserInfo(res.data)
    const paths = { 1: '/admin/dashboard', 2: '/teacher/dashboard', 3: '/student/dashboard' }
    router.push(paths[res.data.role] || '/')
    ElMessage.success('登录成功，欢迎回来！')
  } catch (e) {
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-container {
  height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
}
.login-card {
  width: 420px;
  padding: 40px;
  background: #fff;
  border-radius: 12px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}
.login-header { text-align: center; margin-bottom: 30px; }
.login-header h2 { margin: 0; color: #1a1a2e; font-size: 24px; }
.subtitle { color: #999; font-size: 13px; margin-top: 6px; }
.test-accounts { border-top: 1px solid #eee; padding-top: 16px; }
.test-title { color: #999; font-size: 12px; margin: 0 0 10px; }
.account-item { display: flex; align-items: center; gap: 8px; padding: 6px 10px; cursor: pointer; border-radius: 4px; font-size: 13px; }
.account-item:hover { background: #f5f7fa; }
</style>
