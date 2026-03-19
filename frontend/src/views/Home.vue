<template>
  <div class="home">
    <h1>欢迎来到 CineSense</h1>
    <p class="subtitle">发现好电影，遇见惊喜</p>

    <div v-if="featured.length" class="hero">
      <div class="hero-main" @click="goDetail(featured[activeIndex].id)">
        <img
          class="hero-poster"
          :src="resolvePosterSrc(featured[activeIndex].posterUrl) || noPoster"
          :alt="featured[activeIndex].title"
        />
        <div class="hero-info">
          <h2>{{ featured[activeIndex].title }}</h2>
          <p class="hero-meta">
            <span v-if="featured[activeIndex].releaseYear">{{ featured[activeIndex].releaseYear }}</span>
            <span v-if="featured[activeIndex].genres?.length"> · {{ featured[activeIndex].genres.join(' / ') }}</span>
          </p>
          <p class="hero-desc">{{ featured[activeIndex].description || '点击查看详情' }}</p>
        </div>
        <button type="button" class="hero-nav prev" @click.stop="prev">&#8249;</button>
        <button type="button" class="hero-nav next" @click.stop="next">&#8250;</button>
      </div>
      <div class="hero-thumbs">
        <button
          v-for="(m, idx) in featured"
          :key="m.id"
          type="button"
          class="thumb"
          :class="{ active: idx === activeIndex }"
          @click="setActive(idx)"
        >
          <img :src="resolvePosterSrc(m.posterUrl) || noPoster" :alt="m.title" />
        </button>
      </div>
    </div>

    <div v-if="hotMovies.length" class="section">
      <h2>热门电影</h2>
      <div class="movie-grid">
        <div v-for="m in hotMovies" :key="m.id" class="card" @click="goDetail(m.id)">
          <img :src="resolvePosterSrc(m.posterUrl) || noPoster" :alt="m.title" class="poster" />
          <div class="info">
            <h3>{{ m.title }}</h3>
            <span class="year">{{ m.releaseYear }}</span>
            <span v-if="m.genres?.length" class="genres">{{ m.genres.join(' / ') }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed, onBeforeUnmount } from 'vue'
import { useRouter } from 'vue-router'
import { getMovieList } from '../api/movie'
import { resolvePosterSrc } from '../utils/poster'

const router = useRouter()
const movies = ref([])
const activeIndex = ref(0)
const timer = ref(null)
const noPoster = 'https://placehold.co/300x450/ffffff/cccccc?text=No+Poster'

onMounted(async () => {
  try {
    const res = await getMovieList({ page: 1, size: 15, order: 'asc' })
    if (res.code === 200 && res.data) movies.value = res.data.list || []
  } catch (e) {
    console.error(e)
  }
  startAuto()
})

onBeforeUnmount(stopAuto)

const featured = computed(() => movies.value.slice(0, 10))
const hotMovies = computed(() => movies.value.slice(0, 15))

function goDetail(id) {
  router.push(`/movies/${id}`)
}

function next() {
  if (!featured.value.length) return
  activeIndex.value = (activeIndex.value + 1) % featured.value.length
}

function prev() {
  if (!featured.value.length) return
  activeIndex.value = (activeIndex.value - 1 + featured.value.length) % featured.value.length
}

function setActive(idx) {
  activeIndex.value = idx
  restartAuto()
}

function startAuto() {
  stopAuto()
  if (!featured.value.length) return
  timer.value = setInterval(next, 5000)
}

function stopAuto() {
  if (timer.value) {
    clearInterval(timer.value)
    timer.value = null
  }
}

function restartAuto() {
  stopAuto()
  startAuto()
}
</script>

<style scoped>
.home { max-width: 1200px; margin: 0 auto; }
h1 { font-size: 2.5rem; margin-bottom: 0.5rem; color: #e94560; }
.subtitle { color: var(--muted); margin-bottom: 2rem; }
.hero {
  margin-bottom: 2rem;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}
.hero-main {
  position: relative;
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 1.5rem;
  padding: 1.25rem;
  border-radius: 16px;
  background: var(--card-bg);
  border: 1px solid var(--border);
  box-shadow: var(--shadow);
  cursor: pointer;
}
.hero-poster {
  width: 100%;
  aspect-ratio: 2/3;
  border-radius: 12px;
  object-fit: cover;
  background: var(--card-bg-2);
}
.hero-info h2 { font-size: 1.6rem; margin-bottom: 0.25rem; }
.hero-meta { color: var(--muted); margin-bottom: 0.75rem; font-size: 0.95rem; }
.hero-desc {
  color: var(--text);
  max-height: 4.2rem;
  overflow: hidden;
  text-overflow: ellipsis;
}
.hero-nav {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  width: 32px;
  height: 32px;
  border-radius: 999px;
  border: 1px solid var(--border);
  background: rgba(255, 255, 255, 0.85);
  color: #111;
  display: flex;
  align-items: center;
  justify-content: center;
}
.hero-nav.prev { left: 8px; }
.hero-nav.next { right: 8px; }
.hero-thumbs {

  display: flex;
  justify-content: space-between; /* 平均分布，左右顶满 */
  gap: 0;                         /* 让 10 张图连成一排 */
  overflow-x: hidden;             /* 这里不再需要横向滚动 */
  
}
.thumb {
  border: none;
  padding: 0;
  background: transparent;
  flex: 1 1 0;                    /* 每个缩略图占 1/10 宽度 */
  display: flex;
  justify-content: center;
}
.thumb img {
  width: 80%;                     /* 适度缩小，防止太挤 */
  height: auto;
  aspect-ratio: 2/3;
  object-fit: cover;
  border-radius: 6px;
  background: var(--card-bg-2);
}
.thumb.active {
  border: none;
  outline: 2px solid var(--accent);
  outline-offset: 2px;
}
.section h2 { margin-bottom: 1rem; font-size: 1.3rem; }
.movie-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
  gap: 1.5rem;
}
.card { cursor: pointer; }
.poster {
  width: 100%;
  aspect-ratio: 2/3;
  object-fit: cover;
  background: var(--card-bg-2);
}
.info { padding: 0.75rem; }
.info h3 { font-size: 1rem; margin-bottom: 0.25rem; }
.year, .genres { font-size: 0.85rem; color: var(--muted); }
@media (max-width: 768px) {
  .hero-main {
    grid-template-columns: 1fr;
  }
}
</style>
