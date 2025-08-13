<template>
  <div class="heic-converter">
    <el-card class="converter-card">
      <template #header>
        <div class="card-header">
          <h2>HEIC转JPG图片转换器</h2>
        </div>
      </template>
      
      <div class="converter-content">
        <!-- 上传区域 -->
        <el-upload
          class="upload-area"
          drag
          :auto-upload="false"
          :show-file-list="false"
          :on-change="handleFileChange"
          accept=".heic,.HEIC"
        >
          <el-icon class="el-icon--upload">
            <upload-filled />
          </el-icon>
          <div class="el-upload__text">
            将HEIC文件拖到此处，或 <em>点击上传</em>
          </div>
          <template #tip>
            <div class="el-upload__tip">
              支持格式: .heic, .HEIC
            </div>
          </template>
        </el-upload>
        
        <!-- 预览区域 -->
        <div v-if="originalPreview || convertedPreview" class="preview-section">
          <h3 class="section-title">图片预览</h3>
          <div class="preview-container">
            <div class="preview-box">
              <h4 class="preview-title">原始图片 (HEIC)</h4>
              <div v-if="originalPreview" class="preview-img-container">
                <img :src="originalPreview" alt="原始图片预览" class="preview-img" />
              </div>
              <div v-else class="no-preview">未选择图片</div>
            </div>
            
            <div class="preview-box">
              <h4 class="preview-title">转换结果 (JPG)</h4>
              <div v-if="convertedPreview" class="preview-img-container">
                <img :src="convertedPreview" alt="转换结果预览" class="preview-img" />
              </div>
              <div v-else class="no-preview">等待转换</div>
            </div>
          </div>
          
          <!-- 操作按钮 -->
          <div class="action-buttons">
            <el-button 
              type="primary" 
              :loading="isConverting" 
              @click="convertImage"
              :disabled="!heicFile || isConverting"
            >
              {{ isConverting ? '转换中...' : '转换图片' }}
            </el-button>
            
            <el-button 
              type="success" 
              @click="downloadImage"
              :disabled="!convertedPreview"
            >
              下载图片
            </el-button>
            
            <el-button @click="resetConverter">重新开始</el-button>
          </div>
        </div>
        
        <!-- 状态显示 -->
        <div v-if="statusMessage" class="status-area">
          <el-alert 
            :type="statusType" 
            :closable="false" 
            :title="statusMessage"
          />
        </div>
      </div>
    </el-card>
    
    <!-- 信息说明 -->
    <el-card class="info-card">
      <template #header>
        <div class="card-header">
          <h3>关于HEIC格式</h3>
        </div>
      </template>
      <div class="info-content">
        <p>HEIC（High Efficiency Image Container）是苹果公司采用的图像格式，相比JPG格式：</p>
        <ul>
          <li>提供更高质量的图像（通常为原图的2倍）</li>
          <li>文件大小比JPG小约50%</li>
          <li>支持透明通道和16位颜色</li>
        </ul>
        <p>但是，HEIC格式在Windows设备和许多网络服务中兼容性不佳。本工具帮助您将HEIC转换为广泛支持的JPG格式，同时尽可能保持图像质量。</p>
        <p><strong>注意：</strong> 所有转换操作在您的浏览器中完成，图片不会上传到任何服务器，充分保护您的隐私。</p>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onUnmounted } from 'vue'
import { UploadFilled } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import heic2any from 'heic2any'
import { ImageCompressor } from '@/utils/ImageCompressor'

// 定义响应式数据
const heicFile = ref<File | null>(null)
const originalPreview = ref<string | null>(null)
const convertedPreview = ref<string | null>(null)
const isConverting = ref(false)
const statusMessage = ref('')
const statusType = ref<'info' | 'success' | 'warning' | 'error'>('info')

// 处理文件选择
const handleFileChange = async (file: any) => {
  const rawFile = file.raw
  
  // 检查文件类型
  if (!rawFile.name.toLowerCase().endsWith('.heic')) {
    ElMessage.error('请选择HEIC格式的图片文件！')
    return
  }
  
  heicFile.value = rawFile
  
  // 清理之前的预览URL
  if (originalPreview.value) {
    URL.revokeObjectURL(originalPreview.value)
    originalPreview.value = null
  }
  
  // 直接转换HEIC文件为JPG用于预览
  try {
    statusMessage.value = '正在处理图片...'
    statusType.value = 'info'
    
    // 使用heic2any进行转换以创建预览
    const jpegBlob = await heic2any({
      blob: rawFile,
      toType: 'image/jpeg',
      quality: 0.9
    }) as Blob
    
    // 创建转换后的预览URL
    originalPreview.value = URL.createObjectURL(jpegBlob)
    statusMessage.value = '图片已加载，可以进行转换'
    statusType.value = 'success'
  } catch (error) {
    console.error('预览转换错误:', error)
    statusMessage.value = `预览加载失败: ${(error as Error).message}`
    statusType.value = 'error'
    ElMessage.error(`预览加载失败: ${(error as Error).message}`)
    // 即使预览失败，也保留文件用于转换
  }
  
  // 重置转换结果
  if (convertedPreview.value) {
    URL.revokeObjectURL(convertedPreview.value)
    convertedPreview.value = null
  }
  statusMessage.value = ''
}

