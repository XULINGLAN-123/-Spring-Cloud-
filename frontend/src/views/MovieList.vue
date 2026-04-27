<template>
  <div class="movie-list">
    <h1>电影列表</h1>
    <div class="toolbar">
      <input v-model="keyword" placeholder="搜索电影名" @keyup.enter="search" />
      <select v-model="genre">
        <option value="">全部类型</option>
        <option v-for="g in genres" :key="g.id" :value="g.name">{{ g.name }}</option>
      </select>
      <button @click="search">搜索</button>
    </div>
    <div class="movie-grid">
      <div v-for="m in movies" :key="m.id" class="card" @click="goDetail(m.id)">
        <img :src="resolvePosterSrc(m.posterUrl) || 'https://placehold.co/300x450/1a1a2e/666?text=No+Poster'" :alt="m.title" class="poster" />
        <div class="info">
          <h3>{{ m.title }}</h3>
          <span class="year">{{ m.releaseYear }}</span>
          <span v-if="m.genres?.length" class="genres">{{ m.genres.join(' / ') }}</span>
        </div>
      </div>
    </div>
    <div class="pagination">
      <button type="button" :disabled="page <= 1" @click="page--; load()">上一页</button>
      <span class="page-info">第 {{ page }} 页 / 共 {{ totalPages }} 页</span>
      <div class="page-jump">
        <label for="page-jump-input">跳转</label>
        <input
          id="page-jump-input"
          v-model.number="jumpPage"
          type="number"
          :min="1"
          :max="totalPages"
          step="1"
          @keyup.enter="jumpToPage"
        />
        <button type="button" class="btn-jump" @click="jumpToPage">确定</button>
      </div>
      <button type="button" :disabled="page >= totalPages" @click="page++; load()">下一页</button>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { getMovieList, getGenres } from '../api/movie'
import { resolvePosterSrc } from '../utils/poster'

const router = useRouter()
const movies = ref([])
const genres = ref([])
const keyword = ref('')
const genre = ref('')
const page = ref(1)
const jumpPage = ref(1)
const total = ref(0)
const size = 15

const totalPages = computed(() => Math.ceil(total.value / size) || 1)

watch(page, (p) => {
  jumpPage.value = p
})

function jumpToPage() {
  let n = Math.trunc(Number(jumpPage.value))
  if (!Number.isFinite(n)) return
  const max = totalPages.value
  n = Math.min(Math.max(1, n), max)
  jumpPage.value = n
  page.value = n
  load()
}

async function load() {
  const res = await getMovieList({
    page: page.value,
    size,
    keyword: keyword.value || undefined,
    genre: genre.value || undefined
  })
  if (res.code === 200 && res.data) {
    movies.value = res.data.list || []
    total.value = res.data.total || 0
  }
}

function search() {
  page.value = 1
  load()
}

watch([keyword, genre], () => { page.value = 1 })

onMounted(async () => {
  const gRes = await getGenres()
  if (gRes.code === 200) genres.value = gRes.data || []
  load()
})

function goDetail(id) {
  router.push(`/movies/${id}`)
}
</script>

<style scoped>
.movie-list { max-width: 1200px; margin: 0 auto; }
h1 { margin-bottom: 1rem; }
.toolbar { display: flex; gap: 1rem; margin-bottom: 1.5rem; }
.toolbar input { flex: 1; max-width: 300px; }
.toolbar select { width: 120px; }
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
.pagination {
  margin-top: 2rem;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.75rem 1rem;
}
.page-info { white-space: nowrap; }
.page-jump {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}
.page-jump label {
  font-size: 0.9rem;
  color: var(--muted);
  white-space: nowrap;
}
.page-jump input {
  width: 4rem;
  padding: 0.35rem 0.5rem;
  border-radius: 6px;
  border: 1px solid var(--border, #333);
  background: var(--card-bg-2, #16213e);
  color: var(--text, #eee);
  text-align: center;
}
.page-jump input::-webkit-outer-spin-button,
.page-jump input::-webkit-inner-spin-button {
  -webkit-appearance: none;
  margin: 0;
}
.page-jump input[type='number'] {
  appearance: textfield;
  -moz-appearance: textfield;
}
.page-jump .btn-jump {
  padding: 0.35rem 0.75rem;
  font-size: 0.9rem;
}
</style>
