<template>
  <div class="json-formatter-tool">
    <el-card class="tool-card">
      <template #header>
        <div class="card-header">
          <h2>JSON格式化工具</h2>
          <p>验证并格式化JSON字符串</p>
        </div>
      </template>

      <div class="tool-content">
        <el-row :gutter="20">
          <el-col :span="24">
            <div class="input-section">
              <el-input
                v-model="inputJson"
                type="textarea"
                placeholder="请输入JSON字符串..."
                :rows="10"
                class="json-input"
              />
              <div class="button-group">
                <el-button type="primary" @click="formatJson">格式化JSON</el-button>
                <el-button @click="clearInput">清空</el-button>
              </div>
            </div>
          </el-col>
        </el-row>

        <el-row :gutter="20" v-if="result || error">
          <el-col :span="24">
            <div class="output-section">
              <h3>结果</h3>
              <div v-if="result" class="formatted-json">
                <pre>{{ result }}</pre>
              </div>
              <div v-else-if="error" class="error-message">
                <el-alert
                  title="JSON格式错误"
                  :description="error.message"
                  type="error"
                  show-icon
                />
                <div v-if="error.line" class="error-location">
                  错误位置: 第 {{ error.line }} 行, 第 {{ error.column }} 列
                </div>
              </div>
            </div>
          </el-col>
        </el-row>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { TextUtils } from '../../utils/TextUtils'

const inputJson = ref('')
const result = ref<string | null>(null)
const error = ref<{ message: string; line?: number; column?: number } | null>(null)

const formatJson = () => {
  if (!inputJson.value.trim()) {
    result.value = null
    error.value = null
    return
  }

  try {
    const formatResult = TextUtils.formatJSON(inputJson.value)
    
    if (formatResult.success && formatResult.result) {
      result.value = formatResult.result
      error.value = null
    } else if (formatResult.error) {
      result.value = null
      error.value = formatResult.error
    }
  } catch (err: any) {
    result.value = null
    error.value = {
      message: err.message || '处理过程中发生错误'
    }
  }
}

const clearInput = () => {
  inputJson.value = ''
  result.value = null
  error.value = null
}
</script>

<style scoped>
.json-formatter-tool {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.tool-card {
  margin-bottom: 30px;
}

.card-header {
  text-align: center;
}

.card-header h2 {
  margin-bottom: 10px;
  font-size: 2rem;
}

.card-header p {
  color: #666;
  font-size: 16px;
}

.tool-content {
  padding: 20px 0;
}

.input-section,
.output-section {
  margin-bottom: 30px;
}

.json-input {
  margin-bottom: 20px;
}

.button-group {
  text-align: center;
}

.button-group .el-button {
  margin: 0 10px;
}

.output-section h3 {
  margin-bottom: 15px;
  font-size: 1.3rem;
}

.formatted-json {
  background-color: #f5f5f5;
  border-radius: 4px;
  padding: 15px;
  overflow-x: auto;
}

.formatted-json pre {
  margin: 0;
  font-family: 'Courier New', monospace;
  white-space: pre-wrap;
}

.error-location {
  margin-top: 10px;
  color: #999;
  font-size: 14px;
}
</style>