<template>
  <el-container style="height: 100vh">
    <el-aside width="220px" style="background: #304156">
      <div style="height: 60px; display: flex; align-items: center; justify-content: center; color: #fff; font-size: 16px; font-weight: bold; border-bottom: 1px solid #1f2d3d">
        <el-icon size="22" style="margin-right: 6px"><School /></el-icon>教师工作台
      </div>
      <el-menu :default-active="route.path" router background-color="#304156" text-color="#bfcbd9" active-text-color="#409EFF" style="border-right: none">
        <el-menu-item index="/teacher/dashboard"><el-icon><HomeFilled /></el-icon><span>控制台</span></el-menu-item>
        <el-menu-item index="/teacher/courses"><el-icon><Reading /></el-icon><span>我的课程</span></el-menu-item>
        <el-menu-item index="/teacher/scoreEntry"><el-icon><EditPen /></el-icon><span>成绩录入</span></el-menu-item>
        <el-menu-item index="/teacher/statistics"><el-icon><DataAnalysis /></el-icon><span>成绩统计</span></el-menu-item>
      </el-menu>
    </el-aside>
    <el-container>
      <el-header style="background: #fff; border-bottom: 1px solid #e6e6e6; display: flex; align-items: center; justify-content: space-between; padding: 0 20px; height: 50px">
        <el-breadcrumb>
          <el-breadcrumb-item :to="{ path: '/teacher/dashboard' }">首页</el-breadcrumb-item>
          <el-breadcrumb-item>{{ route.meta.title }}</el-breadcrumb-item>
        </el-breadcrumb>
        <el-dropdown @command="handleCommand">
          <span style="cursor: pointer; display: flex; align-items: center; gap: 6px">
            <el-icon><Avatar /></el-icon>
            <span>{{ store.userInfo.name }}</span>
            <el-tag size="small" type="primary">{{ store.roleName }}</el-tag>
          </span>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item command="logout" divided><el-icon><SwitchButton /></el-icon>退出登录</el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </el-header>
      <el-main style="background: #f0f2f5; padding: 20px">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '../store/user'

const route = useRoute()
const router = useRouter()
const store = useUserStore()

function handleCommand(cmd) {
  if (cmd === 'logout') {
    store.logout()
    router.push('/login')
  }
}
</script>
