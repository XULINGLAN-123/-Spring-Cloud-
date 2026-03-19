<template>
  <div class="admin-home">
    <h1>超级管理员后台</h1>
    <p class="hint">请选择要管理的模块：</p>
    <div class="cards">
      <router-link class="card" to="/admin/movies">
        <div class="title">影片管理</div>
        <div class="desc">对影片进行增删改查、维护海报与元数据</div>
      </router-link>
      <router-link class="card" to="/admin/users">
        <div class="title">用户管理</div>
        <div class="desc">查看用户列表、设置角色、重置密码、删除账号</div>
      </router-link>
    </div>
  </div>
</template>

<script setup>
import { useUserStore } from '../stores/user'
import { useRouter } from 'vue-router'

const userStore = useUserStore()
const router = useRouter()
if (userStore.role !== 'SUPER_ADMIN') router.replace('/')
</script>

<style scoped>
.admin-home { max-width: 960px; margin: 0 auto; }
.hint { color: var(--muted); margin-bottom: 1rem; }
.cards { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1rem; }
.card {
  display: block;
  padding: 1.25rem;
  border-radius: 12px;
  background: var(--card-bg);
  border: 1px solid var(--border);
  color: inherit;
  text-decoration: none;
  box-shadow: var(--shadow);
}
.card:hover { border-color: rgba(233, 69, 96, 0.35); }
.title { font-size: 1.1rem; font-weight: 600; margin-bottom: 0.5rem; }
.desc { color: var(--muted); line-height: 1.6; }
@media (max-width: 720px) {
  .cards { grid-template-columns: 1fr; }
}
</style>

