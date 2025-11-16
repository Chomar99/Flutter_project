@echo off
echo ================================
echo Creation de la structure du projet
echo ================================

REM Créer les dossiers
mkdir lib\screens 2>nul
mkdir lib\services 2>nul
mkdir lib\models 2>nul
mkdir lib\widgets 2>nul
mkdir lib\utils 2>nul
mkdir lib\l10n 2>nul
mkdir assets\images 2>nul
mkdir assets\sounds 2>nul
mkdir assets\animations 2>nul

echo Dossiers crees avec succes!
echo.

REM Créer les fichiers
echo Creation des fichiers...

REM Main
type nul > lib\main.dart

REM Screens
type nul > lib\screens\home_screen.dart
type nul > lib\screens\document_scan_screen.dart
type nul > lib\screens\barcode_scan_screen.dart
type nul > lib\screens\results_screen.dart
type nul > lib\screens\history_screen.dart
type nul > lib\screens\settings_screen.dart
type nul > lib\screens\about_screen.dart

REM Services
type nul > lib\services\document_service.dart
type nul > lib\services\barcode_service.dart
type nul > lib\services\storage_service.dart
type nul > lib\services\permission_service.dart
type nul > lib\services\notification_service.dart

REM Models
type nul > lib\models\document_scan.dart
type nul > lib\models\barcode_scan.dart
type nul > lib\models\scan_result.dart

REM Widgets
type nul > lib\widgets\custom_button.dart
type nul > lib\widgets\result_card.dart
type nul > lib\widgets\scan_type_card.dart
type nul > lib\widgets\history_item.dart

REM Utils
type nul > lib\utils\app_theme.dart
type nul > lib\utils\constants.dart
type nul > lib\utils\helpers.dart

echo.
echo ================================
echo Fichiers crees avec succes!
echo ================================
echo.
echo Installation des dependances...
call flutter pub get

echo.
echo ================================
echo Configuration terminee!
echo ================================
pause