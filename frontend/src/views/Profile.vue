<template>
  <div class="profile" v-if="me">
    <div class="layout">
      <div class="main">
        <div class="card profile-card">
          <img class="avatar-lg" :src="me.avatarUrl || fallbackAvatar" alt="avatar" />
          <div class="info">
            <h1>{{ me.nickname }}</h1>
            <p class="meta-line"><span class="label">用户名</span>{{ me.username }}</p>
            <p class="sig">{{ me.signature || '（添加一句签名吧）' }}</p>
            <p class="joined">加入时间：{{ formatDateYMD(me.createdAt) }}</p>
            <p class="edit-row">
              <router-link class="edit-link" to="/account">编辑资料</router-link>
            </p>
          </div>
        </div>

        <div class="card stats-card">
          <h2 class="card-h2">我的数据</h2>
          <div class="stats-row">
            <div class="stat">
              <span class="num">{{ stats.reviewCount }}</span>
              <span class="lab">部影片下留有影评</span>
            </div>
            <div v-if="stats.avgRating != null" class="stat">
              <span class="num">{{ stats.avgRating }}</span>
              <span class="lab">有评分影片的平均分</span>
            </div>
            <div v-else class="stat muted">
              <span class="lab">暂无星级评分记录</span>
            </div>
          </div>
        </div>

        <div v-if="sortedTimeline.length" class="card timeline-card">
          <h2 class="card-h2">最近影评动态</h2>
          <ul class="timeline">
            <li v-for="c in sortedTimeline" :key="c.movieId + '-' + (c.commentedAt || '')" class="tl-item">
              <span class="dot" aria-hidden="true"></span>
              <div class="tl-body">
                <button type="button" class="tl-title" @click="goMovie(c.movieId)">
                  {{ c.title || '电影 #' + c.movieId }}
                </button>
                <div class="tl-meta">
                  <span class="tl-time">{{ formatRelativeShort(c.commentedAt) }}</span>
                  <span v-if="c.rating != null" class="tl-rate">{{ '★'.repeat(Math.round(Number(c.rating))) }}{{ '☆'.repeat(5 - Math.round(Number(c.rating))) }} {{ c.rating }}</span>
                </div>
              </div>
            </li>
          </ul>
        </div>

        <div class="card board">
          <h2 class="card-h2">留言板</h2>
          <p class="board-hint">~~~~~~~~</p>
          <textarea v-model="boardText" placeholder="这里是你的留言板 ~ ~ ~" rows="4"></textarea>
          <div class="board-actions">
            <button type="button" @click="saveBoard">保存留言</button>
          </div>
          <p v-if="boardSaved" class="saved">已保存</p>
        </div>
      </div>

      <aside class="sidebar">
        <div class="card side-card">
          <h3 class="side-h3">我评论过的电影</h3>
          <div v-if="commented.length" class="commented" :class="{ 'commented-dual': commented.length > 1 }">
            <div v-for="c in commented" :key="c.movieId" class="c-item" @click="goMovie(c.movieId)">
              <img class="c-poster" :src="resolvePosterSrc(c.posterUrl) || noPoster" alt="poster" />
              <div class="c-meta">
                <div class="c-title">{{ c.title || '电影 #' + c.movieId }}</div>
                <div class="c-rating" v-if="c.rating != null">
                  {{ '★'.repeat(Math.round(Number(c.rating))) }}{{ '☆'.repeat(5 - Math.round(Number(c.rating))) }}
                  <span class="c-score">{{ c.rating }}</span>
                </div>
                <div class="c-time">{{ formatRelativeShort(c.commentedAt) }}</div>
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
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { getMe, getMyCommentedMovies } from '../api/user'
import { useUserStore } from '../stores/user'
import { resolvePosterSrc } from '../utils/poster'
import { formatDateYMD, formatRelativeShort } from '../utils/timeFormat'

const router = useRouter()
const userStore = useUserStore()
const me = ref(null)
const commented = ref([])
const fallbackAvatar = 'https://i.pravatar.cc/150?img=11'
const noPoster = 'https://placehold.co/120x180/1a1a2e/666?text=No+Poster'

const boardText = ref(localStorage.getItem('boardText') || '')
const boardSaved = ref(false)

const stats = computed(() => {
  const list = commented.value || []
  const n = list.length
  let sum = 0
  let cnt = 0
  for (const c of list) {
    if (c.rating == null) continue
    const v = Number(c.rating)
    if (!Number.isFinite(v)) continue
    sum += v
    cnt++
  }
  return {
    reviewCount: n,
    avgRating: cnt > 0 ? (sum / cnt).toFixed(1) : null
  }
})

const sortedTimeline = computed(() => {
  const list = [...(commented.value || [])]
  list.sort((a, b) => {
    const ta = a.commentedAt ? new Date(a.commentedAt).getTime() : 0
    const tb = b.commentedAt ? new Date(b.commentedAt).getTime() : 0
    return tb - ta
  })
  return list
})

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
</script>

