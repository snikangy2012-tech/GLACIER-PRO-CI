@echo off
echo ========================================
echo   GLACIER PRO CI - Application Windows
echo ========================================
echo.

echo [1/3] Verification du backend...
timeout /t 2 /nobreak >nul

curl -s http://localhost:3000/api/health >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERREUR] Le backend ne repond pas sur le port 3000
    echo.
    echo Veuillez d'abord lancer le backend dans un autre terminal :
    echo   cd backend
    echo   npm run dev
    echo.
    pause
    exit /b 1
)

echo [OK] Backend operationnel sur http://localhost:3000
echo.

echo [2/3] Preparation Flutter...
flutter pub get >nul 2>&1
echo [OK] Dependances Flutter a jour
echo.

echo [3/3] Lancement de l'application Windows...
echo.
echo ========================================
echo   Identifiants de connexion :
echo   Email    : admin@glacier.ci
echo   Password : admin123
echo ========================================
echo.

flutter run -d windows

pause
