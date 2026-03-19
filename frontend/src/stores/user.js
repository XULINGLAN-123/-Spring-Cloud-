import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useUserStore = defineStore('user', () => {
  const token = ref(localStorage.getItem('token') || '')
  const userId = ref(localStorage.getItem('userId') || null)
  const username = ref(localStorage.getItem('username') || '')
  const role = ref(localStorage.getItem('role') || 'USER')
  const nickname = ref(localStorage.getItem('nickname') || '')
  const avatarUrl = ref(localStorage.getItem('avatarUrl') || '')
  const signature = ref(localStorage.getItem('signature') || '')
  const createdAt = ref(localStorage.getItem('createdAt') || '')

  const isLoggedIn = computed(() => !!token.value)

  function login(data) {
    token.value = data.token
    userId.value = data.userId
    username.value = data.username
    role.value = data.role || 'USER'
    localStorage.setItem('token', data.token)
    localStorage.setItem('userId', data.userId)
    localStorage.setItem('username', data.username)
    localStorage.setItem('role', role.value)
  }

  function setProfile(p) {
    nickname.value = p.nickname || ''
    avatarUrl.value = p.avatarUrl || ''
    signature.value = p.signature || ''
    createdAt.value = p.createdAt || ''
    role.value = p.role || role.value || 'USER'
    localStorage.setItem('nickname', nickname.value)
    localStorage.setItem('avatarUrl', avatarUrl.value)
    localStorage.setItem('signature', signature.value)
    localStorage.setItem('createdAt', createdAt.value)
    localStorage.setItem('role', role.value)
  }

  function logout() {
    token.value = ''
    userId.value = null
    username.value = ''
    role.value = 'USER'
    nickname.value = ''
    avatarUrl.value = ''
    signature.value = ''
    createdAt.value = ''
    localStorage.removeItem('token')
    localStorage.removeItem('userId')
    localStorage.removeItem('username')
    localStorage.removeItem('role')
    localStorage.removeItem('nickname')
    localStorage.removeItem('avatarUrl')
    localStorage.removeItem('signature')
    localStorage.removeItem('createdAt')
  }

  return { token, userId, username, role, nickname, avatarUrl, signature, createdAt, isLoggedIn, login, setProfile, logout }
})
