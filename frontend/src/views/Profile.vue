<template>
  <div class="profile" v-if="me">
    <div class="layout">
      <div class="main">
        <div class="card profile-card">
          <img class="avatar-lg" :src="me.avatarUrl || fallbackAvatar" alt="avatar" />
          <div class="info">
            <h1>{{ me.nickname }}</h1>
            <p class="sig">{{ me.signature || '（添加一句签名吧）' }}</p>
          </div>
        </div>

        <div class="card board">
          <h2>留言板</h2>
          <textarea v-model="boardText" placeholder="这里是你的留言板 ~ ~ ~" rows="4"></textarea>
          <div class="board-actions">
            <button @click="saveBoard">保存留言</button>
          </div>
          <p v-if="boardSaved" class="saved">已保存（仅本地浏览器）</p>
        </div>
      </div>

      <aside class="sidebar">
        <div class="card side-card">
          <div class="side-title">{{ me.username }}</div>
          <div class="side-sub">创建时间：{{ formatDate(me.createdAt) }}</div>
        </div>

        <div class="card side-card">
          <h3 class="side-h3">我评论过的电影</h3>
          <div v-if="commented.length" class="commented">
            <div v-for="c in commented" :key="c.movieId" class="c-item" @click="goMovie(c.movieId)">
              <img class="c-poster" :src="resolvePosterSrc(c.posterUrl) || noPoster" alt="poster" />
              <div class="c-meta">
                <div class="c-title">{{ c.title }}</div>
                <div class="c-rating" v-if="c.rating != null">
                  {{ '★'.repeat(Math.round(c.rating)) }}{{ '☆'.repeat(5 - Math.round(c.rating)) }}
                  <span class="c-score">{{ c.rating }}</span>
                </div>
                <div class="c-time">{{ formatRelative(c.commentedAt) }}</div>
              </div>
            </div>
          </div>
          <p v-else class="empty">你还没有评论过电影</p>
        </div>
      </aside>
    </div>
  </div>
  <div v-else class="loading">加载中...</div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getMe, getMyCommentedMovies } from '../api/user'
import { useUserStore } from '../stores/user'
import { resolvePosterSrc } from '../utils/poster'

const router = useRouter()
const userStore = useUserStore()
const me = ref(null)
const commented = ref([])
const fallbackAvatar = 'https://i.pravatar.cc/150?img=11'
const noPoster = 'https://placehold.co/120x180/1a1a2e/666?text=No+Poster'

const boardText = ref(localStorage.getItem('boardText') || '')
const boardSaved = ref(false)

onMounted(async () => {
  const r1 = await getMe()
  if (r1.code === 200 && r1.data) {
    me.value = r1.data
    userStore.setProfile(r1.data)
  }
  const r2 = await getMyCommentedMovies()
  if (r2.code === 200 && r2.data) commented.value = r2.data
})

function goMovie(id) {
  router.push(`/movies/${id}`)
}

function saveBoard() {
  localStorage.setItem('boardText', boardText.value)
  boardSaved.value = true
  setTimeout(() => (boardSaved.value = false), 1200)
}

function formatDate(str) {
  if (!str) return ''
  const d = new Date(str)
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}

function formatRelative(str) {
  if (!str) return ''
  const d = new Date(str)
  const diff = Date.now() - d.getTime()
  if (diff < 60000) return '刚刚'
  if (diff < 3600000) return Math.floor(diff / 60000) + ' 分钟前'
  if (diff < 86400000) return Math.floor(diff / 3600000) + ' 小时前'
  return Math.floor(diff / 86400000) + ' 天前'
}
</script>

<style scoped>
.profile { max-width: 1200px; margin: 0 auto; }
.layout { display: grid; grid-template-columns: 1fr 340px; gap: 1.5rem; align-items: start; }
.card { background: var(--card-bg); border-radius: 12px; padding: 1.25rem; border: 1px solid var(--border); box-shadow: var(--shadow); }
.profile-card { display: flex; gap: 1rem; align-items: center; }
.avatar-lg { width: 86px; height: 86px; border-radius: 50%; object-fit: cover; border: 1px solid var(--border); }
.info h1 { font-size: 1.6rem; margin-bottom: 0.25rem; }
.sig { color: var(--muted); }
.board h2 { font-size: 1.1rem; margin-bottom: 0.75rem; }
.board textarea { width: 100%; background: var(--input-bg); color: var(--input-text); border: 1px solid var(--border); border-radius: 10px; padding: 0.75rem; }
.board-actions { display: flex; justify-content: flex-end; margin-top: 0.5rem; }
.saved { margin-top: 0.5rem; color: #6ee7b7; font-size: 0.9rem; }
.side-card { padding: 1rem; }
.side-title { font-size: 1.2rem; font-weight: 600; color: #e94560; }
.side-sub { margin-top: 0.25rem; color: var(--muted); font-size: 0.9rem; }
.side-h3 { font-size: 1rem; margin-bottom: 0.75rem; }
.commented { display: flex; flex-direction: column; gap: 0.75rem; }
.c-item { display: grid; grid-template-columns: 56px 1fr; gap: 0.75rem; cursor: pointer; padding: 0.5rem; border-radius: 10px; }
.c-item:hover { background: var(--card-bg-2); }
.c-poster { width: 56px; height: 84px; border-radius: 8px; object-fit: cover; background: var(--card-bg-2); border: 1px solid var(--border); }
.c-title { font-weight: 500; color: var(--text); }
.c-rating { margin-top: 0.25rem; color: #ffc107; font-size: 0.9rem; }
.c-score { color: var(--muted); margin-left: 0.25rem; }
.c-time { margin-top: 0.25rem; color: var(--muted); font-size: 0.85rem; }
.empty { color: var(--muted); }
.loading { text-align: center; padding: 4rem; }
@media (max-width: 980px) {
  .layout { grid-template-columns: 1fr; }
}
</style>

