<template>
  <div class="about-page">
    <el-card class="about-card">
      <template #header>
        <div class="card-header">
          <h2>关于我们</h2>
        </div>
      </template>
      
      <div class="about-content">
        <h3>项目介绍</h3>
        <p>
          在线图片工具箱是一个基于Vue 3和Element Plus的纯前端工具集，
          提供多种实用的图片处理功能。所有处理都在浏览器端完成，
          无需上传图片到服务器，充分保护用户隐私。
        </p>
        
        <h3>核心功能</h3>
        <el-row :gutter="20">
          <el-col :span="12">
            <div class="feature-item">
              <h4>
                <el-icon class="feature-icon" color="#409EFF">
                  <Picture />
                </el-icon>
                HEIC转JPG转换器
              </h4>
              <p>专门处理苹果设备拍摄的HEIC格式照片，转换为广泛兼容的JPG格式，保持高质量转换。</p>
            </div>
          </el-col>
          <el-col :span="12">
            <div class="feature-item">
              <h4>
                <el-icon class="feature-icon" color="#67C23A">
                  <Document />
                </el-icon>
                图片转Base64编码工具
              </h4>
              <p>将各种格式的图片文件转换为Base64编码格式，便于将图片嵌入到网页中，支持一键复制功能。</p>
            </div>
          </el-col>
        </el-row>
        
        <el-row :gutter="20">
          <el-col :span="12">
            <div class="feature-item">
              <h4>
                <el-icon class="feature-icon" color="#E6A23C">
                  <ScaleToOriginal />
                </el-icon>
                图片压缩工具
              </h4>
              <p>在保持视觉质量的同时减小图片文件大小，支持多种输出格式和参数调节，显示压缩效果对比。</p>
            </div>
          </el-col>
          <el-col :span="12">
            <div class="feature-item">
              <h4>
                <el-icon class="feature-icon" color="#909399">
                  <DataAnalysis />
                </el-icon>
                JSON格式化工具
              </h4>
              <p>验证并格式化JSON字符串，提供详细的错误定位信息，帮助开发者快速发现JSON语法错误。</p>
            </div>
          </el-col>
        </el-row>
        
        <el-row :gutter="20">
          <el-col :span="12">
            <div class="feature-item">
              <h4>
                <el-icon class="feature-icon" color="#F56C6C">
                  <Edit />
                </el-icon>
                文本对比工具
              </h4>
              <p>对比两段文本的差异，高亮显示不同之处，支持字符级别的差异标记。</p>
            </div>
          </el-col>
          <el-col :span="12">
            <div class="feature-item">
              <h4>
                <el-icon class="feature-icon" color="#409EFF">
                  <Lock />
                </el-icon>
                隐私保护
              </h4>
              <p>所有图片处理都在浏览器端完成，图片文件不会上传到任何服务器，充分保护用户隐私。</p>
            </div>
          </el-col>
        </el-row>
        
        <h3>技术特点</h3>
        <ul>
          <li>纯前端实现，无需后端服务器</li>
          <li>响应式设计，支持PC和移动设备</li>
          <li>使用Vue 3和Element Plus构建</li>
          <li>完整的Docker支持，便于部署</li>
          <li>支持Docker Swarm集群部署</li>
        </ul>
        
        <h3>开源协议</h3>
        <p>
          本项目采用MIT许可证，是一个开源项目。欢迎贡献代码、报告问题或提出改进建议。
        </p>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { Picture, Document, ScaleToOriginal, DataAnalysis, Edit, Lock } from '@element-plus/icons-vue'
</script>

<style scoped>
.about-page {
  max-width: 1200px;
  margin: 0 auto;
  padding: 20px;
}

.about-card {
  margin-bottom: 30px;
}

.card-header {
  text-align: center;
}

.card-header h2 {
  margin-bottom: 10px;
  font-size: 2rem;
}

.about-content h3 {
  margin: 30px 0 20px 0;
  font-size: 1.5rem;
  color: #333;
}

.about-content h4 {
  margin: 20px 0 10px 0;
  font-size: 1.2rem;
  display: flex;
  align-items: center;
}

.feature-icon {
  margin-right: 10px;
}

.about-content p {
  color: #666;
  line-height: 1.6;
  margin-bottom: 15px;
}

.about-content ul {
  padding-left: 20px;
  margin: 15px 0;
}

.about-content li {
  margin-bottom: 10px;
  color: #666;
  line-height: 1.6;
}
</style>
