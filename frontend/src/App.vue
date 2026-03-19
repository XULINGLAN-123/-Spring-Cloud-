<template>
  <div id="app">
    <header class="header">
      <router-link :to="userStore.role === 'SUPER_ADMIN' ? '/admin' : '/'" class="logo">CineSense</router-link>
      <div class="nav">
        <template v-if="userStore.role !== 'SUPER_ADMIN'">
          <router-link to="/">首页</router-link>
          <router-link to="/movies">电影列表</router-link>
          <router-link v-if="userStore.token" to="/recommend">为你推荐</router-link>
        </template>
        <template v-if="userStore.token">
          <div ref="accountRef" class="account">
            <a href="#" class="account-trigger" @click.prevent.stop="toggle">
              <img
                v-if="userStore.role !== 'SUPER_ADMIN'"
                class="avatar"
                :src="userStore.avatarUrl || fallbackAvatar"
                alt="avatar"
              />
              <span class="user">{{ userStore.role === 'SUPER_ADMIN' ? '超级管理员' : (userStore.nickname || userStore.username) }}</span>
            </a>
            <div v-if="open" class="menu" @click.stop>
              <template v-if="userStore.role !== 'SUPER_ADMIN'">
                <router-link to="/profile" @click="open = false">个人主页</router-link>
                <router-link to="/account" @click="open = false">账号管理</router-link>
              </template>
              <a href="#" @click.prevent="logout">退出</a>
            </div>
          </div>
        </template>
        <template v-else>
          <router-link to="/login">登录</router-link>
          <router-link to="/register">注册</router-link>
        </template>
        <button class="theme-toggle" type="button" @click="toggleTheme">
          {{ theme === 'dark' ? '🌙' : '☀' }}
        </button>
      </div>
    </header>
    <main class="main">
      <router-view v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
    <footer class="footer">
      © 2026 CineSense. 感知你的每一帧热爱。All rights reserved. <br>
      © 2026 徐玲兰（江西师范大学人工智能学院22届计算机科学与技术） <br>
      数据来源于豆瓣,仅供学术参考，请勿用作商务用途。

    </footer>
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'
import { useUserStore } from './stores/user'
import { getMe } from './api/user'
import { ref, onMounted, onBeforeUnmount } from 'vue'

const router = useRouter()
const userStore = useUserStore()
const open = ref(false)
const accountRef = ref(null)
const fallbackAvatar = 'https://i.pravatar.cc/150?img=11'
const theme = ref('light') // light | dark

onMounted(async () => {
  initTheme()
  // 刷新后自动拉取一次个人资料
  if (userStore.token && userStore.role !== 'SUPER_ADMIN') {
    try {
      const res = await getMe()
      if (res.code === 200 && res.data) userStore.setProfile(res.data)
    } catch (e) {}
  }
})

function onDocumentClick(e) {
  if (!open.value) return
  const el = accountRef.value
  if (el && !el.contains(e.target)) {
    open.value = false
  }
}

onMounted(() => {
  document.addEventListener('click', onDocumentClick)
})

onBeforeUnmount(() => {
  document.removeEventListener('click', onDocumentClick)
})

function toggle() {
  open.value = !open.value
}

function initTheme() {
  const saved = localStorage.getItem('theme')
  if (saved === 'dark' || saved === 'light') {
    theme.value = saved
  } else {
    theme.value = window.matchMedia?.('(prefers-color-scheme: dark)')?.matches ? 'dark' : 'light'
  }
  applyTheme()
}

function applyTheme() {
  const root = document.documentElement
  if (theme.value === 'dark') root.setAttribute('data-theme', 'dark')
  else root.removeAttribute('data-theme')
  localStorage.setItem('theme', theme.value)
}

function toggleTheme() {
  theme.value = theme.value === 'dark' ? 'light' : 'dark'
  applyTheme()
}

function logout() {
  userStore.logout()
  router.push('/')
}
</script>

<style scoped>
.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 1rem 2rem;
  background: var(--header-bg);
  color: var(--text);
  border-bottom: 1px solid var(--border);
  backdrop-filter: blur(10px);
}
.logo { font-size: 1.5rem; font-weight: bold; color: #e94560; text-decoration: none; }
.nav { display: flex; gap: 1.5rem; align-items: center; }
.nav a { color: #ccc; text-decoration: none; }
.nav a:hover, .nav a.router-link-active { color: #e94560; }
.user { color: var(--muted); }
.account { position: relative; }
.account-trigger { display: inline-flex; align-items: center; gap: 0.5rem; }
.avatar { width: 28px; height: 28px; border-radius: 50%; object-fit: cover; border: 1px solid var(--border); }
.menu {
  position: absolute;
  right: 0;
  top: 38px;
  width: 140px;
  background: var(--menu-bg);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 0.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  z-index: 10;
  box-shadow: var(--shadow);
}
.menu a {
  padding: 0.5rem 0.6rem;
  border-radius: 8px;
  color: var(--text);
}
.menu a:hover { background: var(--card-bg-2); color: var(--accent); }
.theme-toggle {
  padding: 0.35rem 0.6rem;
  border-radius: 999px;
  background: transparent;
  border: 1px solid var(--border);
  color: var(--text);
}
.theme-toggle:hover { background: var(--card-bg-2); opacity: 1; }
.main {
  min-height: calc(100vh - 180px); /* 原来是 -120px，给 footer 腾出空间 */
  padding: 2.5rem 2rem 3.5rem;     /* 底部多留一点空白 */
}
/* 新增：一个布局容器，让内容和 footer 宽度一致 */
.main,
.footer {
  max-width: 1200px;
  margin: 0 auto;
}
.footer {
  padding: 2.5rem 2rem 3rem;      /* 再多一些垂直空间 */
  color: var(--muted);
  font-size: 0.9rem;
  line-height: 1.9;               /* 行距略大一点，便于阅读 */
  text-align: center;             /* 文本整体居中 */
  border-top: 0;
  background: transparent;
}
.fade-enter-active, .fade-leave-active { transition: opacity 0.2s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }
</style>
