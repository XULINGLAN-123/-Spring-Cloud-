<template>
  <div class="recommend">
    <h1>为你推荐</h1>
    <p class="tip">基于你的评分，我们为你精选了这些电影</p>
    <div v-if="list.length" class="movie-grid">
      <div v-for="m in list" :key="m.id" class="card" @click="goDetail(m.id)">
        <img :src="resolvePosterSrc(m.posterUrl) || 'https://placehold.co/300x450/1a1a2e/666?text=No+Poster'" :alt="m.title" class="poster" />
        <div class="info">
          <h3>{{ m.title }}</h3>
          <span class="year">{{ m.releaseYear }}</span>
          <span v-if="m.genres?.length" class="genres">{{ m.genres.join(' / ') }}</span>
        </div>
      </div>
    </div>
    <p v-else class="empty">暂无推荐，多给电影打分可获得个性化推荐哦～</p>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getRecommend } from '../api/movie'
import { resolvePosterSrc } from '../utils/poster'

const router = useRouter()
const list = ref([])

onMounted(async () => {
  const res = await getRecommend()
  if (res.code === 200 && res.data) list.value = res.data
})

function goDetail(id) {
  router.push(`/movies/${id}`)
}
</script>

<style scoped>
.recommend { max-width: 1200px; margin: 0 auto; }
h1 { margin-bottom: 0.5rem; }
.tip { color: #888; margin-bottom: 1.5rem; }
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
.tip { color: var(--muted); margin-bottom: 1.5rem; }
.year, .genres { font-size: 0.85rem; color: var(--muted); }
.empty { color: var(--muted); padding: 3rem; text-align: center; }
</style>
