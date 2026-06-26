@echo off
chcp 65001 >nul
echo ============================================
echo  高校成绩管理系统 - Docker 一键部署脚本
echo ============================================
echo.

:: Check Docker
where docker >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 未找到 Docker，请先安装 Docker Desktop
    echo 下载地址: https://www.docker.com/products/docker-desktop/
    pause
    exit /b 1
)

:: Check Docker Compose
where docker-compose >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [提示] 使用 docker compose 插件模式
    set COMPOSE_CMD=docker compose
) else (
    set COMPOSE_CMD=docker-compose
)

cd /d "%~dp0"

echo [1/3] 构建镜像...
%COMPOSE_CMD% build
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 构建失败
    pause
    exit /b 1
)

echo [2/3] 启动所有服务...
%COMPOSE_CMD% up -d
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 启动失败
    pause
    exit /b 1
)

echo [3/3] 等待数据库初始化（约30秒）...
echo 等待后端服务就绪...
:wait_loop
timeout /t 5 /nobreak >nul
curl -s http://localhost:8080/api/auth/login -X POST -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"123456\"}" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    goto wait_loop
)

echo.
echo ============================================
echo  部署完成!
echo ============================================
echo.
echo  前端地址:    http://localhost:3000
echo  后端API:     http://localhost:8080/api
echo  MySQL端口:   localhost:3307
echo.
echo  测试账号:
echo    管理员 - admin / 123456
echo    教师  - teacher01 / 123456
echo    学生  - 202400001 / 123456
echo.
echo  常用命令:
echo    docker compose logs -f    查看日志
echo    docker compose down       停止所有容器
echo    docker compose restart    重启所有容器
echo.
pause
