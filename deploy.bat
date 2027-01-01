@echo off
REM MOVIEFRIENDS_DEPLOY_V2_2
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"

echo ========================================================
echo   MOVIEFRIENDS — Деплой в GitHub / Cloudflare Pages
echo ========================================================
echo.

where git >nul 2>&1
if errorlevel 1 (
    echo [ОШИБКА] Git не найден в PATH.
    goto :fail
)

if not exist ".git" (
    echo [ОШИБКА] В папке %CD% не найден Git-репозиторий.
    goto :fail
)

echo [1/4] Текущее состояние репозитория:
git status -sb
echo.

echo [2/4] Подготовка файлов продакшена...
if exist "index.html" git add "index.html"
if exist "banner.jpg" git add "banner.jpg"
if exist "README.md" git add "README.md"
if exist ".gitignore" git add ".gitignore"
if exist "deploy.bat" git add "deploy.bat"
if exist "posters" git add "posters"
git add -u

git diff --cached --quiet
if not errorlevel 1 (
    echo.
    echo [SKIP] Нет новых изменений для отправки.
    goto :done
)

echo.
echo Файлы, готовые к отправке:
git diff --cached --stat
echo.

set "MSG="
set /p "MSG=Комментарий к коммиту [Enter = авто]: "
if "%MSG%"=="" (
    set "HH=%time:~0,2%"
    set "HH=%HH: =0%"
    set "MSG=Update %date% %HH%:%time:~3,2%"
)

echo.
echo [3/4] Коммит: "%MSG%"
git commit -m "%MSG%"
if errorlevel 1 (
    echo [ОШИБКА] Не удалось создать коммит.
    goto :fail
)

echo.
echo [4/4] Синхронизация и отправка в origin/main...
git pull --rebase --autostash origin main
if errorlevel 1 (
    echo [ПРЕДУПРЕЖДЕНИЕ] Не удалось выполнить pull --rebase. Пробую push...
)

git push origin main
if errorlevel 1 (
    echo.
    echo [ОШИБКА] git push завершился с ошибкой. Проверьте сеть или авторизацию GitHub.
    goto :fail
)

echo.
echo [ГОТОВО] Изменения отправлены на GitHub.
echo Cloudflare Pages обновит сайт автоматически через 30-60 секунд (Ctrl+F5).

:done
echo.
if /I not "%~1"=="--no-pause" pause
exit /b 0

:fail
echo.
if /I not "%~1"=="--no-pause" pause
exit /b 1
