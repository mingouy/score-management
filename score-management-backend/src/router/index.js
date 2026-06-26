import { createRouter, createWebHistory } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '../store'

const routes = [
    // 登录页
    {
        path: '/login',
        name: 'Login',
        component: () => import('../views/Login.vue'),
        meta: { title: '登录' }
    },
    // 主布局 + 子页面
    {
        path: '/',
        redirect: '/dashboard',
        component: () => import('../views/Layout.vue'),
        children: [
            // 首页
            {
                path: 'dashboard',
                name: 'Dashboard',
                component: () => import('../views/Dashboard.vue'),
                meta: { title: '系统首页' }
            },
            // 用户管理
            {
                path: 'user/list',
                name: 'UserList',
                component: () => import('../views/user/UserList.vue'),
                meta: { title: '用户列表' }
            },
            // 基础数据 - 学院管理
            {
                path: 'college/list',
                name: 'CollegeList',
                component: () => import('../views/college/CollegeList.vue'),
                meta: { title: '学院管理' }
            },
            // 基础数据 - 专业管理
            {
                path: 'major/list',
                name: 'MajorList',
                component: () => import('../views/major/MajorList.vue'),
                meta: { title: '专业管理' }
            },
            // 基础数据 - 班级管理
            {
                path: 'clazz/list',
                name: 'ClazzList',
                component: () => import('../views/clazz/ClazzList.vue'),
                meta: { title: '班级管理' }
            },
            // 基础数据 - 课程管理
            {
                path: 'course/list',
                name: 'CourseList',
                component: () => import('../views/course/CourseList.vue'),
                meta: { title: '课程管理' }
            },
            // 基础数据 - 学期管理
            {
                path: 'semester/list',
                name: 'SemesterList',
                component: () => import('../views/semester/SemesterList.vue'),
                meta: { title: '学期管理' }
            }
        ]
    }
]

const router = createRouter({
    history: createWebHistory(),
    routes
})

// 路由守卫：未登录拦截
router.beforeEach((to, from, next) => {
    const userStore = useUserStore()
    const token = userStore.token

    if (to.path === '/login') {
        token ? next('/dashboard') : next()
    } else {
        if (!token) {
            ElMessage.warning('请先登录')
            next('/login')
        } else {
            next()
        }
    }
})

export default router