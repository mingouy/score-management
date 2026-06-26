<template>
  <div>
    <el-row :gutter="20">
      <el-col :span="8"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #e6f7ff; color: #1890ff"><el-icon size="28"><Document /></el-icon></div>
        <div class="stat-value">{{ stats.scoreCount }}</div>
        <div class="stat-label">已有成绩</div>
      </el-card></el-col>
      <el-col :span="8"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #fff7e6; color: #fa8c16"><el-icon size="28"><WarningFilled /></el-icon></div>
        <div class="stat-value">{{ stats.appealCount }}</div>
        <div class="stat-label">申诉记录</div>
      </el-card></el-col>
      <el-col :span="8"><el-card shadow="hover" style="text-align: center">
        <div class="stat-icon" style="background: #fff0f6; color: #eb2f96"><el-icon size="28">{{ stats.pendingAppealCount > 0 ? 'Clock' : 'CircleCheck' }}</el-icon></div>
        <div class="stat-value">{{ stats.pendingAppealCount }}</div>
        <div class="stat-label">待处理申诉</div>
      </el-card></el-col>
    </el-row>

    <el-card style="margin-top: 20px">
      <template #header><span>快捷操作</span></template>
      <el-row :gutter="12">
        <el-col :span="8">
          <el-card shadow="hover" style="text-align: center; cursor: pointer" @click="$router.push('/student/scores')">
            <el-icon :size="24" color="#1890ff"><Document /></el-icon>
            <div style="margin-top: 8px">成绩查询</div>
          </el-card>
        </el-col>
        <el-col :span="8">
          <el-card shadow="hover" style="text-align: center; cursor: pointer" @click="$router.push('/student/appeals')">
            <el-icon :size="24" color="#fa8c16"><WarningFilled /></el-icon>
            <div style="margin-top: 8px">成绩申诉</div>
          </el-card>
        </el-col>
        <el-col :span="8">
          <el-card shadow="hover" style="text-align: center; cursor: pointer" @click="$router.push('/student/profile')">
            <el-icon :size="24" color="#52c41a"><User /></el-icon>
            <div style="margin-top: 8px">个人信息</div>
          </el-card>
        </el-col>
      </el-row>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { get } from '../../api/request'

const stats = ref({})

onMounted(async () => {
  const res = await get('/dashboard/student')
  stats.value = res.data
})
</script>

<style scoped>
.stat-icon { display: inline-flex; width: 56px; height: 56px; align-items: center; justify-content: center; border-radius: 12px; margin-bottom: 10px; }
.stat-value { font-size: 28px; font-weight: bold; color: #333; }
.stat-label { font-size: 13px; color: #999; margin-top: 4px; }
</style>
