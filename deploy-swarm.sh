#!/bin/bash

# Docker Swarm部署脚本
# 用于部署heic-converter应用到指定节点

set -e  # 遇到错误时退出

# 配置变量
STACK_NAME="heic-converter"
SERVICE_NAME="heic-converter"
IMAGE_NAME="registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools:heic-converter-latest"
REPLICAS=1

# 节点约束（可选）
NODE_CONSTRAINT=""

# 显示帮助信息
show_help() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  -n, --node <node-name>     部署到指定节点"
    echo "  -r, --replicas <number>    设置副本数量（默认: 1）"
    echo "  -u, --update               更新现有服务"
    echo "  -s, --stop                 停止服务"
    echo "  -h, --help                 显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0                           # 部署服务"
    echo "  $0 -n worker01              # 部署到worker01节点"
    echo "  $0 -n worker01 -r 3         # 部署到worker01节点，3个副本"
    echo "  $0 -u                        # 更新现有服务"
    echo "  $0 -s                        # 停止服务"
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--node)
            NODE_CONSTRAINT="--constraint node.hostname==$2"
            shift 2
            ;;
        -r|--replicas)
            REPLICAS="$2"
            shift 2
            ;;
        -u|--update)
            UPDATE_MODE=true
            shift
            ;;
        -s|--stop)
            STOP_MODE=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "未知选项: $1"
            show_help
            exit 1
            ;;
    esac
done

# 检查是否为Swarm模式
if ! docker info | grep -q "Swarm: active"; then
    echo "错误: Docker未运行在Swarm模式"
    exit 1
fi

# 停止服务模式
if [ "$STOP_MODE" = true ]; then
    echo "正在停止服务 $STACK_NAME..."
    docker stack rm $STACK_NAME
    echo "服务已停止"
    exit 0
fi

# 更新模式
if [ "$UPDATE_MODE" = true ]; then
    echo "正在更新服务 $STACK_NAME..."
    # 拉取最新镜像
    docker pull $IMAGE_NAME
    
    # 更新服务
    docker service update \
        --image $IMAGE_NAME \
        $STACK_NAME\_$SERVICE_NAME
    
    echo "服务已更新"
    exit 0
fi

# 创建docker-compose.yml文件用于Swarm部署
cat > docker-compose.swarm.yml << EOF
version: '3.8'

services:
  $SERVICE_NAME:
    image: $IMAGE_NAME
    ports:
      - "5173:80"
    deploy:
      replicas: $REPLICAS
      restart_policy:
        condition: on-failure
      $([ -n "$NODE_CONSTRAINT" ] && echo "placement:" && echo "        constraints:" && echo "          - \"$NODE_CONSTRAINT\"")
    environment:
      - NODE_ENV=production
EOF

# 部署服务
echo "正在部署服务 $STACK_NAME..."
docker stack deploy -c docker-compose.swarm.yml $STACK_NAME

# 清理临时文件
rm -f docker-compose.swarm.yml

echo "服务已部署"
echo "服务名称: $STACK_NAME\_$SERVICE_NAME"
echo "镜像: $IMAGE_NAME"
echo "副本数: $REPLICAS"
[ -n "$NODE_CONSTRAINT" ] && echo "节点约束: $NODE_CONSTRAINT"

# 显示服务状态
echo ""
echo "服务状态:"
docker service ls | grep $STACK_NAME