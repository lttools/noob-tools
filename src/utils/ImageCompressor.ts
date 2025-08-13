/**
 * 图片压缩工具类
 * 可以在不显著损失质量的情况下压缩图片大小
 */
export class ImageCompressor {
  /**
   * 压缩图片
   * @param file 原始图片文件
   * @param options 压缩选项
   * @returns 压缩后的图片Blob
   */
  static async compress(
    file: File,
    options: {
      quality?: number; // 压缩质量 (0-1)
      maxWidth?: number; // 最大宽度
      maxHeight?: number; // 最大高度
      mimeType?: string; // 输出MIME类型
    } = {}
  ): Promise<Blob> {
    const { quality = 0.8, maxWidth = 1920, maxHeight = 1080, mimeType = 'image/jpeg' } = options;
    
    // 将文件转换为canvas
    const canvas = await this.fileToCanvas(file, maxWidth, maxHeight);
    
    // 导出为Blob
    return new Promise((resolve, reject) => {
      canvas.toBlob(
        (blob) => {
          if (blob) {
            resolve(blob);
          } else {
            reject(new Error('Canvas toBlob failed'));
          }
        },
        mimeType,
        quality
      );
    });
  }
  
  /**
   * 将文件转换为canvas并按比例缩放
   * @param file 图片文件
   * @param maxWidth 最大宽度
   * @param maxHeight 最大高度
   * @returns HTMLCanvasElement
   */
  private static async fileToCanvas(
    file: File,
    maxWidth: number,
    maxHeight: number
  ): Promise<HTMLCanvasElement> {
    return new Promise((resolve, reject) => {
      const img = new Image();
      const url = URL.createObjectURL(file);
      
      img.onload = () => {
        URL.revokeObjectURL(url);
        
        // 创建canvas
        const canvas = document.createElement('canvas');
        let { width, height } = img;
        
        // 按比例缩放
        if (width > height) {
          if (width > maxWidth) {
            height = (height * maxWidth) / width;
            width = maxWidth;
          }
        } else {
          if (height > maxHeight) {
            width = (width * maxHeight) / height;
            height = maxHeight;
          }
        }
        
        canvas.width = width;
        canvas.height = height;
        
        const ctx = canvas.getContext('2d');
        if (!ctx) {
          reject(new Error('Could not get canvas context'));
          return;
        }
        
        // 在canvas上绘制图片
        ctx.drawImage(img, 0, 0, width, height);
        resolve(canvas);
      };
      
      img.onerror = () => {
        URL.revokeObjectURL(url);
        reject(new Error('Image loading failed'));
      };
      
      img.src = url;
    });
  }
  
  /**
   * 获取压缩后的文件大小
   * @param blob 图片Blob
   * @returns 格式化的文件大小字符串
   */
  static formatFileSize(blob: Blob | number): string {
    const size = typeof blob === 'number' ? blob : blob.size;
    
    // 确保size是一个有效的数字
    if (isNaN(size) || size < 0) {
      return '0 bytes';
    }
    
    if (size < 1024) {
      return size + ' bytes';
    } else if (size < 1024 * 1024) {
      return (size / 1024).toFixed(2) + ' KB';
    } else {
      return (size / (1024 * 1024)).toFixed(2) + ' MB';
    }
  }
  
  /**
   * 比较原始文件和压缩后文件的大小
   * @param original 原始文件
   * @param compressed 压缩后Blob
   * @returns 包含大小信息和压缩比的对象
   */
  static compareSizes(original: File, compressed: Blob): {
    originalSize: string;
    compressedSize: string;
    ratio: string;
    saved: string;
  } {
    const originalSize = original.size;
    const compressedSize = compressed.size;
    const ratio = ((1 - compressedSize / originalSize) * 100).toFixed(2);
    const saved = Math.abs(originalSize - compressedSize);
    
    return {
      originalSize: this.formatFileSize(original),
      compressedSize: this.formatFileSize(compressed),
      ratio: `${ratio}%`,
      saved: this.formatFileSize(saved)
    };
  }
}