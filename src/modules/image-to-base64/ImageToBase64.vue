<template>
  <div class="image-to-base64">
    <el-card class="converter-card">
      <template #header>
        <div class="card-header">
          <h2>图片转Base64编码工具</h2>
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
        
        <!-- 预览和结果区域 -->
        <div class="result-section">
          <h3 class="section-title">转换结果</h3>
          <div class="result-container">
            <div class="preview-box">
              <h4 class="preview-title">原始图片</h4>
              <div v-if="imagePreview" class="preview-img-container">
                <img :src="imagePreview" alt="原始图片预览" class="preview-img" />
              </div>
              <div v-else-if="imageFile" class="preview-loading">
                图片加载中...
              </div>
              <div v-else class="no-preview">未选择图片</div>
            </div>
            
            <div class="result-box">
              <h4 class="result-title">Base64编码</h4>
              <div class="result-content">
                <!-- 压缩选项 -->
                <div class="compression-options">
                  <el-checkbox v-model="compressionOptions.enabled" label="启用图片压缩" />
                  <div v-if="compressionOptions.enabled" class="compression-settings">
                    <el-slider
                      v-model="compressionOptions.quality"
                      :min="0.1"
                      :max="1"
                      :step="0.05"
                      label="压缩质量"
                    />
                    <div class="slider-label">
                      压缩质量: {{ Math.round(compressionOptions.quality * 100) }}%
                    </div>
                    
                    <el-input
                      v-model.number="compressionOptions.maxWidth"
                      type="number"
                      label="最大宽度"
                      placeholder="最大宽度"
                    >
                      <template #append>px</template>
                    </el-input>
                    
                    <el-input
                      v-model.number="compressionOptions.maxHeight"
                      type="number"
                      label="最大高度"
                      placeholder="最大高度"
                    >
                      <template #append>px</template>
                    </el-input>
                  </div>
                </div>
                
                <el-input
                  type="textarea"
                  :rows="6"
                  v-model="base64Result"
                  readonly
                  placeholder="转换后的Base64编码将显示在这里"
                ></el-input>
                <div class="result-actions">
                  <el-button 
                    type="primary" 
                    @click="copyToClipboard"
                    :disabled="!base64Result"
                  >
                    复制到剪贴板
                  </el-button>
                  <el-button @click="resetConverter">重新开始</el-button>
                </div>
              </div>
            </div>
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
          <h3>关于Base64编码</h3>
        </div>
      </template>
      <div class="info-content">
        <p>Base64是一种基于64个可打印字符来表示二进制数据的编码方式，常用于：</p>
        <ul>
          <li>在网页中直接嵌入图片数据（减少HTTP请求）</li>
          <li>在CSS中使用内联图片</li>
          <li>在JSON数据中传输小图片</li>
          <li>在邮件中嵌入图片附件</li>
        </ul>
        <p><strong>注意：</strong> Base64编码会使数据大小增加约33%，仅适合小图片。大图片建议使用传统的URL引用方式。</p>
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
const imageFile = ref<File | null>(null)
const imagePreview = ref<string | null>(null)
const base64Result = ref<string>('')
const statusMessage = ref('')
const statusType = ref<'info' | 'success' | 'warning' | 'error'>('info')

// 处理文件选择
const handleFileChange = async (file: any) => {
  console.log('File selected:', file)
  const rawFile = file.raw
  console.log('Raw file:', rawFile)
  
  // 检查是否为图片文件
  if (!rawFile.type.startsWith('image/')) {
    ElMessage.error('请选择图片文件！')
    return
  }
  
  imageFile.value = rawFile
  console.log('Image file set:', rawFile)
  
  // 清理之前的预览URL
  if (imagePreview.value) {
    URL.revokeObjectURL(imagePreview.value)
    imagePreview.value = null
  }
  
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
      const previewUrl = URL.createObjectURL(jpegBlob)
      imagePreview.value = previewUrl
      console.log('HEIC preview URL created:', previewUrl)
      statusMessage.value = ''
    } catch (error) {
      console.error('HEIC预览转换错误:', error)
      statusMessage.value = `HEIC预览加载失败: ${(error as Error).message}`
      statusType.value = 'error'
      ElMessage.error(`HEIC预览加载失败: ${(error as Error).message}`)
      
      // 回退到原始方法
      try {
        const previewUrl = URL.createObjectURL(rawFile)
        imagePreview.value = previewUrl
        console.log('Fallback preview URL created:', previewUrl)
      } catch (fallbackError) {
        console.error('Fallback创建预览URL失败:', fallbackError)
        ElMessage.warning('图片预览创建失败，但仍然可以进行Base64转换')
      }
    }
  } else {
    // 对于非HEIC文件，直接创建预览URL
    try {
      const previewUrl = URL.createObjectURL(rawFile)
      imagePreview.value = previewUrl
      console.log('Preview URL created:', previewUrl)
    } catch (error) {
      console.error('创建预览URL失败:', error)
      ElMessage.warning('图片预览创建失败，但仍然可以进行Base64转换')
    }
  }
  
  // 重置转换结果
  base64Result.value = ''
  statusMessage.value = ''
  
  // 自动开始转换
  setTimeout(() => {
    convertToBase64(rawFile)
  }, 100)
}

