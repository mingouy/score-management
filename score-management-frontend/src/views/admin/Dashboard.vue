<template>
  <div>
    <el-row :gutter="20">
      <el-col :span="6"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #e6f7ff; color: #1890ff"><el-icon size="28"><User /></el-icon></div>
        <div class="stat-value">{{ stats.userCount }}</div>
        <div class="stat-label">总用户数</div>
      </el-card></el-col>
      <el-col :span="6"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #fff7e6; color: #fa8c16"><el-icon size="28"><Avatar /></el-icon></div>
        <div class="stat-value">{{ stats.studentCount }}</div>
        <div class="stat-label">学生总数</div>
      </el-card></el-col>
      <el-col :span="6"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #f6ffed; color: #52c41a"><el-icon size="28"><School /></el-icon></div>
        <div class="stat-value">{{ stats.courseCount }}</div>
        <div class="stat-label">课程总数</div>
      </el-card></el-col>
      <el-col :span="6"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #fff0f6; color: #eb2f96"><el-icon size="28"><WarningFilled /></el-icon></div>
        <div class="stat-value">{{ stats.pendingAppealCount }}</div>
        <div class="stat-label">待处理申诉</div>
      </el-card></el-col>
    </el-row>

    <el-card style="margin-top: 20px; margin-bottom: 20px">
      <div style="display: flex; align-items: center; gap: 12px">
        <span style="font-weight: bold">数据管理</span>
        <el-button type="warning" :loading="initLoading" @click="handleInitData">生成测试数据（每班每学期≥5门课）</el-button>
      </div>
    </el-card>

    <el-row :gutter="20">
      <el-col :span="8"><el-card>
        <template #header><span>系统概况</span></template>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="管理员">{{ stats.adminCount }} 人</el-descriptions-item>
          <el-descriptions-item label="教师">{{ stats.teacherCount }} 人</el-descriptions-item>
          <el-descriptions-item label="学生">{{ stats.studentCount }} 人</el-descriptions-item>
          <el-descriptions-item label="学院">{{ stats.collegeCount }} 个</el-descriptions-item>
          <el-descriptions-item label="专业">{{ stats.majorCount }} 个</el-descriptions-item>
          <el-descriptions-item label="班级">{{ stats.clazzCount }} 个</el-descriptions-item>
          <el-descriptions-item label="课程">{{ stats.courseCount }} 门</el-descriptions-item>
          <el-descriptions-item label="学期">{{ stats.semesterCount }} 个</el-descriptions-item>
          <el-descriptions-item label="成绩记录">{{ stats.scoreCount }} 条</el-descriptions-item>
        </el-descriptions>
      </el-card></el-col>
      <el-col :span="16"><el-card>
        <template #header><span>快捷操作</span></template>
        <el-row :gutter="12">
          <el-col :span="8" v-for="item in quickActions" :key="item.path">
            <el-card shadow="hover" style="text-align: center; cursor: pointer; margin-bottom: 12px" @click="$router.push(item.path)">
              <el-icon :size="24" :style="{ color: item.color }"><component :is="item.icon" /></el-icon>
              <div style="margin-top: 8px; font-size: 13px">{{ item.label }}</div>
            </el-card>
          </el-col>
        </el-row>
      </el-card></el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { get, post } from '../../api/request'

const stats = ref({})
const initLoading = ref(false)
const quickActions = [
  { label: '用户管理', path: '/admin/user', icon: 'User', color: '#1890ff' },
  { label: '学院管理', path: '/admin/college', icon: 'School', color: '#52c41a' },
  { label: '专业管理', path: '/admin/major', icon: 'Reading', color: '#fa8c16' },
  { label: '班级管理', path: '/admin/clazz', icon: 'Notebook', color: '#722ed1' },
  { label: '课程管理', path: '/admin/course', icon: 'CopyDocument', color: '#13c2c2' },
  { label: '学期管理', path: '/admin/semester', icon: 'Calendar', color: '#eb2f96' },
  { label: '授课管理', path: '/admin/teacherCourse', icon: 'EditPen', color: '#fa541c' },
  { label: '成绩总览', path: '/admin/score', icon: 'DataAnalysis', color: '#2f54eb' },
  { label: '申诉处理', path: '/admin/appeal', icon: 'WarningFilled', color: '#f5222d' },
]

onMounted(async () => { fetchStats() })

async function fetchStats() {
  const res = await get('/dashboard/admin')
  stats.value = res.data
}

async function handleInitData() {
  initLoading.value = true
  try {
    const res = await post('/data/init')
    const d = res.data || {}
    ElMessage.success(`数据扩充完成！新增授课 ${d.tcAdded} 条，成绩 ${d.scoreAdded} 条`)
    fetchStats()
  } catch (e) {}
  initLoading.value = false
}
</script>

<style scoped>
.stat-icon { display: inline-flex; width: 56px; height: 56px; align-items: center; justify-content: center; border-radius: 12px; margin-bottom: 10px; }
.stat-value { font-size: 28px; font-weight: bold; color: #333; }
.stat-label { font-size: 13px; color: #999; margin-top: 4px; }
</style>
