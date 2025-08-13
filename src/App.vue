<script setup lang="ts">
import { RouterLink, RouterView } from 'vue-router'
</script>

<template>
  <div class="common-layout">
    <el-container>
      <el-header>
        <el-menu 
          :default-active="$route.path" 
          mode="horizontal" 
          router
          background-color="#545c64"
          text-color="#fff"
          active-text-color="#ffd04b"
        >
          <el-menu-item index="/">首页</el-menu-item>
          <el-menu-item index="/tools">工具箱</el-menu-item>
          <el-menu-item index="/about">关于</el-menu-item>
        </el-menu>
      </el-header>
      
      <el-main>
        <div class="main-wrapper">
          <div class="main-container">
            <RouterView />
          </div>
        </div>
      </el-main>
      
      <el-footer style="text-align: center; padding: 20px;">
        <p>© 2025 在线工具箱 | 完全在浏览器中运行 | 无需上传 | 保护隐私</p>
      </el-footer>
    </el-container>
  </div>
</template>

<style scoped>
.common-layout {
  min-height: 100vh;
}

.el-header {
  padding: 0;
}

.el-main {
  background-color: #f5f5f5;
  padding: 20px 0;
}

.main-wrapper {
  width: 100%;
  display: flex;
  justify-content: center;
}

.main-container {
  max-width: 1400px;
  width: 100%;
  padding: 0 20px;
}

.el-footer {
  background-color: #f5f5f5;
}
</style>
