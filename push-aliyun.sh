#!/bin/bash

# 阿里云镜像仓库地址
REGISTRY="registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools"

# 项目名称
PROJECT_NAME="heic-converter"

# 镜像名称
IMAGE_NAME="${PROJECT_NAME}:latest"
ALIYUN_IMAGE_NAME="${REGISTRY}:${PROJECT_NAME}-latest"

# 标记阿里云镜像
echo "正在标记阿里云镜像..."
docker tag ${IMAGE_NAME} ${ALIYUN_IMAGE_NAME}

# 推送到阿里云镜像仓库
echo "正在推送到阿里云镜像仓库..."
docker push ${ALIYUN_IMAGE_NAME}

if [ $? -eq 0 ]; then
    echo "镜像已成功推送到阿里云: ${ALIYUN_IMAGE_NAME}"
else
    echo "推送阿里云镜像失败"
    exit 1
fi