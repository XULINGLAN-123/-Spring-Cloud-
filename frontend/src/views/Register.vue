<template>
  <div class="auth-page">
    <div class="form-box">
      <h1>注册</h1>
      <p class="hint">注册页面已升级为两步流程，请使用新路由：<router-link to="/register">前往注册</router-link></p>
    </div>
  </div>
</template>

<script setup>
// 保留旧文件避免老引用报错；实际注册页已拆分为 RegisterStep1/RegisterStep2
</script>

<style scoped>
.auth-page { display: flex; justify-content: center; padding: 4rem 0; }
.form-box {
  width: 320px;
  padding: 2rem;
  background: #16213e;
  border-radius: 12px;
}
.form-box h1 { margin-bottom: 1rem; text-align: center; }
.hint { color: #888; font-size: 0.9rem; line-height: 1.7; }
.form-box p { text-align: center; margin-top: 1rem; color: #888; }
</style>
