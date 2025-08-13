#!/bin/bash

# Traefik + HEIC Converter 单机部署脚本
# 用于在单机模式下部署和管理基于Traefik的HEIC Converter应用

set -e  # 遇到错误时退出

# 配置变量
COMPOSE_FILE="docker-compose.traefik.yml"
PROJECT_NAME="heic-converter-traefik"
SERVICE_NAME="heic-converter"
TRAEFIK_SERVICE_NAME="traefik"
IMAGE_NAME="registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools:heic-converter-latest"

# 检查docker compose命令是否存在
check_docker_compose() {
    if command -v docker &> /dev/null && docker compose version &> /dev/null; then
        DOCKER_COMPOSE_CMD="docker compose"
    elif command -v docker-compose &> /dev/null; then
        DOCKER_COMPOSE_CMD="docker-compose"
    else
        echo "错误: 未找到 docker compose 或 docker-compose 命令"
        echo "请确保已安装 Docker Desktop 或 Docker Engine with Docker Compose"
        exit 1
    fi
}

# 显示帮助信息
show_help() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  up             启动服务"
    echo "  down           停止并删除服务"
    echo "  restart        重启服务并更新镜像"
    echo "  update         更新服务（仅更新镜像）"
    echo "  status         查看服务状态"
    echo "  logs           查看服务日志"
    echo "  logs-traefik   查看Traefik日志"
    echo "  ps             查看运行中的容器"
    echo "  help           显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 up          # 启动服务"
    echo "  $0 restart     # 重启服务并更新镜像"
    echo "  $0 update      # 更新服务镜像"
}

# 启动服务
start_services() {
    echo "正在启动服务..."
    
    # 检查网络是否存在，如果不存在则创建
    if ! docker network ls | grep -q "traefik-net"; then
        echo "创建traefik-net网络..."
        docker network create traefik-net
    fi
    
    # 启动服务
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME up -d
    
    echo "服务已启动"
    echo "Traefik管理面板: http://localhost:8080"
    echo "应用访问地址: http://tools.noobdriver.com"
    echo "注意: 请确保将 tools.noobdriver.com 指向 127.0.0.1 (在 /etc/hosts 中添加 '127.0.0.1 tools.noobdriver.com')"
}

# 停止并删除服务
stop_services() {
    echo "正在停止服务..."
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME down
    
    echo "服务已停止并删除"
}

# 重启服务并更新镜像
restart_services() {
    echo "正在重启服务并更新镜像..."
    
    # 停止现有服务
    stop_services
    
    # 拉取最新镜像
    echo "正在拉取最新镜像..."
    docker pull $IMAGE_NAME
    docker pull traefik:v2.10
    
    # 启动服务
    start_services
    
    echo "服务已重启并更新镜像"
}

# 更新服务镜像
update_services() {
    echo "正在更新服务镜像..."
    
    # 拉取最新镜像
    echo "正在拉取最新镜像..."
    docker pull $IMAGE_NAME
    
    # 重新创建容器以使用新镜像
    echo "正在更新服务..."
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME up -d --force-recreate $SERVICE_NAME
    
    echo "服务镜像已更新"
}

# 查看服务状态
status_services() {
    echo "服务状态:"
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME ps
}

# 查看服务日志
logs_services() {
    echo "HEIC Converter服务日志:"
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME logs $SERVICE_NAME
}

# 查看Traefik日志
logs_traefik() {
    echo "Traefik服务日志:"
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME logs $TRAEFIK_SERVICE_NAME
}

# 查看运行中的容器
ps_services() {
    echo "运行中的容器:"
    $DOCKER_COMPOSE_CMD -f $COMPOSE_FILE -p $PROJECT_NAME ps
}

# 主程序
main() {
    # 检查docker compose命令
    check_docker_compose
    
    # 检查docker-compose.traefik.yml文件是否存在
    if [ ! -f "$COMPOSE_FILE" ]; then
        echo "错误: $COMPOSE_FILE 文件不存在"
        exit 1
    fi
    
    # 解析命令行参数
    case "$1" in
        up)
            start_services
            ;;
        down)
            stop_services
            ;;
        restart)
            restart_services
            ;;
        update)
            update_services
            ;;
        status)
            status_services
            ;;
        logs)
            logs_services
            ;;
        logs-traefik)
            logs_traefik
            ;;
        ps)
            ps_services
            ;;
        help|"")
            show_help
            ;;
        *)
            echo "未知选项: $1"
            show_help
            exit 1
            ;;
    esac
}

# 执行主程序
main "$@"