<template>
  <div class="image-compressor">
    <el-card class="compressor-card">
      <template #header>
        <div class="card-header">
          <h2>图片压缩工具</h2>
        </div>
      </template>
      
      <div class="compressor-content">
        <!-- 上传区域 -->
        <el-upload
          class="upload-area"
          drag
          :auto-upload="false"
          :show-file-list="false"
          :on-change="handleFileChange"
          accept="image/*"
        >
          <el-icon class="el-icon--upload">
            <upload-filled />
          </el-icon>
          <div class="el-upload__text">
            将图片文件拖到此处，或 <em>点击上传</em>
          </div>
          <template #tip>
            <div class="el-upload__tip">
              支持格式: JPG, PNG, GIF, WEBP, SVG等常见图片格式
            </div>
          </template>
        </el-upload>
        
        <!-- 压缩设置 -->
        <div v-if="imageFile" class="compression-settings">
          <h3 class="section-title">压缩设置</h3>
          <div class="settings-content">
            <el-form :model="compressionOptions" label-position="top">
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="压缩质量">
                    <el-slider
                      v-model="compressionOptions.quality"
                      :min="0.1"
                      :max="1"
                      :step="0.05"
                    />
                    <div class="quality-label">
                      {{ Math.round(compressionOptions.quality * 100) }}%
                    </div>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="输出格式">
                    <el-select v-model="compressionOptions.mimeType" placeholder="选择格式">
                      <el-option label="JPEG" value="image/jpeg" />
                      <el-option label="PNG" value="image/png" />
                      <el-option label="WEBP" value="image/webp" />
                    </el-select>
                  </el-form-item>
                </el-col>
              </el-row>
              
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="最大宽度 (px)">
                    <el-input-number
                      v-model="compressionOptions.maxWidth"
                      :min="100"
                      :max="5000"
                      controls-position="right"
                    />
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="最大高度 (px)">
                    <el-input-number
                      v-model="compressionOptions.maxHeight"
                      :min="100"
                      :max="5000"
                      controls-position="right"
                    />
                  </el-form-item>
                </el-col>
              </el-row>
            </el-form>
          </div>
        </div>
        
        <!-- 预览和结果区域 -->
        <div v-if="originalPreview || compressedPreview" class="result-section">
          <h3 class="section-title">压缩结果</h3>
          <div class="result-container">
            <div class="preview-box">
              <h4 class="preview-title">原始图片</h4>
              <div v-if="originalPreview" class="preview-img-container">
                <img :src="originalPreview" alt="原始图片预览" class="preview-img" />
              </div>
              <div v-else class="no-preview">未选择图片</div>
              <div v-if="imageFile" class="file-info">
                <p>文件名: {{ imageFile.name }}</p>
                <p>文件大小: {{ formatFileSize(imageFile.size) }}</p>
                <p>图片尺寸: {{ originalDimensions.width }} × {{ originalDimensions.height }}</p>
              </div>
            </div>
            
            <div class="preview-box">
              <h4 class="preview-title">压缩后图片</h4>
              <div v-if="compressedPreview" class="preview-img-container">
                <img :src="compressedPreview" alt="压缩后图片预览" class="preview-img" />
              </div>
              <div v-else class="no-preview">等待压缩</div>
              <div v-if="compressedFile" class="file-info">
                <p>文件名: {{ compressedFile.name }}</p>
                <p>文件大小: {{ formatFileSize(compressedFile.size) }}</p>
                <p>图片尺寸: {{ compressedDimensions.width }} × {{ compressedDimensions.height }}</p>
              </div>
            </div>
          </div>
          
          <!-- 压缩信息 -->
          <div v-if="compressionInfo" class="compression-info">
            <el-alert
              type="success"
              :closable="false"
              :title="`压缩完成！文件大小减小了 ${compressionInfo.ratio} (${compressionInfo.saved})`"
            />
          </div>
          
          <!-- 操作按钮 -->
          <div class="action-buttons">
            <el-button 
              type="primary" 
              :loading="isCompressing" 
              @click="compressImage"
              :disabled="!imageFile || isCompressing"
            >
              {{ isCompressing ? '压缩中...' : '压缩图片' }}
            </el-button>
            
            <el-button 
              type="success" 
              @click="downloadImage"
              :disabled="!compressedPreview"
            >
              下载压缩图片
            </el-button>
            
            <el-button @click="resetCompressor">重新开始</el-button>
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
          <h3>关于图片压缩</h3>
        </div>
      </template>
      <div class="info-content">
        <p>图片压缩是一种在保持视觉质量的同时减小图片文件大小的技术，常用于：</p>
        <ul>
          <li>优化网页加载速度</li>
          <li>节省存储空间</li>
          <li>减少网络传输带宽</li>
          <li>提高用户体验</li>
        </ul>
        <p><strong>压缩参数说明：</strong></p>
        <ul>
          <li><strong>压缩质量：</strong>值越高，图片质量越好，文件也越大（建议值：0.7-0.9）</li>
          <li><strong>最大宽度/高度：</strong>图片将按比例缩放到指定尺寸以内</li>
          <li><strong>输出格式：</strong>不同格式有不同的压缩效果和兼容性</li>
        </ul>
        <p><strong>注意：</strong> 所有压缩操作在您的浏览器中完成，图片不会上传到任何服务器，充分保护您的隐私。</p>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onUnmounted } from 'vue'