// 转换图片
const convertImage = async () => {
  if (!heicFile.value) {
    ElMessage.warning('请先选择HEIC文件！')
    return
  }
  
  try {
    isConverting.value = true
    statusMessage.value = '正在转换图片...'
    statusType.value = 'info'
    
    // 使用heic2any进行转换，保持高质量
    const jpegBlob = await heic2any({
      blob: heicFile.value,
      toType: 'image/jpeg',
      quality: 0.95  // 提高转换质量
    }) as Blob
    
    // 创建转换后的预览URL
    convertedPreview.value = URL.createObjectURL(jpegBlob)
    statusMessage.value = '转换成功！'
    statusType.value = 'success'
  } catch (error) {
    console.error('转换错误:', error)
    statusMessage.value = `转换失败: ${(error as Error).message}`
    statusType.value = 'error'
    ElMessage.error(`转换失败: ${(error as Error).message}`)
  } finally {
    isConverting.value = false
  }
}

// 下载图片
const downloadImage = () => {
  if (!convertedPreview.value) return
  
  const link = document.createElement('a')
  link.href = convertedPreview.value
  link.download = 'converted.jpg'
  link.click()
  
  // 清理临时链接
  setTimeout(() => {
    URL.revokeObjectURL(link.href)
    document.body.removeChild(link)
  }, 100)
}

// 重置转换器
const resetConverter = () => {
  // 清理对象URL
  if (convertedPreview.value) {
    URL.revokeObjectURL(convertedPreview.value)
    convertedPreview.value = null
  }
  if (originalPreview.value) {
    URL.revokeObjectURL(originalPreview.value)
    originalPreview.value = null
  }
  
  heicFile.value = null
  statusMessage.value = ''
}

// 组件卸载时清理
onUnmounted(() => {
  if (convertedPreview.value) {
    URL.revokeObjectURL(convertedPreview.value)
    convertedPreview.value = null
  }
  if (originalPreview.value) {
    URL.revokeObjectURL(originalPreview.value)
    originalPreview.value = null
  }
})
</script>

<style scoped>
.heic-converter {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.converter-card {
  margin-bottom: 20px;
}

.card-header {
  text-align: center;
}

.converter-content {
  padding: 20px 0;
}

.upload-area {
  margin-bottom: 30px;
}

.preview-section {
  margin-top: 30px;
}

.section-title {
  text-align: center;
  margin-bottom: 20px;
}

.preview-container {
  display: flex;
  flex-wrap: wrap;
  gap: 40px;
  justify-content: space-around;
  margin-bottom: 40px;
}

.preview-box {
  flex: 1;
  min-width: 400px;
  background-color: #f5f5f5;
  border-radius: 10px;
  padding: 20px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.preview-title {
  text-align: center;
  margin-bottom: 15px;
  color: #333;
}

.preview-img-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 200px;
}

.preview-img {
  max-width: 100%;
  max-height: 300px;
  object-fit: contain;
}

.no-preview {
  text-align: center;
  color: #999;
  padding: 30px 0;
}

.action-buttons {
  display: flex;
  justify-content: center;
  gap: 20px;
  flex-wrap: wrap;
}

.status-area {
  margin-top: 20px;
}

.info-content ul {
  padding-left: 20px;
  margin: 15px 0;
}

.info-content li {
  margin-bottom: 8px;
}

@media (max-width: 768px) {
  .preview-container {
    flex-direction: column;
  }
  
  .preview-box {
    min-width: 100%;
  }
  
  .action-buttons {
    flex-direction: column;
    align-items: center;
  }
  
  .action-buttons .el-button {
    width: 80%;
    margin-bottom: 10px;
  }
}

@media (min-width: 1200px) {
  .preview-container {
    gap: 50px;
  }
  
  .preview-box {
    min-width: 450px;
  }
  
  .preview-img {
    max-height: 400px;
  }
}
</style>