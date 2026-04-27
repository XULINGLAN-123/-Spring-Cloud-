<template>
  <div class="detail" v-if="movie">
    <button class="back" @click="$router.back()">← 返回</button>
    <div class="content">
      <img :src="resolvePosterSrc(movie.posterUrl) || 'https://placehold.co/300x450/1a1a2e/666?text=No+Poster'" :alt="movie.title" class="poster" />
      <div class="meta">
        <h1>{{ movie.title }}</h1>
        <p class="year">{{ movie.releaseYear }}</p>
        <div class="info-rows">
          <p v-if="movie.director"><span class="label">导演：</span>{{ movie.director }}</p>
          <p v-if="movie.casts"><span class="label">主演：</span>{{ movie.casts }}</p>
          <p v-if="movie.genres?.length"><span class="label">类型：</span>{{ movie.genres.join(' / ') }}</p>
          <p v-if="movie.region"><span class="label">地区：</span>{{ movie.region }}</p>
          <p v-if="movie.runtimeMinutes"><span class="label">片长：</span>{{ movie.runtimeMinutes }} 分钟</p>
          <p v-if="movie.releaseDate"><span class="label">上映时间：</span>{{ movie.releaseDate }}</p>
        </div>
        <div v-if="movie.ratingCount != null && movie.ratingCount > 0" class="avg-rating">
          <span class="stars">{{ '★'.repeat(Math.round(movie.avgRating || 0)) }}{{ '☆'.repeat(5 - Math.round(movie.avgRating || 0)) }}</span>
          <span class="score">{{ (movie.avgRating || 0).toFixed(1) }}</span>
          <span class="count">（{{ movie.ratingCount }} 人评分）</span>
        </div>
        <div v-if="userStore.isLoggedIn" class="rate-box">
          <span>观影状态：</span>
          <select v-model="watchStatus" @change="submitWatchStatus">
            <option value="watched">看过</option>
            <option value="unwatched">没看过</option>
          </select>
          <span v-if="watchStatus === 'watched'" class="rating-inline">
            <span class="sep">|</span>
            <span>我的评分：</span>
            <select v-model="myRating" @change="submitRating">
              <option value="">未评分</option>
              <option v-for="n in 5" :key="n" :value="n">{{ n }} 星</option>
            </select>
          </span>
        </div>
      </div>
    </div>

    <section class="summary" v-if="movie.description">
      <h2>剧情简介</h2>
      <p class="desc">{{ movie.description }}</p>
    </section>

    <section class="reviews">
      <h2>评论区（{{ reviews.length }} 条）</h2>
      <div v-if="userStore.isLoggedIn" class="review-form">
        <textarea v-model="newComment" placeholder="写下你的评论，与其他影迷交流..." maxlength="2000" rows="3"></textarea>
        <div class="form-footer">
          <span class="count-tip">{{ newComment.length }}/2000</span>
          <button @click="submitComment" :disabled="!newComment.trim() || (watchStatus === 'watched' && !myRating)">发表评论</button>
        </div>
        <p v-if="watchStatus === 'watched' && !myRating" class="rating-tip">提示：看过请先评分哦~~~</p>
      </div>
      <p v-else class="login-tip">登录后可发表评论</p>
      <ul class="review-list">
        <li v-for="r in reviews" :key="r.id" class="review-item">
          <div class="review-header">
            <router-link
              v-if="r.userId != null"
              class="nickname link"
              :to="{ name: 'UserPublic', params: { userId: String(r.userId) } }"
            >{{ r.nickname || '用户' + r.userId }}</router-link>
            <span v-else class="nickname">{{ r.nickname || '用户' }}</span>
            <span v-if="r.watched === false" class="watch-flag">没看过</span>
            <span v-else class="watch-flag watched">已看过</span>
            <span v-if="r.watched !== false && r.rating != null" class="user-rating">{{ '★'.repeat(Math.round(r.rating)) }}{{ '☆'.repeat(5 - Math.round(r.rating)) }} {{ r.rating }}</span>
            <span class="time">{{ formatTime(r.createdAt) }}</span>
          </div>
          <p class="review-content">{{ r.content }}</p>
        </li>
      </ul>
      <p v-if="reviews.length === 0" class="empty">暂无评论，快来抢沙发～</p>
    </section>
  </div>
  <div v-else class="loading">加载中...</div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getMovieDetail } from '../api/movie'
import { rateMovie } from '../api/rating'
import { getReviews, addReview } from '../api/review'
import { getWatchStatus, setWatchStatus } from '../api/watchStatus'
import { useUserStore } from '../stores/user'
import { resolvePosterSrc } from '../utils/poster'

const route = useRoute()
const userStore = useUserStore()
const movie = ref(null)
const myRating = ref('')
const watchStatus = ref('watched') // watched | unwatched
const reviews = ref([])
const newComment = ref('')

onMounted(async () => {
  const res = await getMovieDetail(route.params.id)
  if (res.code === 200 && res.data) {
    movie.value = res.data
    await loadMyWatchStatus()
    await loadMyRating()
    await loadReviews()
  }
})

async function loadMyWatchStatus() {
  if (!userStore.isLoggedIn) return
  try {
    const res = await getWatchStatus(route.params.id)
    if (res.code === 200) {
      const watched = res.data?.watched
      if (watched === false) watchStatus.value = 'unwatched'
      else if (watched === true) watchStatus.value = 'watched'
      // watched === null：未设置，默认按看过展示
    }
  } catch (e) {}
}

