<template>
  <div class="admin-page">
    <h1>电影管理</h1>
    <div class="toolbar">
      <input v-model="keyword" placeholder="按片名搜索..." @keyup.enter="load" />
      <button @click="load">搜索</button>
      <button class="primary" @click="openCreate">新增电影</button>
    </div>
    <table class="movie-table">
      <thead>
        <tr>
          <th>ID</th>
          <th>标题</th>
          <th>年份</th>
          <th>海报</th>
          <th>操作</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="m in movies" :key="m.id">
          <td>{{ m.id }}</td>
          <td>{{ m.title }}</td>
          <td>{{ m.releaseYear }}</td>
          <td>
            <a v-if="m.posterUrl" :href="resolvePosterSrc(m.posterUrl)" target="_blank" rel="noreferrer">查看</a>
            <span v-else class="muted">无</span>
          </td>
          <td>
            <button @click="openEdit(m)">编辑</button>
            <button class="danger" @click="remove(m)">删除</button>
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

    <div v-if="dialogOpen" class="dialog-mask" @click.self="closeDialog">
      <div class="dialog">
        <h2>{{ editingId ? '编辑电影' : '新增电影' }}</h2>
        <div class="form">
          <label>标题*</label>
          <input v-model="form.title" />

          <label>导演</label>
          <input v-model="form.director" />

          <label>主演</label>
          <input v-model="form.casts" />

          <label>年份</label>
          <input v-model.number="form.releaseYear" type="number" />

          <label>地区</label>
          <input v-model="form.region" />

          <label>片长(分钟)</label>
          <input v-model.number="form.runtimeMinutes" type="number" />

          <label>上映日期</label>
          <input v-model="form.releaseDate" type="date" />

          <label>海报URL</label>
          <input v-model="form.posterUrl" placeholder="https://..." />

          <label>类型</label>
          <select v-model="form.genres" multiple>
            <option v-for="g in allGenres" :key="g.id" :value="g.name">{{ g.name }}</option>
          </select>

          <label>剧情简介</label>
          <textarea v-model="form.description" rows="5" maxlength="5000" />
        </div>
        <div class="dialog-actions">
          <button @click="closeDialog">取消</button>
          <button class="primary" @click="save" :disabled="saving">{{ saving ? '保存中...' : '保存' }}</button>
        </div>
        <p v-if="dialogErr" class="err">{{ dialogErr }}</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../stores/user'
import { getAdminMovies, createMovie, updateMovie, deleteMovie } from '../api/admin'
import { getGenres } from '../api/movie'
import { resolvePosterSrc } from '../utils/poster'

const router = useRouter()
const userStore = useUserStore()

// 简单前端保护：非管理员直接跳回首页
if (userStore.role !== 'SUPER_ADMIN') {
  router.replace('/')
}

const keyword = ref('')
const movies = ref([])
const page = ref(1)
const size = ref(20)
const total = ref(0)
const err = ref('')

const totalPages = computed(() => Math.max(1, Math.ceil(total.value / size.value)))

const allGenres = ref([])
const dialogOpen = ref(false)
const editingId = ref(null)
const saving = ref(false)
const dialogErr = ref('')
const form = reactive({
  title: '',
  director: '',
  casts: '',
  description: '',
  posterUrl: '',
  releaseYear: null,
  region: '',
  runtimeMinutes: null,
  releaseDate: '',
  genres: []
})

onMounted(async () => {
  await loadGenres()
  await load()
})

async function loadGenres() {
  try {
    const res = await getGenres()
    if (res.code === 200 && res.data) allGenres.value = res.data
  } catch (e) {}
}

async function load() {
  err.value = ''
  try {
    const res = await getAdminMovies({ page: page.value, size: size.value, keyword: keyword.value || undefined })
    if (res.code === 200 && res.data) {
      total.value = res.data.total || 0
      page.value = res.data.page || 1
      size.value = res.data.size || 20
      movies.value = (res.data.items || []).map(m => ({
        ...m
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

function openCreate() {
  editingId.value = null
  dialogErr.value = ''
  Object.assign(form, {
    title: '',
    director: '',
    casts: '',
    description: '',
    posterUrl: '',
    releaseYear: null,
    region: '',
    runtimeMinutes: null,
    releaseDate: '',
    genres: []
  })
  dialogOpen.value = true
}

function openEdit(m) {
  editingId.value = m.id
  dialogErr.value = ''
  Object.assign(form, {
    title: m.title || '',
    director: m.director || '',
    casts: m.casts || '',
    description: m.description || '',
    posterUrl: m.posterUrl || '',
    releaseYear: m.releaseYear ?? null,
    region: m.region || '',
    runtimeMinutes: m.runtimeMinutes ?? null,
    releaseDate: m.releaseDate || '',
    genres: Array.isArray(m.genres) ? [...m.genres] : []
  })
  dialogOpen.value = true
}

function closeDialog() {
  dialogOpen.value = false
}

async function save() {
  dialogErr.value = ''
  if (!form.title?.trim()) {
    dialogErr.value = '标题不能为空'
    return
  }
  saving.value = true
  try {
    const payload = {
      title: form.title.trim(),
      director: form.director?.trim() || null,
      casts: form.casts?.trim() || null,
      description: form.description?.trim() || null,
      posterUrl: form.posterUrl?.trim() || null,
      releaseYear: form.releaseYear || null,
      region: form.region?.trim() || null,
      runtimeMinutes: form.runtimeMinutes || null,
      releaseDate: form.releaseDate || null,
      genres: form.genres || []
    }
    const res = editingId.value ? await updateMovie(editingId.value, payload) : await createMovie(payload)
    if (res.code === 200) {
      dialogOpen.value = false
      await load()
    } else {
      dialogErr.value = res.message || '保存失败'
    }
  } catch (e) {
    dialogErr.value = e.message || '保存失败'
  } finally {
    saving.value = false
  }
}

async function remove(m) {
  if (!confirm(`确定删除《${m.title}》吗？`)) return
  try {
    const res = await deleteMovie(m.id)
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
.admin-page {
  max-width: 960px;
  margin: 0 auto;
}
h1 {
  margin-bottom: 1rem;
}
.toolbar {
  display: flex;
  gap: 0.5rem;
  margin-bottom: 1rem;
}
.primary { background: #e94560; }
.danger { background: transparent; border: 1px solid var(--border); color: var(--accent); }
.muted { color: var(--muted); }
.toolbar input {
  flex: 1;
}
.movie-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.9rem;
}
.movie-table th,
.movie-table td {
  border-bottom: 1px solid var(--border);
  padding: 0.5rem;
  text-align: left;
}
.movie-table input {
  width: 100%;
}
.pager {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  margin-top: 1rem;
}
.err {
  color: #e94560;
  margin-top: 1rem;
}

.dialog-mask {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1rem;
}
.dialog {
  width: min(760px, 100%);
  background: var(--card-bg);
  border-radius: 12px;
  padding: 1rem;
  border: 1px solid var(--border);
  box-shadow: var(--shadow);
}
.dialog h2 { margin-bottom: 0.75rem; }
.form {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.5rem 0.75rem;
}
.form label { color: var(--muted); font-size: 0.85rem; }
.form input, .form select, .form textarea { width: 100%; }
.form textarea { grid-column: 1 / -1; }
.dialog-actions {
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
  margin-top: 0.75rem;
}
</style>