<style scoped>
.profile { max-width: 1200px; margin: 0 auto; }
.layout {
  display: grid;
  grid-template-columns: 1fr minmax(300px, 380px);
  gap: 1.5rem;
  align-items: start;
}
.main { display: flex; flex-direction: column; gap: 1.25rem; }
.card {
  background: var(--card-bg);
  border-radius: 12px;
  padding: 1.25rem;
  border: 1px solid var(--border);
  box-shadow: var(--shadow);
}
.card-h2 {
  font-size: 1.05rem;
  margin: 0 0 0.75rem;
  color: var(--text);
}
.profile-card { display: flex; gap: 1rem; align-items: flex-start; }
.avatar-lg {
  width: 86px;
  height: 86px;
  border-radius: 50%;
  object-fit: cover;
  border: 1px solid var(--border);
  flex-shrink: 0;
}
.info { min-width: 0; }
.info h1 { font-size: 1.6rem; margin-bottom: 0.35rem; }
.meta-line { font-size: 0.9rem; color: var(--muted); margin-bottom: 0.35rem; }
.meta-line .label { margin-right: 0.5rem; color: var(--muted); }
.sig { color: var(--text); line-height: 1.5; margin-bottom: 0.5rem; }
.joined { font-size: 0.85rem; color: var(--muted); margin: 0 0 0.35rem; }
.edit-row { margin: 0; }
.edit-link { font-size: 0.85rem; color: #e94560; text-decoration: none; }
.edit-link:hover { text-decoration: underline; }
.stats-row {
  display: flex;
  flex-wrap: wrap;
  gap: 1.25rem 2rem;
}
.stat { display: flex; flex-direction: column; gap: 0.25rem; }
.stat .num { font-size: 1.75rem; font-weight: 700; color: #e94560; line-height: 1.1; }
.stat .lab { font-size: 0.85rem; color: var(--muted); max-width: 12rem; }
.stat.muted .lab { color: var(--muted); font-size: 0.9rem; }
.timeline { list-style: none; margin: 0; padding: 0; }
.tl-item {
  display: flex;
  gap: 0.75rem;
  padding: 0.65rem 0;
  border-bottom: 1px solid var(--border);
}
.tl-item:last-child { border-bottom: none; }
.dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: #e94560;
  margin-top: 0.35rem;
  flex-shrink: 0;
}
.tl-body { min-width: 0; }
.tl-title {
  display: block;
  text-align: left;
  width: 100%;
  background: none;
  border: none;
  padding: 0;
  font: inherit;
  font-weight: 600;
  color: var(--text);
  cursor: pointer;
}
.tl-title:hover { color: #e94560; text-decoration: underline; }
.tl-meta { margin-top: 0.25rem; font-size: 0.85rem; color: var(--muted); display: flex; flex-wrap: wrap; gap: 0.75rem; }
.tl-rate { color: #ffc107; }
.board-hint { font-size: 0.8rem; color: var(--muted); margin: 0 0 0.75rem; }
.board textarea {
  width: 100%;
  background: var(--input-bg);
  color: var(--input-text);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 0.75rem;
  font: inherit;
  resize: vertical;
}
.board-actions { display: flex; justify-content: flex-end; margin-top: 0.5rem; }
.saved { margin-top: 0.5rem; color: #6ee7b7; font-size: 0.9rem; }
.side-card { padding: 1rem; }
.side-h3 { font-size: 1rem; margin-bottom: 0.75rem; }
.commented { display: flex; flex-direction: column; gap: 0.75rem; }
@media (min-width: 1080px) {
  .commented-dual {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 0.5rem;
  }
}
.c-item {
  display: flex;
  gap: 0.5rem;
  cursor: pointer;
  padding: 0.45rem;
  border-radius: 8px;
  border: 1px solid var(--border);
  min-width: 0;
}
.c-item:hover { background: var(--card-bg-2); }
.c-poster {
  width: 40px;
  height: 60px;
  object-fit: cover;
  border-radius: 4px;
  flex-shrink: 0;
}
@media (min-width: 1080px) {
  .commented-dual .c-poster { width: 36px; height: 54px; }
}
.c-title {
  font-weight: 500;
  font-size: 0.82rem;
  line-height: 1.3;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.c-rating { color: #ffc107; font-size: 0.75rem; margin-top: 0.15rem; }
.c-score { margin-left: 0.15rem; }
.c-time { font-size: 0.72rem; color: var(--muted); margin-top: 0.1rem; }
.empty { color: var(--muted); font-size: 0.9rem; }
.loading { text-align: center; padding: 4rem; color: var(--muted); }
@media (max-width: 900px) {
  .layout { grid-template-columns: 1fr; }
  .commented-dual { grid-template-columns: 1fr; }
}
</style>