async function loadMyRating() {
  if (!userStore.isLoggedIn) return
  try {
    const res = await import('../api/rating').then(m => m.getMyRatings())
    if (res.code === 200 && res.data) {
      const r = res.data.find(x => x.movieId == route.params.id)
      if (r) myRating.value = String(Math.round(r.rating))
    }
  } catch (e) {}
}

async function loadReviews() {
  try {
    const res = await getReviews(route.params.id)
    if (res.code === 200 && res.data) reviews.value = res.data
  } catch (e) {}
}

async function submitRating() {
  if (!myRating.value) return
  await rateMovie(movie.value.id, Number(myRating.value))
}

async function submitWatchStatus() {
  if (!userStore.isLoggedIn) return
  const watched = watchStatus.value === 'watched'
  try {
    const res = await setWatchStatus(movie.value.id, watched)
    if (res.code !== 200) {
      alert(res.message || '保存观影状态失败')
    }
  } catch (e) {
    alert(e.message || '保存观影状态失败')
  }
}

async function submitComment() {
  if (!newComment.value.trim()) return
  if (watchStatus.value === 'watched' && !myRating.value) {
    alert('已看过请先评分后再发表评论；没看过请选择“没看过”后可直接评论')
    return
  }
  try {
    const res = await addReview(movie.value.id, newComment.value.trim())
    if (res.code === 200) {
      newComment.value = ''
      await loadReviews()
      const detailRes = await getMovieDetail(route.params.id)
      if (detailRes.code === 200) movie.value = detailRes.data
    } else {
      alert(res.message || '发表失败')
    }
  } catch (e) {
    alert(e.message || '发表失败')
  }
}

function pad(n) {
  return n < 10 ? '0' + n : '' + n
}

function formatTime(str) {
  if (!str) return ''
  const d = new Date(str)
  const y = d.getFullYear()
  const m = pad(d.getMonth() + 1)
  const day = pad(d.getDate())
  const h = pad(d.getHours())
  const min = pad(d.getMinutes())
  const s = pad(d.getSeconds())
  return `${y}-${m}-${day} ${h}:${min}:${s}`
}
</script>

<style scoped>
.detail { max-width: 900px; margin: 0 auto; }
.back { margin-bottom: 1rem; background: transparent; color: #e94560; }
.content { display: flex; gap: 2rem; flex-wrap: wrap; }
.poster { width: 280px; aspect-ratio: 2/3; object-fit: cover; border-radius: 12px; background: var(--card-bg-2); border: 1px solid var(--border); }
.meta { flex: 1; min-width: 280px; }
.meta h1 { font-size: 2rem; margin-bottom: 0.5rem; }
.year { color: var(--muted); margin-bottom: 0.5rem; }
.info-rows { color: var(--text); font-size: 0.9rem; line-height: 1.6; }
.info-rows .label { color: var(--muted); }
.avg-rating { margin: 0.5rem 0; }
.avg-rating .stars { color: #e94560; }
.avg-rating .score { font-weight: bold; margin-left: 0.25rem; }
.avg-rating .count { color: var(--muted); font-size: 0.9rem; margin-left: 0.25rem; }
.summary { margin-top: 2rem; }
.summary h2 { font-size: 1.1rem; margin-bottom: 0.75rem; }
.desc { line-height: 1.8; color: var(--text); }
.rate-box { margin-top: 1.5rem; }
.rate-box select { margin-left: 0.5rem; }
.rating-inline { margin-left: 0.75rem; }
.sep { margin: 0 0.5rem; color: var(--border); }

.reviews { margin-top: 3rem; padding-top: 2rem; border-top: 1px solid var(--border); }
.reviews h2 { font-size: 1.2rem; margin-bottom: 1rem; }
.review-form textarea {
  width: 100%; padding: 0.75rem; border-radius: 8px;
  background: var(--input-bg); color: var(--input-text); border: 1px solid var(--border);
  resize: vertical; font: inherit;
}
.form-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 0.5rem; }
.count-tip { font-size: 0.85rem; color: var(--muted); }
.rating-tip { margin-top: 0.5rem; color: var(--muted); font-size: 0.85rem; }
.review-list { list-style: none; margin-top: 1rem; }
.review-item {
  padding: 1rem; background: var(--card-bg); border-radius: 8px; margin-bottom: 0.75rem; border: 1px solid var(--border);
}
.review-header { display: flex; align-items: center; gap: 1rem; margin-bottom: 0.5rem; }
.nickname { font-weight: 500; color: #e94560; }
.nickname.link { text-decoration: none; cursor: pointer; }
.nickname.link:hover { text-decoration: underline; }
.watch-flag { font-size: 0.85rem; color: var(--muted); border: 1px solid var(--border); padding: 0.1rem 0.5rem; border-radius: 999px; }
.watch-flag.watched { color: #c7f9cc; border-color: rgba(199, 249, 204, 0.25); }
.user-rating { color: #ffc107; font-size: 0.9rem; }
.time { color: var(--muted); font-size: 0.85rem; }
.review-content { color: var(--text); line-height: 1.6; white-space: pre-wrap; }
.login-tip { color: var(--muted); margin-bottom: 1rem; }
.empty { color: var(--muted); padding: 2rem; text-align: center; }
.loading { text-align: center; padding: 4rem; }
</style>
