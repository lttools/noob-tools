# 在线图片工具箱

一个基于Vue 3和Element Plus的在线图片处理工具箱，提供HEIC转JPG、图片转Base64、图片压缩、JSON格式化和文本对比等多种功能。所有处理都在浏览器端完成，无需上传图片，保护用户隐私。

## 项目概述

本项目是一个纯前端的在线工具箱，包含多种实用的图片处理和文本处理功能：

### 图片处理功能
- **HEIC转JPG转换器**：将苹果设备拍摄的HEIC格式照片转换为广泛兼容的JPG格式
- **图片转Base64编码工具**：将图片文件转换为Base64编码格式，便于嵌入到网页中
- **图片压缩工具**：在保持视觉质量的同时减小图片文件大小，优化网页加载速度

### 文本处理功能
- **JSON格式化工具**：验证并格式化JSON字符串，提供详细的错误定位信息
- **文本对比工具**：对比两段文本的差异，高亮显示不同之处

## 技术栈

- **框架**: Vue 3 (Composition API) + TypeScript
- **构建工具**: Vite
- **UI框架**: Element Plus
- **路由管理**: Vue Router
- **状态管理**: Pinia
- **HEIC处理**: heic2any库
- **部署**: Docker + Docker Compose + Docker Swarm

## 项目结构

```
heic-converter/
├── public/                    # 静态资源
│   └── favicon.ico
├── src/
│   ├── assets/                # 静态资源文件
│   ├── components/            # 公共组件
│   ├── modules/               # 功能模块
│   │   ├── heic-converter/    # HEIC转JPG模块
│   │   ├── image-to-base64/   # 图片转Base64模块
│   │   ├── image-compressor/  # 图片压缩模块
│   │   ├── json-formatter/    # JSON格式化模块
│   │   └── text-compare/      # 文本对比模块
│   ├── router/                # 路由配置
│   ├── stores/                # 状态管理
│   ├── utils/                 # 工具类
│   ├── views/                 # 页面视图
│   ├── App.vue                # 根组件
│   └── main.ts                # 入口文件
├── .gitignore                 # Git忽略文件
├── .dockerignore              # Docker忽略文件
├── Dockerfile                 # 生产环境Docker配置
├── Dockerfile.dev             # 开发环境Docker配置
├── docker-compose.yml         # Docker Compose配置
├── docker-compose.swarm.yml   # Docker Swarm配置
├── docker-compose.traefik.yml # Traefik配置
├── build-docker.sh            # Docker构建脚本
├── push-aliyun.sh             # 阿里云镜像推送脚本
├── deploy-swarm.sh            # Docker Swarm部署脚本(高级版)
├── deploy-swarm-simple.sh     # Docker Swarm部署脚本(简化版)
├── manage-traefik.sh          # Traefik管理脚本
├── env.d.ts                   # TypeScript环境声明
├── index.html                 # HTML模板
├── package.json               # 项目配置和依赖
├── README.md                  # 项目说明文档
├── PROJECT.md                 # 项目详细介绍
├── tsconfig.json              # TypeScript配置
├── tsconfig.app.json          # 应用TypeScript配置
├── tsconfig.node.json         # Node.js TypeScript配置
└── vite.config.ts             # Vite配置
```

## 功能模块

### 1. HEIC转JPG转换器 (`/heic-converter`)
- 将苹果设备拍摄的HEIC格式照片转换为广泛兼容的JPG格式
- 支持拖拽上传和点击上传
- 实时预览原始HEIC图片和转换后的JPG图片
- 保持高质量转换（质量值0.95）
- 支持下载转换后的图片

### 2. 图片转Base64编码工具 (`/image-to-base64`)
- 将各种格式的图片文件转换为Base64编码格式
- 支持JPG、PNG、GIF、WEBP、SVG等常见图片格式
- 支持HEIC格式图片的预览和转换
- 自动生成Base64编码并提供复制功能
- 实时预览原始图片

### 3. 图片压缩工具 (`/image-compressor`)
- 在保持视觉质量的同时减小图片文件大小
- 支持多种输出格式（JPEG、PNG、WEBP）
- 可调节压缩质量（0.1-1.0）
- 可设置最大宽度和高度
- 显示压缩前后的文件大小对比
- 实时预览原始图片和压缩后图片

### 4. JSON格式化工具 (`/json-formatter`)
- 验证JSON字符串的语法正确性
- 格式化JSON字符串为易读的格式
- 提供详细的错误信息和定位
- 支持错误位置高亮显示

