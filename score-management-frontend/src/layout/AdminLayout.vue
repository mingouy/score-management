<template>
  <el-container style="height: 100vh">
    <el-aside width="220px" style="background: #304156">
      <div style="height: 60px; display: flex; align-items: center; justify-content: center; color: #fff; font-size: 16px; font-weight: bold; border-bottom: 1px solid #1f2d3d">
        <el-icon size="22" style="margin-right: 6px"><School /></el-icon>成绩管理系统
      </div>
      <el-menu :default-active="route.path" router background-color="#304156" text-color="#bfcbd9" active-text-color="#409EFF" style="border-right: none">
        <el-menu-item index="/admin/dashboard"><el-icon><HomeFilled /></el-icon><span>控制台</span></el-menu-item>
        <el-sub-menu index="1">
          <template #title><el-icon><Setting /></el-icon><span>基础数据</span></template>
          <el-menu-item index="/admin/college"><el-icon><School /></el-icon><span>学院管理</span></el-menu-item>
          <el-menu-item index="/admin/major"><el-icon><Reading /></el-icon><span>专业管理</span></el-menu-item>
          <el-menu-item index="/admin/clazz"><el-icon><Notebook /></el-icon><span>班级管理</span></el-menu-item>
          <el-menu-item index="/admin/course"><el-icon><CopyDocument /></el-icon><span>课程管理</span></el-menu-item>
          <el-menu-item index="/admin/semester"><el-icon><Calendar /></el-icon><span>学期管理</span></el-menu-item>
        </el-sub-menu>
        <el-menu-item index="/admin/user"><el-icon><User /></el-icon><span>用户管理</span></el-menu-item>
        <el-menu-item index="/admin/teacherCourse"><el-icon><EditPen /></el-icon><span>授课管理</span></el-menu-item>
        <el-menu-item index="/admin/score"><el-icon><DataAnalysis /></el-icon><span>成绩总览</span></el-menu-item>
        <el-menu-item index="/admin/appeal"><el-icon><WarningFilled /></el-icon><span>申诉处理</span></el-menu-item>
      </el-menu>
    </el-aside>
    <el-container>
      <el-header style="background: #fff; border-bottom: 1px solid #e6e6e6; display: flex; align-items: center; justify-content: space-between; padding: 0 20px; height: 50px">
        <el-breadcrumb>
          <el-breadcrumb-item :to="{ path: '/admin/dashboard' }">首页</el-breadcrumb-item>
          <el-breadcrumb-item>{{ route.meta.title }}</el-breadcrumb-item>
        </el-breadcrumb>
        <el-dropdown @command="handleCommand">
          <span style="cursor: pointer; display: flex; align-items: center; gap: 6px">
            <el-badge :value="0" :hidden="true">
              <el-icon size="18"><Bell /></el-icon>
            </el-badge>
            <el-icon><Avatar /></el-icon>
            <span>{{ store.userInfo.name }}</span>
            <el-tag size="small" type="danger">{{ store.roleName }}</el-tag>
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
