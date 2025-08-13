#!/bin/bash

# 简化版Docker Swarm部署脚本
# 使用专门的docker-compose.swarm.yml文件

set -e  # 遇到错误时退出

# 配置变量
STACK_NAME="heic-converter"

# 显示帮助信息
show_help() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  -u, --update    更新现有服务"
    echo "  -s, --stop      停止服务"
    echo "  -h, --help      显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0        # 部署服务"
    echo "  $0 -u     # 更新现有服务"
    echo "  $0 -s     # 停止服务"
}

# 解析命令行参数
UPDATE_MODE=false
STOP_MODE=false

while [[ $# -gt 0 ]]; do
    case $1 in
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
    docker stack deploy -c docker-compose.swarm.yml $STACK_NAME
    echo "服务已更新"
    exit 0
fi

# 部署服务
echo "正在部署服务 $STACK_NAME..."
docker stack deploy -c docker-compose.swarm.yml $STACK_NAME

echo "服务已部署"
echo "使用 'docker service ls | grep $STACK_NAME' 查看服务状态"