### 5. 文本对比工具 (`/text-compare`)
- 对比两段文本的差异
- 高亮显示新增、删除和修改的行
- 字符级别的差异标记
- 提供差异统计信息

## 本地开发

### 环境要求
- Node.js >= 16
- npm 或 yarn

### 安装依赖
```sh
npm install
```

### 开发运行
```sh
npm run dev
```

### 构建生产版本
```sh
npm run build
```

## Docker部署

项目提供了完整的Docker支持，包括开发和生产环境。

### Docker Compose部署（推荐）

启动所有服务：
```sh
docker-compose up
```

只启动生产环境：
```sh
docker-compose up heic-converter
```

只启动开发环境：
```sh
docker-compose up heic-converter-dev
```

使用阿里云镜像：
```sh
docker-compose up heic-converter-aliyun
```

### Docker脚本部署

构建和运行：
```sh
# 构建生产环境镜像并运行
./build-docker.sh prod

# 构建开发环境镜像
./build-docker.sh dev

# 推送镜像到阿里云
./build-docker.sh push
# 或
./push-aliyun.sh

# 构建多架构镜像（支持x86和ARM）
./build-docker.sh build-multi
```

注意：如果需要为特定架构构建镜像，可以使用以下命令：
- `./build-docker.sh prod amd` - 为x86架构构建
- `./build-docker.sh prod arm` - 为ARM架构构建
- `./build-docker.sh build-multi` - 构建多架构镜像（推荐用于跨平台部署）

### 手动Docker命令

构建镜像：
```sh
docker build -t heic-converter .
```

运行容器：
```sh
docker run -d -p 5173:80 --name heic-converter heic-converter
```

使用阿里云镜像：
```sh
# 拉取镜像
docker pull registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools:heic-converter-latest

# 运行容器
docker run -d -p 5173:80 --name heic-converter registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools:heic-converter-latest
```

## Docker Swarm部署

项目支持Docker Swarm集群部署。

### 简化版部署脚本

```sh
# 部署到Swarm集群
./deploy-swarm-simple.sh

# 更新现有服务
./deploy-swarm-simple.sh -u

# 停止服务
./deploy-swarm-simple.sh -s
```

### 高级版部署脚本

```sh
# 部署到指定节点
./deploy-swarm.sh -n <node-name>

# 部署多个副本
./deploy-swarm.sh -r 3

# 更新现有服务
./deploy-swarm.sh -u

# 停止服务
./deploy-swarm.sh -s
```

### Traefik部署脚本

项目提供了专门的Traefik管理脚本，支持单机模式和Swarm模式：

#### 单机模式（推荐用于开发和测试）

脚本会自动检测使用`docker compose`或`docker-compose`命令：

```sh
# 启动服务
./manage-traefik-standalone.sh up

# 停止并删除服务
./manage-traefik-standalone.sh down

# 重启服务并更新镜像
./manage-traefik-standalone.sh restart

# 更新服务镜像
./manage-traefik-standalone.sh update

# 查看服务状态
./manage-traefik-standalone.sh status

# 查看服务日志
./manage-traefik-standalone.sh logs

# 查看Traefik日志
./manage-traefik-standalone.sh logs-traefik

# 查看运行中的容器
./manage-traefik-standalone.sh ps
```

注意：脚本会自动创建所需的Docker网络，如果遇到网络相关的错误，请确保没有残留的网络或容器。

#### Swarm模式（用于生产环境集群部署）

```sh
# 启动服务
./manage-traefik.sh start

# 停止服务
./manage-traefik.sh stop

# 重启服务并更新镜像
./manage-traefik.sh restart

# 更新服务镜像
./manage-traefik.sh update

# 查看服务状态
./manage-traefik.sh status

# 查看服务日志
./manage-traefik.sh logs

# 查看Traefik日志
./manage-traefik.sh logs-traefik

# 查看运行中的服务
./manage-traefik.sh ps
```

## 阿里云镜像仓库

所有Docker镜像都推送到阿里云镜像仓库：
```
registry.cn-shanghai.aliyuncs.com/noobdriver/web_tools:heic-converter-latest
```

## 访问地址

应用默认运行在 http://localhost:5173

## 隐私保护

所有图片处理都在浏览器端完成，图片文件不会上传到任何服务器，充分保护用户隐私。