// 添加压缩选项的状态
const compressionOptions = ref({
  quality: 0.8,
  maxWidth: 1920,
  maxHeight: 1080,
  enabled: false
})

// 转换为Base64
const convertToBase64 = async (file: File) => {
  try {
    statusMessage.value = '正在转换...'
    statusType.value = 'info'
    
    let processedFile = file
    
    // 如果启用了压缩，则先压缩图片
    if (compressionOptions.value.enabled) {
      try {
        statusMessage.value = '正在压缩图片...'
        const compressedBlob = await ImageCompressor.compress(file, {
          quality: compressionOptions.value.quality,
          maxWidth: compressionOptions.value.maxWidth,
          maxHeight: compressionOptions.value.maxHeight
        })
        
        // 创建新的File对象
        processedFile = new File([compressedBlob], file.name, {
          type: compressedBlob.type,
          lastModified: Date.now()
        })
        
        // 显示压缩信息
        const sizeInfo = ImageCompressor.compareSizes(file, compressedBlob)
        console.log('压缩信息:', sizeInfo)
        ElMessage.success(`图片压缩完成，减小了${sizeInfo.ratio} (${sizeInfo.saved})`)
      } catch (compressError) {
        console.error('图片压缩失败:', compressError)
        ElMessage.warning('图片压缩失败，将使用原始图片')
      }
    }
    
    // 转换为Base64
    const reader = new FileReader()
    reader.onload = (e) => {
      base64Result.value = e.target?.result as string
      statusMessage.value = '转换成功！'
      statusType.value = 'success'
    }
    reader.onerror = () => {
      statusMessage.value = '转换失败，请重试'
      statusType.value = 'error'
      ElMessage.error('转换失败，请重试')
    }
    reader.readAsDataURL(processedFile)
  } catch (error) {
    console.error('转换错误:', error)
    statusMessage.value = `转换失败: ${(error as Error).message}`
    statusType.value = 'error'
    ElMessage.error(`转换失败: ${(error as Error).message}`)
  }
}

// 复制到剪贴板
const copyToClipboard = async () => {
  if (!base64Result.value) return
  
  try {
    await navigator.clipboard.writeText(base64Result.value)
    ElMessage.success('已复制到剪贴板！')
  } catch (err) {
    // 降级方案：选择文本
    const textArea = document.createElement('textarea')
    textArea.value = base64Result.value
    document.body.appendChild(textArea)
    textArea.select()
    try {
      document.execCommand('copy')
      ElMessage.success('已复制到剪贴板！')
    } catch (err) {
      ElMessage.error('复制失败，请手动复制')
    }
    document.body.removeChild(textArea)
  }
}

// 重置转换器
const resetConverter = () => {
  // 清理对象URL
  if (imagePreview.value) {
    URL.revokeObjectURL(imagePreview.value)
    imagePreview.value = null
  }
  
  imageFile.value = null
  base64Result.value = ''
  statusMessage.value = ''
}

// 组件卸载时清理
onUnmounted(() => {
  if (imagePreview.value) {
    URL.revokeObjectURL(imagePreview.value)
    imagePreview.value = null
  }
})
</script>

<style scoped>
.image-to-base64 {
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

.result-section {
  margin-top: 30px;
}

.section-title {
  text-align: center;
  margin-bottom: 20px;
}

.result-container {
  display: flex;
  flex-wrap: wrap;
  gap: 40px;
  justify-content: space-around;
  margin-bottom: 40px;
}

.preview-box, .result-box {
  flex: 1;
  min-width: 400px;
  background-color: #f5f7fa;
  border-radius: 10px;
  padding: 20px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.preview-title, .result-title {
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
}

.preview-img {
  max-width: 100%;
  max-height: 300px;
  object-fit: contain;
}

.no-preview, .preview-loading {
  text-align: center;
  color: #999;
  padding: 30px 0;
}

.compression-options {
  margin-bottom: 15px;
  padding: 10px;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  background-color: #f5f7fa;
}

.compression-settings {
  margin-top: 10px;
  padding: 10px;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  background-color: #fff;
}

.slider-label {
  margin: 10px 0;
  font-size: 14px;
  color: #606266;
}

.compression-settings .el-input {
  margin-bottom: 10px;
}

.result-content {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.result-actions {
  display: flex;
  justify-content: center;
  gap: 15px;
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
  .result-container {
    flex-direction: column;
  }
  
  .preview-box, .result-box {
    min-width: 100%;
  }
  
  .result-actions {
    flex-direction: column;
    align-items: center;
  }
  
  .result-actions .el-button {
    width: 80%;
    margin-bottom: 10px;
  }
}

@media (min-width: 1200px) {
  .result-container {
    gap: 50px;
  }
  
  .preview-box, .result-box {
    min-width: 450px;
  }
  
  .preview-img {
    max-height: 400px;
  }
}
</style>