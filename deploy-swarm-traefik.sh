#!/bin/bash

# Docker Swarm + Traefik 部署脚本
# 支持启动、停止、重启所有服务或指定服务

set -e  # 遇到错误时退出

# 配置变量
STACK_NAME="heic-converter-traefik"
COMPOSE_FILE="docker-compose.traefik.yml"

# 显示帮助信息
show_help() {
    echo "用法: $0 [选项] [服务名]"
    echo "选项:"
    echo "  -s, --stop [service]       停止服务(指定服务或所有服务)"
    echo "  -r, --restart [service]    重启服务(指定服务或所有服务)"
    echo "  -u, --update [service]     更新服务(指定服务或所有服务)"
    echo "  -d, --deploy               部署所有服务"
    echo "  -l, --list                 查看所有服务状态"
    echo "  -i, --info                 查看部署信息"
    echo "  -h, --help                 显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0                           # 部署所有服务"
    echo "  $0 -s                        # 停止所有服务"
    echo "  $0 -s heic-converter         # 停止heic-converter服务"
    echo "  $0 -r                        # 重启所有服务"
    echo "  $0 -r traefik                # 重启traefik服务"
    echo "  $0 -u                        # 更新所有服务"
    echo "  $0 -u heic-converter         # 更新heic-converter服务"
    echo "  $0 -l                        # 查看所有服务状态"
    echo "  $0 -i                        # 查看部署信息"
}

# 解析命令行参数
ACTION=""
SERVICE_NAME=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--stop)
            ACTION="stop"
            SERVICE_NAME="$2"
            if [[ -n "$SERVICE_NAME" && "$SERVICE_NAME" != "-"* ]]; then
                shift 2
            else
                shift
            fi
            ;;
        -r|--restart)
            ACTION="restart"
            SERVICE_NAME="$2"
            if [[ -n "$SERVICE_NAME" && "$SERVICE_NAME" != "-"* ]]; then
                shift 2
            else
                shift
            fi
            ;;
        -u|--update)
            ACTION="update"
            SERVICE_NAME="$2"
            if [[ -n "$SERVICE_NAME" && "$SERVICE_NAME" != "-"* ]]; then
                shift 2
            else
                shift
            fi
            ;;
        -d|--deploy)
            ACTION="deploy"
            shift
            ;;
        -l|--list)
            ACTION="list"
            shift
            ;;
        -i|--info)
            ACTION="info"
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

# 检查是否在管理节点上运行
if ! docker info | grep -q "Swarm: active"; then
    echo "错误: Docker Swarm 未激活。请在管理节点上运行此脚本。"
    exit 1
fi

# 停止服务
stop_services() {
    if [[ -n "$SERVICE_NAME" ]]; then
        echo "正在停止服务: $SERVICE_NAME..."
        docker service rm $STACK_NAME_$SERVICE_NAME
    else
        echo "正在停止所有服务..."
        docker stack rm $STACK_NAME
    fi
}

# 重启服务
restart_services() {
    if [[ -n "$SERVICE_NAME" ]]; then
        echo "正在重启服务: $SERVICE_NAME..."
        docker service update --force $STACK_NAME_$SERVICE_NAME
    else
        echo "正在重启所有服务..."
        docker stack services $STACK_NAME | awk 'NR>1 {print $1}' | xargs -I {} docker service update --force {}
    fi
}

# 更新镜像
update_images() {
    echo "正在更新镜像..."
    docker compose -f $COMPOSE_FILE pull
}

# 部署服务
deploy_services() {
    echo "正在部署带 Traefik 的堆栈..."
    docker stack deploy -c $COMPOSE_FILE $STACK_NAME

    echo "部署完成！"
    echo "您可以使用以下命令检查服务状态: docker service ls"
    echo "Traefik 控制面板访问地址: http://<管理节点IP>:8080"
    echo "您的服务访问地址: http://tools.noobdriver.com"
}

# 查看服务状态
list_services() {
    echo "正在获取服务状态..."
    docker service ls --filter name=$STACK_NAME
}

# 查看部署信息
info_services() {
    echo "堆栈信息:"
    docker stack ps $STACK_NAME
    
    echo -e "\n服务详情:"
    docker stack services $STACK_NAME
    
    echo -e "\nTraefik 控制面板访问地址: http://<管理节点IP>:8080"
    echo "您的服务访问地址: http://tools.noobdriver.com"
}

# 根据操作执行相应功能
case "$ACTION" in
    "stop")
        stop_services
        ;;
    "restart")
        update_images
        restart_services
        ;;
    "update")
        update_images
        ;;
    "list")
        list_services
        ;;
    "info")
        info_services
        ;;
    "deploy"|"")
        # 部署前先更新镜像
        update_images
        # 检查是否已部署同名堆栈
        if docker stack ls | grep -q "$STACK_NAME"; then
            echo "正在移除已存在的堆栈..."
            docker stack rm $STACK_NAME
            echo "等待堆栈完全移除..."
            sleep 10
        fi
        deploy_services
        ;;
    *)
        echo "未知操作: $ACTION"
        show_help
        exit 1
        ;;
esac