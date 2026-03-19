<template>
  <div class="account-page" v-if="form">
    <div class="card">
      <h1>账号管理</h1>
      <p class="tip">可以修改头像、昵称、签名。</p>

      <div class="row">
        <label>头像URL</label>
        <input v-model="form.avatarUrl" placeholder="粘贴图片链接 URL" />
      </div>
      <div class="row">
        <label>昵称 *</label>
        <input v-model="form.nickname" placeholder="请输入昵称" />
      </div>
      <div class="row">
        <label>签名</label>
        <input v-model="form.signature" placeholder="写一句签名" />
      </div>

      <div class="preview">
        <img class="avatar" :src="form.avatarUrl || fallbackAvatar" alt="avatar" />
        <div>
          <div class="name">{{ form.nickname || '（昵称）' }}</div>
          <div class="sig">{{ form.signature || '（签名）' }}</div>
        </div>
      </div>

      <p v-if="err" class="err">{{ err }}</p>
      <div class="actions">
        <button @click="save" :disabled="loading">保存</button>
      </div>
    </div>
  </div>
  <div v-else class="loading">加载中...</div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getMe, updateMe } from '../api/user'
import { useUserStore } from '../stores/user'

const userStore = useUserStore()
const form = ref(null)
const err = ref('')
const loading = ref(false)
const fallbackAvatar = 'https://i.pravatar.cc/150?img=11'

onMounted(async () => {
  const res = await getMe()
  if (res.code === 200 && res.data) {
    form.value = {
      nickname: res.data.nickname || '',
      avatarUrl: res.data.avatarUrl || '',
      signature: res.data.signature || ''
    }
  }
})

async function save() {
  err.value = ''
  if (!form.value.nickname?.trim()) {
    err.value = '昵称不能为空'
    return
  }
  loading.value = true
  try {
    const res = await updateMe({
      nickname: form.value.nickname.trim(),
      avatarUrl: form.value.avatarUrl?.trim(),
      signature: form.value.signature?.trim()
    })
    if (res.code === 200 && res.data) {
      userStore.setProfile(res.data)
      alert('保存成功')
    } else {
      err.value = res.message || '保存失败'
    }
  } catch (e) {
    err.value = e.message || '保存失败'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.account-page { max-width: 720px; margin: 0 auto; }
.card {
  background: var(--card-bg);
  border-radius: 12px;
  padding: 1.5rem;
  border: 1px solid var(--border);
  box-shadow: var(--shadow);
}
h1 { margin-bottom: 0.25rem; }
.tip { color: var(--muted); margin-bottom: 1.25rem; }
.row { display: grid; grid-template-columns: 90px 1fr; gap: 1rem; align-items: center; margin-bottom: 1rem; }
label { color: var(--muted); font-size: 0.95rem; }
input { width: 100%; }
.preview {
  display: flex;
  gap: 1rem;
  align-items: center;
  padding: 1rem;
  border: 1px dashed var(--border);
  background: var(--card-bg-2);
  border-radius: 12px;
  margin-top: 0.75rem;
}
.avatar { width: 64px; height: 64px; border-radius: 50%; object-fit: cover; border: 1px solid var(--border); }
.name { font-weight: 600; }
.sig { color: var(--muted); margin-top: 0.25rem; }
.actions { display: flex; justify-content: flex-end; margin-top: 1rem; }
.err { color: #e94560; margin-top: 0.75rem; }
.loading { text-align: center; padding: 4rem; }
</style>

