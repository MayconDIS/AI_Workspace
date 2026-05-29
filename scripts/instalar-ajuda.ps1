#Requires -Version 5.1
<#
.SYNOPSIS
    Instalador do comando 'ajuda' no Perfil do PowerShell do Usuário.
.DESCRIPTION
    Registra uma função persistente 'ajuda' no perfil de carregamento do PowerShell
    para que o painel administrativo possa ser acessado de qualquer diretório.
    Copia os arquivos do projeto para o diretório central 'AI_Workspace' na unidade do sistema (e.g. C:\AI_Workspace).
#>

Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "  ║                " -NoNewline -ForegroundColor Cyan
Write-Host "INSTALADOR DO COMANDO AJUDA" -NoNewline -ForegroundColor White
Write-Host "             ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

# 1. Definir o diretório de destino na unidade do Windows ($env:SystemDrive)
$installDir = Join-Path $env:SystemDrive "AI_Workspace"
$currentProjectDir = Split-Path -Path $PSScriptRoot -Parent

# 2. Copiar os arquivos do projeto se não estiver rodando a partir da pasta final
if ($currentProjectDir -ne $installDir) {
    Write-Host "`n  [*] Copiando arquivos do workspace para a unidade do sistema..." -ForegroundColor DarkGray
    Write-Host "      Origem:  $currentProjectDir" -ForegroundColor DarkGray
    Write-Host "      Destino: $installDir" -ForegroundColor DarkGray
    
    try {
        if (-not (Test-Path $installDir)) {
            New-Item -Path $installDir -ItemType Directory -Force | Out-Null
        }
        
        # Copiar todos os itens recursivamente exceto a pasta .git
        Get-ChildItem -Path $currentProjectDir -Exclude ".git" | ForEach-Object {
            Copy-Item -Path $_.FullName -Destination $installDir -Recurse -Force
        }
        Write-Host "      -> Workspace salvo com sucesso em $installDir" -ForegroundColor Green
    } catch {
        Write-Host "  [!] ERRO: Não foi possível copiar os arquivos para a unidade do Windows: $($_.Exception.Message)" -ForegroundColor Red
        Read-Host "`n  Pressione Enter para sair"
        exit 1
    }
}

# 3. Caminho final do ajuda.ps1 no diretório instalado
$ajudaPath = Join-Path $installDir "scripts\ajuda.ps1"

# Código a ser inserido no perfil
$profileCode = @"

# region AI-WORKSPACE
function ajuda {
    powershell -NoLogo -ExecutionPolicy Bypass -File "$ajudaPath" -Language "pt"
}

function help {
    if (`$args.Count -gt 0) {
        Get-Help `@args
    } else {
        powershell -NoLogo -ExecutionPolicy Bypass -File "$ajudaPath" -Language "en"
    }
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

    if ($currentContent -match '# region AI-WORKSPACE' -or $currentContent -match 'function ajuda\s*\{' -or $currentContent -match 'function help\s*\{') {
        Write-Host "      -> Registro antigo detectado. Atualizando para nova versão..." -ForegroundColor DarkGray
        
        # Limpa bloco # region AI-WORKSPACE ou qualquer função ajuda/help simples
        $cleanedContent = $currentContent -replace '(?s)# region AI-WORKSPACE.*?# endregion AI-WORKSPACE', ''
        $cleanedContent = $cleanedContent -replace '(?s)function ajuda\s*\{.*?\}', ''
        $cleanedContent = $cleanedContent -replace '(?s)function help\s*\{.*?\}', ''
        $cleanedContent = $cleanedContent.Trim()
        Set-Content -Path $profilePath -Value $cleanedContent -Encoding UTF8
    }

    try {
        Add-Content -Path $profilePath -Value $profileCode -Encoding UTF8
        Write-Host "      [OK] Comandos 'ajuda' e 'help' instalados com sucesso neste perfil!" -ForegroundColor Green
    } catch {
        Write-Host "      [!] ERRO ao escrever no perfil: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# 4. Configurar fundo do terminal com a imagem quadriculada do workspace
Write-Host "`n  [*] Configurando imagem de fundo do Windows Terminal..." -ForegroundColor DarkGray
try {
    python "$installDir\scripts\definir-fundo.py" "$installDir\assets\background.png" | Out-Null
    Write-Host "      [OK] Imagem de fundo configurada!" -ForegroundColor Green
} catch {
    Write-Host "      [!] Não foi possível configurar o fundo do terminal automaticamente: $($_.Exception.Message)" -ForegroundColor DarkGray
}

Write-Host "`n  Importante: Feche e abra o PowerShell novamente, ou execute o comando abaixo" -ForegroundColor Yellow
Write-Host "  para carregar o comando imediatamente na sessão atual:" -ForegroundColor Yellow
Write-Host "  . `$PROFILE" -ForegroundColor Cyan

Read-Host "`n  Pressione Enter para concluir"

