import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useUserStore = defineStore('user', () => {
  const userInfo = ref(JSON.parse(localStorage.getItem('userInfo') || '{}'))

  const isLoggedIn = computed(() => !!userInfo.value.token)
  const role = computed(() => userInfo.value.role)
  const roleName = computed(() => {
    const map = { 1: '管理员', 2: '教师', 3: '学生' }
    return map[userInfo.value.role] || ''
  })

  function setUserInfo(info) {
    userInfo.value = info
    localStorage.setItem('userInfo', JSON.stringify(info))
  }

  function logout() {
    userInfo.value = {}
    localStorage.removeItem('userInfo')
  }

  return { userInfo, isLoggedIn, role, roleName, setUserInfo, logout }
})
