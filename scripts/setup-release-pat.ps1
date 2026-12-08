# Скрипт для настройки RELEASE_PAT секрета в GitHub Actions
# 
# Использование:
# 1. Создайте PAT на https://github.com/settings/tokens/new
#    - Note: "RELEASE_PAT for music-downloader"
#    - Expiration: 1 год (или дольше)
#    - Scopes: отметьте "repo" (полный доступ к репозиториям)
#    - Нажмите "Generate token" и скопируйте токен
#
# 2. Запустите этот скрипт:
#    .\scripts\setup-release-pat.ps1 -Token "ghp_ваш_токен"
#
# Или интерактивно (скрипт запросит токен):
#    .\scripts\setup-release-pat.ps1

param(
    [Parameter(Mandatory=$false)]
    [string]$Token
)

$Repo = "AlexeyShirshov/music-downloader"

if ([string]::IsNullOrWhiteSpace($Token)) {
    Write-Host "Создайте Personal Access Token (classic):" -ForegroundColor Yellow
    Write-Host "  https://github.com/settings/tokens/new?scopes=repo&description=RELEASE_PAT+for+music-downloader" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Необходимые настройки:" -ForegroundColor Yellow
    Write-Host "  - Note: RELEASE_PAT for music-downloader"
    Write-Host "  - Expiration: 1 год (или дольше)"
    Write-Host "  - Scopes: отметьте 'repo' (полный доступ)"
    Write-Host ""
    $SecureToken = Read-Host "Вставьте созданный токен (ghp_...)" -AsSecureString
    $Token = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureToken)
    )
}

if ([string]::IsNullOrWhiteSpace($Token)) {
    Write-Error "Токен не может быть пустым"
    exit 1
}

Write-Host "Добавляю секрет RELEASE_PAT в $Repo..." -ForegroundColor Yellow

try {
    # Используем gh secret set — он сам шифрует и отправляет секрет
    $Token | gh secret set RELEASE_PAT --repo $Repo 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Секрет RELEASE_PAT успешно добавлен!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Теперь workflow release.yml сможет пушить релизы." -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Проверка:" -ForegroundColor Yellow
        Write-Host "  gh secret list --repo $Repo"
    } else {
        Write-Error "Ошибка при добавлении секрета"
        exit 1
    }
} catch {
    Write-Error "Ошибка: $_"
    exit 1
}