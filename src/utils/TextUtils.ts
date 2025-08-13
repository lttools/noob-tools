/**
 * 文本处理工具类
 * 提供JSON格式化和文本对比功能
 */
export class TextUtils {
  /**
   * 格式化JSON字符串
   * @param jsonString JSON字符串
   * @returns 格式化后的JSON或错误信息
   */
  static formatJSON(jsonString: string): { 
    success: boolean; 
    result?: string; 
    error?: { message: string; line?: number; column?: number } 
  } {
    try {
      // 尝试解析JSON
      const parsed = JSON.parse(jsonString);
      // 格式化为漂亮的JSON
      const formatted = JSON.stringify(parsed, null, 2);
      return { success: true, result: formatted };
    } catch (error: any) {
      // 解析失败，返回错误信息
      if (error instanceof SyntaxError) {
        // 提取错误位置信息
        const match = error.message.match(/position (\d+)$/);
        if (match) {
          const position = parseInt(match[1]);
          const lines = jsonString.substring(0, position).split('\n');
          const line = lines.length;
          const column = lines[lines.length - 1].length + 1;
          
          return {
            success: false,
            error: {
              message: error.message,
              line,
              column
            }
          };
        }
      }
      
      return {
        success: false,
        error: {
          message: error.message || '未知错误'
        }
      };
    }
  }

  /**
   * 对比两段文本的差异
   * @param text1 文本1
   * @param text2 文本2
   * @returns 包含差异信息的对象
   */
  static compareText(
    text1: string,
    text2: string
  ): {
    areEqual: boolean;
    differences: Array<{ 
      type: 'added' | 'removed' | 'changed';
      line: number;
      content1: string;
      content2: string;
      charDiffs?: Array<{ 
        type: 'added' | 'removed' | 'changed';
        pos: number;
        char1: string;
        char2: string;
      }>;
    }>;
    summary: {
      added: number;
      removed: number;
      changed: number;
      charChanged: number;
    }
  } {
    // 按行分割文本
    const lines1 = text1.split('\n');
    const lines2 = text2.split('\n');
    
    // 简单的行对比算法
    const differences: Array<{
      type: 'added' | 'removed' | 'changed';
      line: number;
      content1: string;
      content2: string;
      charDiffs?: Array<{ 
        type: 'added' | 'removed' | 'changed';
        pos: number;
        char1: string;
        char2: string;
      }>;
    }> = [];
    
    const maxLines = Math.max(lines1.length, lines2.length);
    
    // 用于统计字符级别的变更
    let charChangedCount = 0;
    
    for (let i = 0; i < maxLines; i++) {
      const line1 = lines1[i] || '';
      const line2 = lines2[i] || '';
      
      if (line1 !== line2) {
        if (i >= lines1.length) {
          differences.push({
            type: 'added',
            line: i + 1,
            content1: '',
            content2: line2
          });
        } else if (i >= lines2.length) {
          differences.push({
            type: 'removed',
            line: i + 1,
            content1: line1,
            content2: ''
          });
        } else {
          // 行内容不同，进行字符级别对比
          const charDiffs = this.compareChars(line1, line2);
          charChangedCount += charDiffs.length;
          
          differences.push({
            type: 'changed',
            line: i + 1,
            content1: line1,
            content2: line2,
            charDiffs
          });
        }
      }
    }
    
    // 统计差异类型
    const summary = {
      added: differences.filter(d => d.type === 'added').length,
      removed: differences.filter(d => d.type === 'removed').length,
      changed: differences.filter(d => d.type === 'changed').length,
      charChanged: charChangedCount
    };
    
    return {
      areEqual: differences.length === 0,
      differences,
      summary
    };
  }

  /**
   * 对比两行文本的字符差异
   * @param line1 行1
   * @param line2 行2
   * @returns 字符差异数组
   */
  private static compareChars(
    line1: string,
    line2: string
  ): Array<{ 
    type: 'added' | 'removed' | 'changed';
    pos: number;
    char1: string;
    char2: string;
  }> {
    const charDiffs: Array<{ 
      type: 'added' | 'removed' | 'changed';
      pos: number;
      char1: string;
      char2: string;
    }> = [];
    
    // 获取两个字符串的最大长度
    const maxLen = Math.max(line1.length, line2.length);
    
    // 逐字符对比
    for (let i = 0; i < maxLen; i++) {
      const char1 = i < line1.length ? line1[i] : '';
      const char2 = i < line2.length ? line2[i] : '';
      
      if (char1 !== char2) {
        if (char1 === '') {
          charDiffs.push({
            type: 'added',
            pos: i,
            char1,
            char2
          });
        } else if (char2 === '') {
          charDiffs.push({
            type: 'removed',
            pos: i,
            char1,
            char2
          });
        } else {
          charDiffs.push({
            type: 'changed',
            pos: i,
            char1,
            char2
          });
        }
      }
    }
    
    return charDiffs;
  }
}