import { createRouter, createWebHashHistory } from 'vue-router'
import Login from '../views/login/Login.vue'
import AdminLayout from '../layout/AdminLayout.vue'
import TeacherLayout from '../layout/TeacherLayout.vue'
import StudentLayout from '../layout/StudentLayout.vue'
import { useUserStore } from '../store/user'

const routes = [
  { path: '/', redirect: '/login' },
  { path: '/login', name: 'Login', component: Login },

  {
    path: '/admin',
    component: AdminLayout,
    meta: { role: 1 },
    children: [
      { path: 'dashboard', name: 'AdminDashboard', component: () => import('../views/admin/Dashboard.vue'), meta: { title: '控制台' } },
      { path: 'user', name: 'UserManage', component: () => import('../views/admin/UserManage.vue'), meta: { title: '用户管理' } },
      { path: 'college', name: 'CollegeManage', component: () => import('../views/admin/CollegeManage.vue'), meta: { title: '学院管理' } },
      { path: 'major', name: 'MajorManage', component: () => import('../views/admin/MajorManage.vue'), meta: { title: '专业管理' } },
      { path: 'clazz', name: 'ClazzManage', component: () => import('../views/admin/ClazzManage.vue'), meta: { title: '班级管理' } },
      { path: 'course', name: 'CourseManage', component: () => import('../views/admin/CourseManage.vue'), meta: { title: '课程管理' } },
      { path: 'semester', name: 'SemesterManage', component: () => import('../views/admin/SemesterManage.vue'), meta: { title: '学期管理' } },
      { path: 'teacherCourse', name: 'TeacherCourseManage', component: () => import('../views/admin/TeacherCourseManage.vue'), meta: { title: '授课管理' } },
      { path: 'score', name: 'ScoreOverview', component: () => import('../views/admin/ScoreOverview.vue'), meta: { title: '成绩总览' } },
      { path: 'appeal', name: 'AdminAppealManage', component: () => import('../views/admin/AppealManage.vue'), meta: { title: '申诉处理' } },
    ]
  },

  {
    path: '/teacher',
    component: TeacherLayout,
    meta: { role: 2 },
    children: [
      { path: 'dashboard', name: 'TeacherDashboard', component: () => import('../views/teacher/Dashboard.vue'), meta: { title: '控制台' } },
      { path: 'courses', name: 'MyCourses', component: () => import('../views/teacher/MyCourses.vue'), meta: { title: '我的课程' } },
      { path: 'scoreEntry', name: 'ScoreEntry', component: () => import('../views/teacher/ScoreEntry.vue'), meta: { title: '成绩录入' } },
      { path: 'statistics', name: 'TeacherStatistics', component: () => import('../views/teacher/ScoreStatistics.vue'), meta: { title: '成绩统计' } },
    ]
  },

  {
    path: '/student',
    component: StudentLayout,
    meta: { role: 3 },
    children: [
      { path: 'dashboard', name: 'StudentDashboard', component: () => import('../views/student/Dashboard.vue'), meta: { title: '控制台' } },
      { path: 'scores', name: 'MyScores', component: () => import('../views/student/MyScores.vue'), meta: { title: '成绩查询' } },
      { path: 'appeals', name: 'MyAppeals', component: () => import('../views/student/MyAppeals.vue'), meta: { title: '成绩申诉' } },
      { path: 'profile', name: 'MyProfile', component: () => import('../views/student/MyProfile.vue'), meta: { title: '个人信息' } },
    ]
  }
]

const router = createRouter({
  history: createWebHashHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  const store = useUserStore()
  if (to.path === '/login') return next()
  if (!store.isLoggedIn) return next('/login')
  if (to.meta.role && to.meta.role !== store.role) {
    const paths = { 1: '/admin/dashboard', 2: '/teacher/dashboard', 3: '/student/dashboard' }
    return next(paths[store.role] || '/login')
  }
  next()
})

export default router
