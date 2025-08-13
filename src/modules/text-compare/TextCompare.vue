<template>
  <div class="text-compare-tool">
    <el-card class="tool-card">
      <template #header>
        <div class="card-header">
          <h2>文本对比工具</h2>
          <p>对比两段文本的差异</p>
        </div>
      </template>

      <div class="tool-content">
        <el-row :gutter="20">
          <el-col :span="12">
            <div class="input-section">
              <h3>文本1</h3>
              <el-input
                v-model="text1"
                type="textarea"
                placeholder="请输入第一段文本..."
                :rows="10"
                class="text-input"
              />
            </div>
          </el-col>
          <el-col :span="12">
            <div class="input-section">
              <h3>文本2</h3>
              <el-input
                v-model="text2"
                type="textarea"
                placeholder="请输入第二段文本..."
                :rows="10"
                class="text-input"
              />
            </div>
          </el-col>
        </el-row>

        <div class="button-group">
          <el-button type="primary" @click="compareText">对比文本</el-button>
          <el-button @click="clearInput">清空</el-button>
          <el-button @click="swapText">交换文本</el-button>
        </div>

        <el-row :gutter="20" v-if="comparisonResult">
          <el-col :span="24">
            <div class="output-section">
              <h3>对比结果</h3>
              <div class="summary">
                <el-tag type="success">新增行: {{ comparisonResult.summary.added }}</el-tag>
                <el-tag type="danger">删除行: {{ comparisonResult.summary.removed }}</el-tag>
                <el-tag type="warning">修改行: {{ comparisonResult.summary.changed }}</el-tag>
                <el-tag type="info">字符变更: {{ comparisonResult.summary.charChanged }}</el-tag>
                <el-tag :type="comparisonResult.areEqual ? 'success' : 'info'">
                  {{ comparisonResult.areEqual ? '文本相同' : '文本不同' }}
                </el-tag>
              </div>

              <div class="differences-list" v-if="!comparisonResult.areEqual">
                <el-table 
                  :data="comparisonResult.differences" 
                  class="diff-table"
                  max-height="400"
                  :row-class-name="tableRowClassName"
                >
                  <el-table-column prop="line" label="行号" width="80" />
                  <el-table-column prop="type" label="类型" width="100">
                    <template #default="scope">
                      <el-tag :type="getTagType(scope.row.type)">
                        {{ getTypeText(scope.row.type) }}
                      </el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column label="文本1">
                    <template #default="scope">
                      <div class="content-cell">
                        <span 
                          v-for="(char, index) in getHighlightedText(scope.row.content1, scope.row.charDiffs, 1)" 
                          :key="index"
                          :class="char.className"
                        >{{ char.text }}</span>
                      </div>
                    </template>
                  </el-table-column>
                  <el-table-column label="文本2">
                    <template #default="scope">
                      <div class="content-cell">
                        <span 
                          v-for="(char, index) in getHighlightedText(scope.row.content2, scope.row.charDiffs, 2)" 
                          :key="index"
                          :class="char.className"
                        >{{ char.text }}</span>
                      </div>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
              <div v-else class="no-differences">
                <el-alert title="文本完全相同" type="success" show-icon />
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

const text1 = ref('')
const text2 = ref('')
const comparisonResult = ref<ReturnType<typeof TextUtils.compareText> | null>(null)

const compareText = () => {
  comparisonResult.value = TextUtils.compareText(text1.value, text2.value)
}

const clearInput = () => {
  text1.value = ''
  text2.value = ''
  comparisonResult.value = null
}

const swapText = () => {
  const temp = text1.value
  text1.value = text2.value
  text2.value = temp
}

const getTagType = (type: string) => {
  switch (type) {
    case 'added': return 'success'
    case 'removed': return 'danger'
    case 'changed': return 'warning'
    default: return 'info'
  }
}

const getTypeText = (type: string) => {
  switch (type) {
    case 'added': return '新增'
    case 'removed': return '删除'
    case 'changed': return '修改'
    default: return type
  }
}

const tableRowClassName = ({ row }: { row: any }) => {
  switch (row.type) {
    case 'added': return 'added-row'
    case 'removed': return 'removed-row'
    case 'changed': return 'changed-row'
    default: return ''
  }
}

const getHighlightedText = (
  text: string, 
  charDiffs: Array<{ 
    type: 'added' | 'removed' | 'changed';
    pos: number;
    char1: string;
    char2: string;
  }> | undefined,
  textNum: number
) => {
  if (!charDiffs || charDiffs.length === 0) {
    return [{ text, className: '' }]
  }

  const result = []
  let lastPos = 0

  // 按位置排序
  const sortedDiffs = [...charDiffs].sort((a, b) => a.pos - b.pos)

  for (const diff of sortedDiffs) {
    // 添加差异位置前的文本
    if (diff.pos > lastPos) {
      result.push({
        text: text.substring(lastPos, diff.pos),
        className: ''
      })
    }

    // 添加差异字符
    if (textNum === 1) {
      result.push({
        text: diff.char1 || ' ',
        className: diff.type === 'removed' ? 'char-removed' : 
                  diff.type === 'changed' ? 'char-changed' : ''
      })
    } else {
      result.push({
        text: diff.char2 || ' ',
        className: diff.type === 'added' ? 'char-added' : 
                  diff.type === 'changed' ? 'char-changed' : ''
      })
    }

    lastPos = diff.pos + 1
  }

  // 添加最后的文本
  if (lastPos < text.length) {
    result.push({
      text: text.substring(lastPos),
      className: ''
    })
  }

  // 如果没有差异字符，返回整个文本
  if (result.length === 0) {
    result.push({
      text,
      className: ''
    })
  }

  return result
}
</script>

<style scoped>
.text-compare-tool {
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

.input-section {
  margin-bottom: 20px;
}

.input-section h3 {
  margin-bottom: 10px;
  font-size: 1.2rem;
}

.text-input {
  margin-bottom: 10px;
}

.button-group {
  text-align: center;
  margin: 20px 0;
}

.button-group .el-button {
  margin: 0 10px;
}

.output-section h3 {
  margin-bottom: 15px;
  font-size: 1.3rem;
}

.summary {
  margin-bottom: 20px;
  text-align: center;
}

.summary .el-tag {
  margin: 0 5px;
}

.differences-list {
  margin-top: 20px;
}

.diff-table {
  width: 100%;
}

.diff-table :deep(.el-table__cell) {
  vertical-align: top;
}

.content-cell {
  white-space: pre-wrap;
  word-break: break-word;
  font-family: 'Courier New', monospace;
  line-height: 1.5;
}

.no-differences {
  margin-top: 20px;
  text-align: center;
}

.char-added {
  background-color: #f0f9ff;
  color: #409eff;
}

.char-removed {
  background-color: #fef0f0;
  color: #f56c6c;
  text-decoration: line-through;
}

.char-changed {
  background-color: #fdf6ec;
  color: #e6a23c;
}
</style>

<style>
.added-row {
  background-color: #f0f9ff !important;
}

.removed-row {
  background-color: #fef0f0 !important;
}

.changed-row {
  background-color: #fdf6ec !important;
}
</style>