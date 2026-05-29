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

# Caminhos de Perfis do PowerShell (Windows PowerShell e PowerShell Core)
$homeDocuments = [System.IO.Path]::Combine([Environment]::GetFolderPath("MyDocuments"))
$profilePaths = @(
    (Join-Path $homeDocuments "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"),
    (Join-Path $homeDocuments "PowerShell\Microsoft.PowerShell_profile.ps1")
)

foreach ($profilePath in $profilePaths) {
    $profileDir = Split-Path -Path $profilePath -Parent
    Write-Host "`n  [*] Configurando perfil: $profilePath" -ForegroundColor Yellow
    
    if (-not (Test-Path $profileDir)) {
        try {
            New-Item -Path $profileDir -ItemType Directory -Force | Out-Null
            Write-Host "      -> Diretório criado em: $profileDir" -ForegroundColor Green
        } catch {
            Write-Host "      [!] ERRO: Não foi possível criar o diretório: $($_.Exception.Message)" -ForegroundColor Red
            continue
        }
    }

    if (-not (Test-Path $profilePath)) {
        try {
            New-Item -Path $profilePath -ItemType File -Force | Out-Null
            Write-Host "      -> Arquivo de perfil criado." -ForegroundColor Green
        } catch {
            Write-Host "      [!] ERRO: Não foi possível criar o arquivo: $($_.Exception.Message)" -ForegroundColor Red
            continue
        }
    }

    $currentContent = Get-Content -Path $profilePath -ErrorAction SilentlyContinue | Out-String
    if ($null -eq $currentContent) { $currentContent = "" }

    if ($currentContent -match '# region AI-WORKSPACE' -or $currentContent -match 'function ajuda\s*\{') {
        Write-Host "      -> Registro antigo detectado. Atualizando para nova versão..." -ForegroundColor DarkGray
        
        # Limpa bloco # region AI-WORKSPACE ou qualquer função ajuda simples
        $cleanedContent = $currentContent -replace '(?s)# region AI-WORKSPACE.*?# endregion AI-WORKSPACE', ''
        $cleanedContent = $cleanedContent -replace '(?s)function ajuda\s*\{.*?\}', ''
        $cleanedContent = $cleanedContent.Trim()
        Set-Content -Path $profilePath -Value $cleanedContent -Encoding UTF8
    }

    try {
        Add-Content -Path $profilePath -Value $profileCode -Encoding UTF8
        Write-Host "      [OK] Comando 'ajuda' instalado com sucesso neste perfil!" -ForegroundColor Green
    } catch {
        Write-Host "      [!] ERRO ao escrever no perfil: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n  Importante: Feche e abra o PowerShell novamente, ou execute o comando abaixo" -ForegroundColor Yellow
Write-Host "  para carregar o comando imediatamente na sessão atual:" -ForegroundColor Yellow
Write-Host "  . `$PROFILE" -ForegroundColor Cyan

Read-Host "`n  Pressione Enter para concluir"
