<script setup lang="ts">
import { useRouter } from 'vue-router'
import { Picture, Document, ScaleToOriginal, DataAnalysis, Edit, Lock } from '@element-plus/icons-vue'

const router = useRouter()

const goToTools = () => {
  router.push('/tools')
}

const goToTool = (toolPath: string) => {
  router.push(toolPath)
}
</script>

<template>
  <main class="home-page">
    <div class="hero-section">
      <h1>在线图片工具箱</h1>
      <p>提供多种实用的图片处理工具，完全在浏览器中运行，保护您的隐私</p>
      <el-button type="primary" @click="goToTools" size="large">
        浏览所有工具
      </el-button>
    </div>
    
    <div class="features-section">
      <el-row :gutter="30">
        <el-col :span="8">
          <div class="feature-card" @click="goToTool('/heic-converter')">
            <div class="feature-icon">
              <el-icon size="40" color="#409EFF">
                <Picture />
              </el-icon>
            </div>
            <h3>HEIC转JPG</h3>
            <p>将苹果设备拍摄的HEIC格式照片转换为广泛兼容的JPG格式</p>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="feature-card" @click="goToTool('/image-to-base64')">
            <div class="feature-icon">
              <el-icon size="40" color="#67C23A">
                <Document />
              </el-icon>
            </div>
            <h3>图片转Base64</h3>
            <p>将图片文件转换为Base64编码格式，便于嵌入到网页中</p>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="feature-card" @click="goToTool('/image-compressor')">
            <div class="feature-icon">
              <el-icon size="40" color="#E6A23C">
                <ScaleToOriginal />
              </el-icon>
            </div>
            <h3>图片压缩</h3>
            <p>在保持视觉质量的同时减小图片文件大小，优化网页加载速度</p>
          </div>
        </el-col>
      </el-row>
      
      <el-row :gutter="30" style="margin-top: 30px;">
        <el-col :span="8">
          <div class="feature-card" @click="goToTool('/json-formatter')">
            <div class="feature-icon">
              <el-icon size="40" color="#909399">
                <DataAnalysis />
              </el-icon>
            </div>
            <h3>JSON格式化</h3>
            <p>验证并格式化JSON字符串，提供详细的错误定位信息</p>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="feature-card" @click="goToTool('/text-compare')">
            <div class="feature-icon">
              <el-icon size="40" color="#F56C6C">
                <Edit />
              </el-icon>
            </div>
            <h3>文本对比</h3>
            <p>对比两段文本的差异，高亮显示不同之处</p>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="feature-card">
            <div class="feature-icon">
              <el-icon size="40" color="#409EFF">
                <Lock />
              </el-icon>
            </div>
            <h3>隐私保护</h3>
            <p>所有处理都在浏览器端完成，图片文件不会上传到任何服务器</p>
          </div>
        </el-col>
      </el-row>
    </div>
  </main>
</template>

<style scoped>
.home-page {
  max-width: 1200px;
  margin: 0 auto;
  padding: 20px;
}

.hero-section {
  text-align: center;
  margin-bottom: 50px;
  padding: 60px 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 10px;
  color: white;
}

.hero-section h1 {
  font-size: 2.5rem;
  margin-bottom: 20px;
}

.hero-section p {
  font-size: 1.2rem;
  margin-bottom: 30px;
  max-width: 800px;
  margin-left: auto;
  margin-right: auto;
}

.features-section {
  margin-top: 40px;
}

.feature-card {
  text-align: center;
  padding: 30px 20px;
  border: 1px solid #ebeef5;
  border-radius: 8px;
  transition: all 0.3s;
  height: 100%;
  box-sizing: border-box;
  cursor: pointer;
}

.feature-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 10px 20px rgba(0, 0, 0, 0.1);
}

.feature-icon {
  margin-bottom: 20px;
}

.feature-card h3 {
  margin-bottom: 15px;
  font-size: 1.3rem;
}

.feature-card p {
  color: #666;
  line-height: 1.6;
}
</style>
