#Requires -Version 5.1
<#
.SYNOPSIS
    Instalador do comando 'ajuda' no Perfil do PowerShell do Usuário.
.DESCRIPTION
    Registra uma função persistente 'ajuda' no perfil de carregamento do PowerShell
    para que o painel administrativo possa ser acessado de qualquer diretório.
#>

Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "  ║                " -NoNewline -ForegroundColor Cyan
Write-Host "INSTALADOR DO COMANDO AJUDA" -NoNewline -ForegroundColor White
Write-Host "             ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

# Caminho do Perfil do PowerShell
$profilePath = $PROFILE
$profileDir = Split-Path -Path $profilePath -Parent

Write-Host "`n  [*] Verificando diretório do perfil..." -ForegroundColor DarkGray
if (-not (Test-Path $profileDir)) {
    try {
        New-Item -Path $profileDir -ItemType Directory -Force | Out-Null
        Write-Host "      -> Diretório criado em: $profileDir" -ForegroundColor Green
    } catch {
        Write-Host "  [!] ERRO: Não foi possível criar o diretório do perfil: $($_.Exception.Message)" -ForegroundColor Red
        Read-Host "`n  Pressione Enter para sair"
        exit 1
    }
}

Write-Host "  [*] Verificando arquivo do perfil..." -ForegroundColor DarkGray
if (-not (Test-Path $profilePath)) {
    try {
        New-Item -Path $profilePath -ItemType File -Force | Out-Null
        Write-Host "      -> Arquivo de perfil criado." -ForegroundColor Green
    } catch {
        Write-Host "  [!] ERRO: Não foi possível criar o arquivo de perfil: $($_.Exception.Message)" -ForegroundColor Red
        Read-Host "`n  Pressione Enter para sair"
        exit 1
    }
}

# Caminho real de ajuda.ps1 detectado em tempo de execução
$ajudaPath = Join-Path $PSScriptRoot "ajuda.ps1"

# Código a ser inserido no perfil
$profileCode = @"

# region AI-WORKSPACE
function ajuda {
    powershell -NoLogo -ExecutionPolicy Bypass -File "$ajudaPath"
}
# endregion AI-WORKSPACE
"@

$hasCode = $false
$currentContent = Get-Content -Path $profilePath -ErrorAction SilentlyContinue | Out-String

if ($currentContent -match '# region AI-WORKSPACE') {
    $hasCode = $true
}

if ($hasCode) {
    Write-Host "  [!] O comando 'ajuda' já está registrado no seu perfil." -ForegroundColor Yellow
    $choice = Read-Host "      Deseja reinstalar/atualizar o comando? [S/n]"
    if ($choice -match '^[nN]') {
        Write-Host "`n  Instalação cancelada pelo usuário." -ForegroundColor DarkGray
        Read-Host "`n  Pressione Enter para sair"
        exit 0
    }
    
    # Remover o bloco anterior para reinstalação limpa
    Write-Host "  [*] Removendo registro antigo..." -ForegroundColor DarkGray
    $cleanedContent = $currentContent -replace '(?s)# region AI-WORKSPACE.*?# endregion AI-WORKSPACE', ''
    $cleanedContent = $cleanedContent.Trim()
    Set-Content -Path $profilePath -Value $cleanedContent -Encoding UTF8
}

Write-Host "  [*] Escrevendo atalho no perfil do PowerShell..." -ForegroundColor DarkGray
try {
    Add-Content -Path $profilePath -Value $profileCode -Encoding UTF8
    Write-Host "`n  [OK] Comando 'ajuda' instalado com sucesso no perfil!" -ForegroundColor Green
    Write-Host "       Caminho: $profilePath" -ForegroundColor DarkGray
    Write-Host "`n  Importante: Feche e abra o PowerShell novamente, ou execute o comando abaixo" -ForegroundColor Yellow
    Write-Host "  para carregar o comando imediatamente na sessão atual:" -ForegroundColor Yellow
    Write-Host "  . `$PROFILE" -ForegroundColor Cyan
} catch {
    Write-Host "  [!] ERRO ao escrever no arquivo do perfil: $($_.Exception.Message)" -ForegroundColor Red
}

Read-Host "`n  Pressione Enter para concluir"