import { UploadFilled } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { ImageCompressor } from '@/utils/ImageCompressor'
import heic2any from 'heic2any'

// 定义响应式数据
const imageFile = ref<File | null>(null)
const originalPreview = ref<string | null>(null)
const compressedPreview = ref<string | null>(null)
const compressedFile = ref<File | null>(null)
const isCompressing = ref(false)
const statusMessage = ref('')
const statusType = ref<'info' | 'success' | 'warning' | 'error'>('info')
const originalDimensions = ref({ width: 0, height: 0 })
const compressedDimensions = ref({ width: 0, height: 0 })
const compressionInfo = ref<{ ratio: string; saved: string } | null>(null)

// 压缩选项
const compressionOptions = ref({
  quality: 0.8,
  maxWidth: 1920,
  maxHeight: 1080,
  mimeType: 'image/jpeg'
})

// 处理文件选择
const handleFileChange = async (file: any) => {
  const rawFile = file.raw
  
  // 检查是否为图片文件
  if (!rawFile.type.startsWith('image/')) {
    ElMessage.error('请选择图片文件！')
    return
  }
  
  imageFile.value = rawFile
  
  // 清理之前的预览URL
  if (originalPreview.value) {
    URL.revokeObjectURL(originalPreview.value)
    originalPreview.value = null
  }
  
  // 创建图片预览
  try {
    // 对于HEIC文件，需要先转换为JPEG才能预览
    if (rawFile.name.toLowerCase().endsWith('.heic')) {
      try {
        statusMessage.value = '正在处理HEIC图片...'
        statusType.value = 'info'
        
        // 使用heic2any进行转换以创建预览
        const jpegBlob = await heic2any({
          blob: rawFile,
          toType: 'image/jpeg',
          quality: 0.9
        }) as Blob
        
        // 创建转换后的预览URL
        originalPreview.value = URL.createObjectURL(jpegBlob)
        statusMessage.value = ''
      } catch (error) {
        console.error('HEIC预览转换错误:', error)
        statusMessage.value = `HEIC预览加载失败: ${(error as Error).message}`
        statusType.value = 'error'
        ElMessage.error(`HEIC预览加载失败: ${(error as Error).message}`)
        return
      }
    } else {
      originalPreview.value = URL.createObjectURL(rawFile)
    }
    
    // 获取原始图片尺寸
    await getImageDimensions(originalPreview.value).then(dimensions => {
      originalDimensions.value = dimensions
    })
  } catch (error) {
    console.error('创建预览URL失败:', error)
    ElMessage.error('图片预览创建失败')
    return
  }
  
  // 重置压缩结果
  if (compressedPreview.value) {
    URL.revokeObjectURL(compressedPreview.value)
    compressedPreview.value = null
  }
  compressedFile.value = null
  compressionInfo.value = null
  statusMessage.value = ''
}

// 获取图片尺寸
const getImageDimensions = (src: string): Promise<{ width: number; height: number }> => {
  return new Promise((resolve, reject) => {
    const img = new Image()
    img.onload = () => {
      resolve({ width: img.naturalWidth, height: img.naturalHeight })
    }
    img.onerror = reject
    img.src = src
  })
}

// 格式化文件大小
const formatFileSize = (size: number): string => {
  if (size < 1024) {
    return size + ' bytes'
  } else if (size < 1024 * 1024) {
    return (size / 1024).toFixed(2) + ' KB'
  } else {
    return (size / (1024 * 1024)).toFixed(2) + ' MB'
  }
}

