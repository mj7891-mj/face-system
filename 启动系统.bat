@echo off
chcp 65001 >nul
cd /d "%~dp0"

if not exist "venv\Scripts\python.exe" (
  echo [错误] 未找到虚拟环境 venv，请先按 README.md 安装依赖。
  pause
  exit /b 1
)

echo 正在启动简易人脸识别系统...
echo 打开浏览器后访问 http://127.0.0.1:8000/recognize/
start "" http://127.0.0.1:8000/recognize/

"venv\Scripts\python.exe" manage.py runserver 127.0.0.1:8000
pause