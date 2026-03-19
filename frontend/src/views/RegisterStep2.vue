<template>
  <div class="auth-page">
    <div class="form-box">
      <h1>完善信息</h1>
      <form @submit.prevent="submit">
        <input v-model="form.nickname" placeholder="昵称（必填）" required />
        <input v-model="form.password" type="password" placeholder="密码（必填，至少6位）" required minlength="6" />
        <p class="hint">首次注册会分配默认头像，登录后可在「账号管理」修改。</p>
        <p v-if="err" class="err">{{ err }}</p>
        <button type="submit" :disabled="loading">注册</button>
      </form>
      <p><a href="javascript:void(0)" @click="backToStep1">返回上一步</a></p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { register } from '../api/auth'
import { useUserStore } from '../stores/user'

const router = useRouter()
const userStore = useUserStore()
const form = reactive({ nickname: '', password: '' })
const err = ref('')
const loading = ref(false)

const phone = ref('')
const code = ref('')

onMounted(() => {
  phone.value = sessionStorage.getItem('register_phone') || ''
  code.value = sessionStorage.getItem('register_code') || ''
  if (!phone.value || !code.value) {
    router.replace('/register')
  }
})

function backToStep1() {
  router.push('/register')
}

async function submit() {
  err.value = ''
  if (!phone.value || !code.value) {
    err.value = '请先完成验证码验证'
    router.replace('/register')
    return
  }
  loading.value = true
  try {
    const payload = {
      phone: phone.value,
      code: code.value,
      nickname: form.nickname,
      password: form.password
    }
    const res = await register(payload)
    if (res.code === 200 && res.data) {
      sessionStorage.removeItem('register_phone')
      sessionStorage.removeItem('register_code')
      userStore.login(res.data)
      try {
        const me = await import('../api/user').then(m => m.getMe())
        if (me.code === 200 && me.data) userStore.setProfile(me.data)
      } catch (e) {}
      router.push('/')
    } else {
      err.value = res.message || '注册失败'
    }
  } catch (e) {
    err.value = e.message || '注册失败'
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
.hint { color: var(--muted); font-size: 0.85rem; line-height: 1.6; margin-bottom: 0.75rem; }
.form-box p { text-align: center; margin-top: 1rem; color: var(--muted); }
.form-box a { color: #e94560; text-decoration: none; }
</style>
