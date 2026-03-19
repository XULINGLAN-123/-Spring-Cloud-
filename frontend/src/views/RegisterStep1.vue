<template>
  <div class="auth-page">
    <div class="form-box">
      <h1>注册</h1>
      <form @submit.prevent="nextStep">
        <input v-model="form.phone" placeholder="手机号" required />
        <div class="code-row">
          <input v-model="form.code" placeholder="验证码" required />
          <button type="button" class="code-btn" @click="getCode" :disabled="codeLoading || !form.phone">
            {{ codeLoading ? '发送中...' : '获取验证码' }}
          </button>
        </div>
        <p class="hint">先获取并填写验证码，点击下一步后再设置昵称和密码。</p>
        <p v-if="err" class="err">{{ err }}</p>
        <button type="submit" :disabled="loading">下一步</button>
      </form>
      <p>已有账号？<router-link to="/login">立即登录</router-link></p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { sendCode, checkCode } from '../api/auth'

const router = useRouter()
const form = reactive({ phone: '', code: '' })
const err = ref('')
const loading = ref(false)
const codeLoading = ref(false)

async function getCode() {
  err.value = ''
  if (!form.phone?.trim()) {
    err.value = '请输入手机号'
    return
  }
  codeLoading.value = true
  try {
    const res = await sendCode(form.phone.trim())
    if (res.code === 200 && res.data) {
      alert(`验证码：${res.data}\n（演示项目：验证码直接弹窗展示）`)
    } else {
      err.value = res.message || '发送验证码失败'
    }
  } catch (e) {
    err.value = e.message || '发送验证码失败'
  } finally {
    codeLoading.value = false
  }
}

async function nextStep() {
  err.value = ''
  const phone = form.phone?.trim()
  const code = form.code?.trim()
  if (!phone) {
    err.value = '请输入手机号'
    return
  }
  if (!code) {
    err.value = '请输入验证码'
    return
  }
  loading.value = true
  try {
    const res = await checkCode(phone, code)
    if (res.code === 200) {
      sessionStorage.setItem('register_phone', phone)
      sessionStorage.setItem('register_code', code)
      router.push('/register/profile')
    } else {
      err.value = res.message || '验证码错误或已过期'
    }
  } catch (e) {
    err.value = e.message || '验证码校验失败'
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
.code-row { display: grid; grid-template-columns: 1fr 120px; gap: 0.75rem; margin-bottom: 1rem; }
.code-row input { margin-bottom: 0; }
.code-btn { padding: 0.5rem; border-radius: 8px; }
.form-box button { width: 100%; margin-top: 0.5rem; }
.err { color: #e94560; font-size: 0.9rem; margin-bottom: 0.5rem; }
.hint { color: var(--muted); font-size: 0.85rem; line-height: 1.6; margin-bottom: 0.75rem; }
.form-box p { text-align: center; margin-top: 1rem; color: var(--muted); }
</style>
