<template>
  <div class="admin-page">
    <h1>用户管理</h1>
    <div class="toolbar">
      <input v-model="keyword" placeholder="按用户名/手机号/昵称搜索..." @keyup.enter="load" />
      <button @click="load">搜索</button>
    </div>

    <table class="user-table">
      <thead>
        <tr>
          <th>ID</th>
          <th>用户名</th>
          <th>手机号</th>
          <th>昵称</th>
          <th>角色</th>
          <th>操作</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="u in users" :key="u.id">
          <td>{{ u.id }}</td>
          <td>{{ u.username }}</td>
          <td>{{ u.phone }}</td>
          <td>{{ u.nickname }}</td>
          <td>
            <select v-model="u.editRole">
              <option value="USER">USER</option>
              <option value="SUPER_ADMIN">SUPER_ADMIN</option>
            </select>
          </td>
          <td class="actions">
            <button @click="save(u)" :disabled="u.saving">{{ u.saving ? '保存中...' : '保存' }}</button>
            <button class="danger" @click="resetPwd(u)">重置密码</button>
            <button class="danger" @click="remove(u)">删除</button>
          </td>
        </tr>
      </tbody>
    </table>

    <div class="pager" v-if="total > size">
      <button :disabled="page <= 1" @click="changePage(page - 1)">上一页</button>
      <span>第 {{ page }} / {{ totalPages }} 页</span>
      <button :disabled="page >= totalPages" @click="changePage(page + 1)">下一页</button>
    </div>

    <p v-if="err" class="err">{{ err }}</p>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../stores/user'
import request from '../api/request'

const router = useRouter()
const userStore = useUserStore()
if (userStore.role !== 'SUPER_ADMIN') router.replace('/')

const keyword = ref('')
const users = ref([])
const page = ref(1)
const size = ref(20)
const total = ref(0)
const err = ref('')

const totalPages = computed(() => Math.max(1, Math.ceil(total.value / size.value)))

onMounted(load)

async function load() {
  err.value = ''
  try {
    const res = await request.get('/admin/users', { params: { page: page.value, size: size.value, keyword: keyword.value || undefined } })
    if (res.code === 200 && res.data) {
      total.value = res.data.total || 0
      page.value = res.data.page || 1
      size.value = res.data.size || 20
      users.value = (res.data.items || []).map(u => ({
        ...u,
        editRole: u.role || 'USER',
        saving: false
      }))
    } else {
      err.value = res.message || '加载失败'
    }
  } catch (e) {
    err.value = e.message || '加载失败'
  }
}

function changePage(p) {
  page.value = p
  load()
}

async function save(u) {
  u.saving = true
  try {
    const res = await request.put(`/admin/users/${u.id}`, { role: u.editRole })
    if (res.code === 200) {
      u.role = u.editRole
      alert('保存成功')
    } else {
      alert(res.message || '保存失败')
    }
  } catch (e) {
    alert(e.message || '保存失败')
  } finally {
    u.saving = false
  }
}

async function resetPwd(u) {
  const pwd = prompt(`为用户 ${u.username} 设置新密码（至少6位）`)
  if (!pwd) return
  try {
    const res = await request.put(`/admin/users/${u.id}`, { password: pwd })
    if (res.code === 200) alert('密码已重置')
    else alert(res.message || '重置失败')
  } catch (e) {
    alert(e.message || '重置失败')
  }
}

async function remove(u) {
  if (!confirm(`确定删除用户 ${u.username} 吗？`)) return
  try {
    const res = await request.delete(`/admin/users/${u.id}`)
    if (res.code === 200) {
      await load()
    } else {
      alert(res.message || '删除失败')
    }
  } catch (e) {
    alert(e.message || '删除失败')
  }
}
</script>

<style scoped>
.admin-page { max-width: 960px; margin: 0 auto; }
.toolbar { display: flex; gap: 0.5rem; margin-bottom: 1rem; }
.toolbar input { flex: 1; }
.user-table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
.user-table th, .user-table td { border-bottom: 1px solid var(--border); padding: 0.5rem; text-align: left; }
.actions { display: flex; gap: 0.5rem; flex-wrap: wrap; }
.danger { background: transparent; border: 1px solid var(--border); color: var(--accent); }
.pager { display: flex; align-items: center; gap: 0.75rem; margin-top: 1rem; }
.err { color: #e94560; margin-top: 1rem; }
</style>