// 压缩图片
const compressImage = async () => {
  if (!imageFile.value) {
    ElMessage.warning('请先选择图片文件！')
    return
  }
  
  try {
    isCompressing.value = true
    statusMessage.value = '正在压缩图片...'
    statusType.value = 'info'
    
    // 使用ImageCompressor进行压缩
    const compressedBlob = await ImageCompressor.compress(imageFile.value, {
      quality: compressionOptions.value.quality,
      maxWidth: compressionOptions.value.maxWidth,
      maxHeight: compressionOptions.value.maxHeight,
      mimeType: compressionOptions.value.mimeType
    })
    
    // 创建压缩后的预览URL
    compressedPreview.value = URL.createObjectURL(compressedBlob)
    
    // 获取压缩后图片尺寸
    await getImageDimensions(compressedPreview.value).then(dimensions => {
      compressedDimensions.value = dimensions
    })
    
    // 创建压缩后的文件对象
    compressedFile.value = new File([compressedBlob], 
      `compressed_${imageFile.value.name.replace(/\.[^/.]+$/, '')}.${getExtensionFromMime(compressionOptions.value.mimeType)}`, 
      {
        type: compressedBlob.type,
        lastModified: Date.now()
      }
    )
    
    // 计算压缩信息
    compressionInfo.value = ImageCompressor.compareSizes(imageFile.value, compressedBlob)
    
    statusMessage.value = '压缩成功！'
    statusType.value = 'success'
  } catch (error) {
    console.error('压缩错误:', error)
    statusMessage.value = `压缩失败: ${(error as Error).message}`
    statusType.value = 'error'
    ElMessage.error(`压缩失败: ${(error as Error).message}`)
  } finally {
    isCompressing.value = false
  }
}

// 根据MIME类型获取文件扩展名
const getExtensionFromMime = (mimeType: string): string => {
  switch (mimeType) {
    case 'image/jpeg': return 'jpg'
    case 'image/png': return 'png'
    case 'image/webp': return 'webp'
    default: return 'jpg'
  }
}

// 下载图片
const downloadImage = () => {
  if (!compressedPreview.value || !compressedFile.value) return
  
  const link = document.createElement('a')
  link.href = compressedPreview.value
  link.download = compressedFile.value.name
  link.click()
  
  // 清理临时链接
  setTimeout(() => {
    document.body.removeChild(link)
  }, 100)
}

// 重置压缩器
const resetCompressor = () => {
  // 清理对象URL
  if (originalPreview.value) {
    URL.revokeObjectURL(originalPreview.value)
    originalPreview.value = null
  }
  if (compressedPreview.value) {
    URL.revokeObjectURL(compressedPreview.value)
    compressedPreview.value = null
  }
  
  imageFile.value = null
  compressedFile.value = null
  compressionInfo.value = null
  statusMessage.value = ''
  originalDimensions.value = { width: 0, height: 0 }
  compressedDimensions.value = { width: 0, height: 0 }
}

// 组件卸载时清理
onUnmounted(() => {
  if (originalPreview.value) {
    URL.revokeObjectURL(originalPreview.value)
  }
  if (compressedPreview.value) {
    URL.revokeObjectURL(compressedPreview.value)
  }
})
</script>

<style scoped>
.image-compressor {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.compressor-card {
  margin-bottom: 20px;
}

.card-header {
  text-align: center;
}

.compressor-content {
  padding: 20px 0;
}

.upload-area {
  margin-bottom: 30px;
}

.section-title {
  text-align: center;
  margin-bottom: 20px;
}

.settings-content {
  background-color: #f5f7fa;
  padding: 20px;
  border-radius: 8px;
  margin-bottom: 30px;
}

.result-section {
  margin-top: 30px;
}

.result-container {
  display: flex;
  flex-wrap: wrap;
  gap: 40px;
  justify-content: space-around;
  margin-bottom: 40px;
}

.preview-box {
  flex: 1;
  min-width: 400px;
  background-color: #f5f7fa;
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
  border: 1px dashed #ccc;
  border-radius: 4px;
  margin-bottom: 15px;
}

.preview-img {
  max-width: 100%;
  max-height: 300px;
  object-fit: contain;
}

.file-info {
  font-size: 14px;
  color: #666;
}

.file-info p {
  margin: 5px 0;
}

.no-preview {
  text-align: center;
  color: #999;
  padding: 30px 0;
}

.compression-info {
  margin: 20px 0;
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

.info-card {
  margin-top: 20px;
}

.info-content ul {
  padding-left: 20px;
  margin: 15px 0;
}

.info-content li {
  margin-bottom: 8px;
}

.quality-label {
  text-align: center;
  margin-top: 10px;
  font-size: 14px;
  color: #606266;
}

@media (max-width: 768px) {
  .result-container {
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
  
  .settings-content {
    padding: 15px;
  }
}

@media (min-width: 1200px) {
  .result-container {
    gap: 50px;
  }
  
  .preview-box {
    min-width: 450px;
  }
  
  .preview-img {
    max-height: 400px;
  }
  
  .tools-grid {
    grid-template-columns: repeat(3, 1fr);
  }
}
</style>