@echo off
chcp 65001 >nul
echo ============================================
echo  高校成绩管理系统 - Docker 完整部署脚本
echo ============================================
echo.

:: ===== 第 1 步：检测 Docker =====
where docker >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [错误] Docker 未安装，请先安装 Docker Desktop
    echo 下载地址: https://www.docker.com/products/docker-desktop/
    pause
    exit /b 1
)

:: ===== 第 2 步：检测 Docker 引擎是否运行 =====
docker ps >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [提示] Docker 引擎未运行，正在尝试启动...
    start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    echo 请稍等，Docker Desktop 启动约需 30-60 秒...
    echo.
    echo 如果长时间无法启动，请以管理员身份运行以下命令启用 WSL2：
    echo.
    echo   dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /quiet
    echo   dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /quiet
    echo   wsl --set-default-version 2
    echo.
    echo 然后重启电脑，再运行此脚本。
    pause
    exit /b 1
)

:: ===== 第 3 步：构建并启动 =====
cd /d "%~dp0"
echo [1/3] 构建 Docker 镜像...
docker compose build
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 构建失败，查看上方错误信息
    pause
    exit /b 1
)

echo [2/3] 启动所有服务...
docker compose up -d
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 启动失败
    pause
    exit /b 1
)

echo [3/3] 等待服务就绪（约 30 秒）...
:wait_ready
timeout /t 5 /nobreak >nul
curl -s http://localhost:8080/api/auth/login -X POST -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"123456\"}" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   等待后端...
    goto wait_ready
)

echo.
echo ============================================
echo  ✓ 部署成功！
echo ============================================
echo.
echo  前端地址:    http://localhost:3000
echo  后端 API:    http://localhost:8080/api
echo  MySQL 端口:  localhost:3307
echo.
echo  测试账号:
echo    管理员 - admin / 123456
echo    教师  - teacher01 / 123456
echo    学生  - 202400001 / 123456
echo.
echo  常用命令:
echo    docker compose logs -f    查看日志
echo    docker compose down       停止
echo    docker compose restart    重启
echo.
pause
