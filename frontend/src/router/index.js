import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '../stores/user'

const routes = [
  { path: '/', component: () => import('../views/Home.vue'), name: 'Home' },
  { path: '/movies', component: () => import('../views/MovieList.vue'), name: 'MovieList' },
  { path: '/movies/:id', component: () => import('../views/MovieDetail.vue'), name: 'MovieDetail' },
  { path: '/users/:userId', component: () => import('../views/UserPublicProfile.vue'), name: 'UserPublic' },
  { path: '/recommend', component: () => import('../views/Recommend.vue'), name: 'Recommend', meta: { requiresAuth: true } },
  { path: '/profile', component: () => import('../views/Profile.vue'), name: 'Profile', meta: { requiresAuth: true } },
  { path: '/account', component: () => import('../views/AccountManage.vue'), name: 'AccountManage', meta: { requiresAuth: true } },
  { path: '/admin', component: () => import('../views/AdminHome.vue'), name: 'AdminHome', meta: { requiresAuth: true, requiresAdmin: true } },
  { path: '/admin/movies', component: () => import('../views/AdminMovies.vue'), name: 'AdminMovies', meta: { requiresAuth: true, requiresAdmin: true } },
  { path: '/admin/users', component: () => import('../views/AdminUsers.vue'), name: 'AdminUsers', meta: { requiresAuth: true, requiresAdmin: true } },
  { path: '/login', component: () => import('../views/Login.vue'), name: 'Login' },
  { path: '/register', component: () => import('../views/RegisterStep1.vue'), name: 'Register' },
  { path: '/register/profile', component: () => import('../views/RegisterStep2.vue'), name: 'RegisterProfile' }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  const userStore = useUserStore()
  if (to.meta.requiresAuth && !userStore.isLoggedIn) {
    next({ name: 'Login', query: { redirect: to.fullPath } })
  } else if (to.meta.requiresAdmin && userStore.role !== 'SUPER_ADMIN') {
    next({ name: 'Home' })
  } else if (userStore.isLoggedIn && userStore.role === 'SUPER_ADMIN' && !to.meta.requiresAdmin && to.name !== 'Login' && to.name !== 'Register' && to.name !== 'RegisterProfile' && to.name !== 'UserPublic') {
    // 超级管理员不具备普通用户属性，禁止访问用户侧页面
    next({ name: 'AdminHome' })
  } else {
    next()
  }
})

export default router
