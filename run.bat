@echo off
chcp 65001 >nul
cd /d "%~dp0"

if not exist ".venv\Scripts\pythonw.exe" (
    echo 首次运行，正在初始化项目环境 ...
    set "NO_PAUSE=1"
    call "%~dp0setup_env.bat"
    if not exist ".venv\Scripts\pythonw.exe" (
        echo 环境初始化失败，请手动运行 setup_env.bat 查看原因
        pause
        exit /b 1
    )
)

start "" ".venv\Scripts\pythonw.exe" "pegasus-g_gamelist_conversion_gui.py"
