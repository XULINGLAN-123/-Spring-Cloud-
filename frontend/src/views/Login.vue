<template>
  <div class="auth-page">
    <div class="form-box">
      <h1>登录</h1>
      <form @submit.prevent="submit">
        <input v-model="form.account" placeholder="手机号或用户名(0001)" required />
        <input v-model="form.password" type="password" placeholder="密码" required />
        <p v-if="err" class="err">{{ err }}</p>
        <button type="submit" :disabled="loading">登录</button>
      </form>
      <p>还没有账号？<router-link to="/register">立即注册</router-link></p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { login } from '../api/auth'
import { useUserStore } from '../stores/user'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()
const form = reactive({ account: '', password: '' })
const err = ref('')
const loading = ref(false)

async function submit() {
  err.value = ''
  loading.value = true
  try {
    const res = await login(form)
    if (res.code === 200 && res.data) {
      userStore.login(res.data)
      // 拉一次资料用于顶部头像昵称
      try {
        const me = await import('../api/user').then(m => m.getMe())
        if (me.code === 200 && me.data) userStore.setProfile(me.data)
      } catch (e) {}
      if (res.data.role === 'SUPER_ADMIN') {
        router.push('/admin')
      } else {
        router.push(route.query.redirect || '/')
      }
    } else {
      err.value = res.message || '登录失败'
    }
  } catch (e) {
    err.value = e.message || e?.message || '登录失败'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.auth-page { display: flex; justify-content: center; padding: 4rem 0; }
.form-box {
  width: 320px;
  padding: 2rem;
  background: var(--card-bg);
  border-radius: 12px;
  border: 1px solid var(--border);
  box-shadow: var(--shadow);
}
.form-box h1 { margin-bottom: 1.5rem; text-align: center; }
.form-box input { width: 100%; margin-bottom: 1rem; }
.form-box button { width: 100%; margin-top: 0.5rem; }
.err { color: #e94560; font-size: 0.9rem; margin-bottom: 0.5rem; }
.form-box p { text-align: center; margin-top: 1rem; color: var(--muted); }
</style>
