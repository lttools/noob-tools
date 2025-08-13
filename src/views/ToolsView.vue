<template>
  <div class="tools-page">
    <el-card class="tools-card">
      <template #header>
        <div class="card-header">
          <h2>在线工具箱</h2>
          <p>提供各种实用的在线工具</p>
        </div>
      </template>
      
      <div class="tools-grid">
        <el-card 
          class="tool-card" 
          shadow="hover" 
          @click="goToTool('heic-converter')"
        >
          <div class="tool-content">
            <div class="tool-icon">
              <el-icon size="40" color="#409EFF">
                <Picture />
              </el-icon>
            </div>
            <h3>HEIC转JPG</h3>
            <p>将苹果设备拍摄的HEIC格式照片转换为广泛兼容的JPG格式</p>
          </div>
        </el-card>
        
        <el-card 
          class="tool-card" 
          shadow="hover" 
          @click="goToTool('image-to-base64')"
        >
          <div class="tool-content">
            <div class="tool-icon">
              <el-icon size="40" color="#67C23A">
                <Document />
              </el-icon>
            </div>
            <h3>图片转Base64</h3>
            <p>将图片文件转换为Base64编码格式，便于嵌入到网页中</p>
          </div>
        </el-card>
        
        <el-card 
          class="tool-card" 
          shadow="hover" 
          @click="goToTool('image-compressor')"
        >
          <div class="tool-content">
            <div class="tool-icon">
              <el-icon size="40" color="#E6A23C">
                <ScaleToOriginal />
              </el-icon>
            </div>
            <h3>图片压缩</h3>
            <p>在保持视觉质量的同时减小图片文件大小，优化网页加载速度</p>
          </div>
        </el-card>
        
        <el-card 
          class="tool-card" 
          shadow="hover" 
          @click="goToTool('json-formatter')"
        >
          <div class="tool-content">
            <div class="tool-icon">
              <el-icon size="40" color="#909399">
                <DataAnalysis />
              </el-icon>
            </div>
            <h3>JSON格式化</h3>
            <p>验证并格式化JSON字符串，提供详细的错误定位信息</p>
          </div>
        </el-card>
        
        <el-card 
          class="tool-card" 
          shadow="hover" 
          @click="goToTool('text-compare')"
        >
          <div class="tool-content">
            <div class="tool-icon">
              <el-icon size="40" color="#F56C6C">
                <Edit />
              </el-icon>
            </div>
            <h3>文本对比</h3>
            <p>对比两段文本的差异，高亮显示不同之处</p>
          </div>
        </el-card>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { Picture, Document, ScaleToOriginal, DataAnalysis, Edit } from '@element-plus/icons-vue'

const router = useRouter()

const goToTool = (toolName: string) => {
  router.push(`/${toolName}`)
}
</script>

<style scoped>
.tools-page {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.tools-card {
  margin-bottom: 30px;
}

.card-header {
  text-align: center;
}

.card-header h2 {
  margin-bottom: 10px;
  font-size: 2rem;
}

.tools-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 30px;
  margin-top: 30px;
}

.tool-card {
  cursor: pointer;
  transition: transform 0.3s, box-shadow 0.3s;
  height: 100%;
}

.tool-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 10px 20px rgba(0, 0, 0, 0.15);
}

.tool-content {
  text-align: center;
  padding: 30px 20px;
}

.tool-icon {
  margin-bottom: 20px;
}

.tool-content h3 {
  margin-bottom: 15px;
  font-size: 1.5rem;
}

.tool-content p {
  color: #666;
  font-size: 16px;
  line-height: 1.6;
}
</style>