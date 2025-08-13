#!/bin/bash

# Traefik + HEIC Converter 部署脚本
# 用于部署和管理基于Traefik的HEIC Converter应用

set -e  # 遇到错误时退出

# 配置变量
COMPOSE_FILE="docker-compose.traefik.yml"
STACK_NAME="heic-converter-traefik"
SERVICE_NAME="heic-converter"
TRAEFIK_SERVICE_NAME="traefik"
IMAGE_NAME="registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools:heic-converter-latest"

# 显示帮助信息
show_help() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  start          启动服务"
    echo "  stop           停止服务"
    echo "  restart        重启服务并更新镜像"
    echo "  update         更新服务（仅更新镜像）"
    echo "  status         查看服务状态"
    echo "  logs           查看服务日志"
    echo "  logs-traefik   查看Traefik日志"
    echo "  ps             查看运行中的服务"
    echo "  help           显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 start       # 启动服务"
    echo "  $0 restart     # 重启服务并更新镜像"
    echo "  $0 update      # 更新服务镜像"
}

# 检查是否为Swarm模式
check_swarm() {
    if ! docker info | grep -q "Swarm: active"; then
        echo "错误: Docker未运行在Swarm模式"
        echo "请先初始化Swarm: docker swarm init"
        exit 1
    fi
}

# 启动服务
start_services() {
    echo "正在启动服务..."
    check_swarm
    
    # 检查网络是否存在，如果不存在则创建
    if ! docker network ls | grep -q "traefik-net"; then
        echo "创建traefik-net网络..."
        docker network create --driver overlay --attachable traefik-net
    fi
    
    # 部署服务
    docker stack deploy -c $COMPOSE_FILE $STACK_NAME
    
    echo "服务已启动"
    echo "Traefik管理面板: http://localhost:8080"
    echo "应用访问地址: http://tools.noobdriver.com"
}

# 停止服务
stop_services() {
    echo "正在停止服务..."
    docker stack rm $STACK_NAME
    
    # 等待服务完全停止
    echo "等待服务停止..."
    sleep 10
    
    echo "服务已停止"
}

# 重启服务并更新镜像
restart_services() {
    echo "正在重启服务并更新镜像..."
    check_swarm
    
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
    check_swarm
    
    # 拉取最新镜像
    echo "正在拉取最新镜像..."
    docker pull $IMAGE_NAME
    
    # 更新服务
    echo "正在更新服务..."
    docker service update \
        --image $IMAGE_NAME \
        $STACK_NAME\_$SERVICE_NAME
    
    echo "服务镜像已更新"
}

# 查看服务状态
status_services() {
    echo "服务状态:"
    docker stack services $STACK_NAME
}

# 查看服务日志
logs_services() {
    echo "HEIC Converter服务日志:"
    docker service logs $STACK_NAME\_$SERVICE_NAME
}

# 查看Traefik日志
logs_traefik() {
    echo "Traefik服务日志:"
    docker service logs $STACK_NAME\_$TRAEFIK_SERVICE_NAME
}

# 查看运行中的服务
ps_services() {
    echo "运行中的服务:"
    docker stack ps $STACK_NAME
}

# 主程序
main() {
    # 检查docker-compose.traefik.yml文件是否存在
    if [ ! -f "$COMPOSE_FILE" ]; then
        echo "错误: $COMPOSE_FILE 文件不存在"
        exit 1
    fi
    
    # 解析命令行参数
    case "$1" in
        start)
            start_services
            ;;
        stop)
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