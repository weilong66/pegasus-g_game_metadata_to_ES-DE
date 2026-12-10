@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo ==========================================
echo  天马G转换工具 - 项目本地环境初始化
echo ==========================================
echo.

echo [1/4] 检查 Python ...
where python >nul 2>nul
if errorlevel 1 (
    echo   [失败] 未找到 python，请先安装 Python 3.8+ 并勾选 "Add to PATH"
    goto :end
)
python -c "import sys; sys.exit(0 if sys.version_info[:2] >= (3, 8) else 1)"
if errorlevel 1 (
    echo   [失败] Python 版本低于 3.8
    goto :end
)
for /f "delims=" %%v in ('python -c "import sys;print(sys.version.split()[0])"') do echo   Python %%v

echo.
echo [2/4] 创建/检查项目内虚拟环境 .venv ...
if exist ".venv\Scripts\python.exe" (
    echo   已存在，跳过创建
) else (
    python -m venv .venv
    if errorlevel 1 (
        echo   [失败] 创建虚拟环境失败
        goto :end
    )
    echo   已创建 .venv
)

set "PY=%~dp0.venv\Scripts\python.exe"

echo.
echo [3/4] 安装依赖到 .venv（不影响系统 Python）...
"%PY%" -m pip install --upgrade pip -q
"%PY%" -m pip install -r requirements.txt
if errorlevel 1 (
    echo.
    echo   直连安装失败，改用清华镜像重试 ...
    "%PY%" -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
    if errorlevel 1 (
        echo   清华镜像失败，改用阿里云镜像重试 ...
        "%PY%" -m pip install -r requirements.txt -i https://mirrors.aliyun.com/pypi/simple
        if errorlevel 1 (
            echo   [失败] 依赖安装失败，请检查网络后重试
            goto :end
        )
    )
)

echo.
echo   安装可选依赖 py7zr（仅 .7z 解压需要，失败不影响使用）...
"%PY%" -m pip install -q --only-binary=:all: py7zr
if errorlevel 1 (
    echo   [跳过] 当前 Python 版本（3.1x）暂无 py7zr 的预编译依赖，.7z 解压不可用
) else (
    echo   py7zr 安装成功
)

echo.
echo [4/4] 环境自检 ...
"%PY%" -c "import PIL, pypinyin; print('  Pillow   ', PIL.__version__); print('  pypinyin ', pypinyin.__version__)"
if errorlevel 1 echo   [警告] 核心依赖 Pillow / pypinyin 导入失败
"%PY%" -c "import rarfile" >nul 2>nul && echo   rarfile  OK || echo   rarfile  未安装（可选，影响 .rar 解压）
"%PY%" -c "import py7zr" >nul 2>nul && echo   py7zr    OK || echo   py7zr    未安装（可选，影响 .7z 解压）

if exist "tools\ffmpeg.exe" (
    echo   ffmpeg   使用项目内 tools\ffmpeg.exe
) else (
    where ffmpeg >nul 2>nul
    if errorlevel 1 (
        echo   ffmpeg   未找到（可选，仅影响视频截图；可把 ffmpeg.exe 和 ffprobe.exe 放进 tools\ 目录）
    ) else (
        echo   ffmpeg   OK（系统 PATH）
    )
)

echo.
echo 初始化完成。双击 run.bat 启动，或执行：
echo   .venv\Scripts\python pegasus-g_gamelist_conversion_gui.py

:end
echo.
if not defined NO_PAUSE pause
endlocal
