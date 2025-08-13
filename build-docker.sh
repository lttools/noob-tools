#!/bin/bash

# 阿里云镜像仓库地址
REGISTRY="registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools"

# 项目名称
PROJECT_NAME="heic-converter"

# 镜像名称
IMAGE_NAME="${PROJECT_NAME}:latest"
ALIYUN_IMAGE_NAME="${REGISTRY}:${PROJECT_NAME}-latest"

# 添加平台参数，默认为当前平台
PLATFORM=""
if [ "$2" = "arm" ]; then
    PLATFORM="--platform linux/arm64"
elif [ "$2" = "amd" ]; then
    PLATFORM="--platform linux/amd64"
elif [ "$2" = "multi" ]; then
    PLATFORM="--platform linux/amd64,linux/arm64"
fi

# 检查是否提供了参数
if [ "$1" = "dev" ]; then
    echo "正在构建开发环境Docker镜像..."
    docker build $PLATFORM -t ${IMAGE_NAME}-dev -f Dockerfile.dev .
    
    # 检查构建是否成功
    if [ $? -eq 0 ]; then
        echo "Docker开发镜像构建成功: ${IMAGE_NAME}-dev"
        echo "使用以下命令运行开发环境:"
        echo "docker run -d -p 5173:5173 -v $(pwd):/app -v /app/node_modules --name ${PROJECT_NAME}-dev ${IMAGE_NAME}-dev"
    else
        echo "Docker开发镜像构建失败"
        exit 1
    fi
elif [ "$1" = "prod" ] || [ $# -eq 0 ]; then
    echo "正在构建生产环境Docker镜像..."
    docker build $PLATFORM -t ${IMAGE_NAME} .
    
    # 检查构建是否成功
    if [ $? -eq 0 ]; then
        echo "Docker生产镜像构建成功: ${IMAGE_NAME}"
        
        # 标记阿里云镜像
        echo "正在标记阿里云镜像..."
        docker tag ${IMAGE_NAME} ${ALIYUN_IMAGE_NAME}
        
        # 推送到阿里云镜像仓库（需要先docker login registry.cn-shanghai.aliyuncs.com）
        echo "正在推送到阿里云镜像仓库..."
        docker push ${ALIYUN_IMAGE_NAME}
        
        if [ $? -eq 0 ]; then
            echo "镜像已成功推送到阿里云: ${ALIYUN_IMAGE_NAME}"
            
            # 运行容器
            echo "正在启动生产环境容器..."
            docker run -d -p 5173:80 --name ${PROJECT_NAME} ${IMAGE_NAME}
            
            echo "应用已在 http://localhost:5173 上运行"
        else
            echo "推送阿里云镜像失败"
            exit 1
        fi
    else
        echo "Docker生产镜像构建失败"
        exit 1
    fi
elif [ "$1" = "push" ]; then
    # 仅推送现有镜像到阿里云
    echo "正在标记并推送到阿里云镜像仓库..."
    docker tag ${IMAGE_NAME} ${ALIYUN_IMAGE_NAME}
    docker push ${ALIYUN_IMAGE_NAME}
    
    if [ $? -eq 0 ]; then
        echo "镜像已成功推送到阿里云: ${ALIYUN_IMAGE_NAME}"
    else
        echo "推送阿里云镜像失败"
        exit 1
    fi
elif [ "$1" = "build-multi" ]; then
    echo "正在构建多架构Docker镜像..."
    
    # 检查是否安装了buildx
    if ! docker buildx version &> /dev/null; then
        echo "错误: 未安装 docker buildx"
        echo "请先安装 Docker Buildx: https://docs.docker.com/buildx/working-with-buildx/"
        exit 1
    fi
    
    # 创建buildx构建器（如果不存在）
    if ! docker buildx ls | grep -q "mybuilder"; then
        echo "创建buildx构建器..."
        docker buildx create --name mybuilder --use
    fi
    
    # 构建多架构镜像
    echo "构建并推送多架构镜像到阿里云..."
    docker buildx build --platform linux/amd64,linux/arm64 \
        -t ${ALIYUN_IMAGE_NAME} \
        --push .
    
    if [ $? -eq 0 ]; then
        echo "多架构镜像已成功推送到阿里云: ${ALIYUN_IMAGE_NAME}"
    else
        echo "多架构镜像构建失败"
        exit 1
    fi
else
    echo "用法: $0 [dev|prod|push|build-multi] [arm|amd|multi]"
    echo "  dev         - 构建开发环境镜像"
    echo "  prod        - 构建生产环境镜像并推送到阿里云（默认）"
    echo "  push        - 推送现有镜像到阿里云"
    echo "  build-multi - 构建并推送多架构镜像到阿里云"
    echo "  arm         - 构建 ARM64 架构镜像"
    echo "  amd         - 构建 AMD64 架构镜像"
    echo "  multi       - 构建多架构镜像"
    exit 1
fi