#Requires -Version 5.1
<#
.SYNOPSIS
    Módulo de Otimização Segura para Windows.
.DESCRIPTION
    Cria pontos de restauração, desativa telemetria e remove bloatware
    sem afetar serviços essenciais de rede, jogos ou desenvolvimento.
#>

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "`n  [!] ERRO: Este script precisa ser executado como Administrador." -ForegroundColor Red
    Write-Host "      Abra o PowerShell como Administrador e tente novamente." -ForegroundColor Yellow
    Read-Host "`n  Pressione Enter para sair"
    exit
}

# ═══════════════════════════════════════════
# Funções de Otimização
# ═══════════════════════════════════════════

function Criar-PontoRestauracao {
    Write-Host "`n  [1/3] Criando Ponto de Restauração do Sistema..." -ForegroundColor Cyan
    Write-Host "  (Isso garante uma forma fácil de reverter as alterações caso necessário)" -ForegroundColor DarkGray
    try {
        Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "Workspace_Otimizacao_Segura" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        Write-Host "`n  [OK] Ponto de restauração 'Workspace_Otimizacao_Segura' criado." -ForegroundColor Green
    } catch {
        Write-Host "`n  [!] AVISO: Não foi possível criar o ponto de restauração automático." -ForegroundColor Yellow
        Write-Host "      Motivo: $($_.Exception.Message)" -ForegroundColor DarkGray
        Write-Host "      (A Proteção do Sistema pode estar desativada no seu Windows)." -ForegroundColor DarkGray
    }
}

function Desativar-Telemetria {
    Write-Host "`n  [2/3] Bloqueando Telemetria e Rastreamento da Microsoft..." -ForegroundColor Cyan
    try {
        Write-Host "  -> Aplicando chaves de privacidade no Registro..." -ForegroundColor DarkGray
        $registryPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
        if (-not (Test-Path $registryPath)) { New-Item -Path $registryPath -Force | Out-Null }
        Set-ItemProperty -Path $registryPath -Name "AllowTelemetry" -Value 0 -Force
        
        Write-Host "  -> Desativando serviço de telemetria DiagTrack..." -ForegroundColor DarkGray
        Stop-Service -Name "DiagTrack" -Force -ErrorAction SilentlyContinue
        Set-Service -Name "DiagTrack" -StartupType Disabled -ErrorAction SilentlyContinue
        
        Write-Host "`n  [OK] Telemetria desativada com sucesso." -ForegroundColor Green
    } catch {
        Write-Host "`n  [!] ERRO ao desativar telemetria: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Remover-Bloatware {
    Write-Host "`n  [3/3] Removendo pacotes de bloatware (Apps de fábrica inúteis)..." -ForegroundColor Cyan
    Write-Host "  ( Xbox, Frameworks e Calculadora NÃO serão afetados )" -ForegroundColor DarkGray
    
    $appsLixo = @(
        "*bing*", "*zunevideo*", "*zunemusic*", "*solitairecollection*", 
        "*skypeapp*", "*getstarted*", "*3dbuilder*", "*windowsmaps*", 
        "*officehub*", "*gethelp*", "*feedbackhub*"
    )
    
    $removidos = 0
    foreach ($app in $appsLixo) {
        $pacotes = Get-AppxPackage -Name $app -ErrorAction SilentlyContinue
        if ($pacotes) {
            foreach ($pacote in $pacotes) {
                try {
                    Write-Host "  -> Removendo pacote: $($pacote.Name)..." -ForegroundColor DarkGray
                    Remove-AppxPackage -Package $pacote.PackageFullName -ErrorAction Stop
                    $removidos++
                } catch { 
                    # Ignora se falhar
                }
            }
        }
    }
    Write-Host "`n  [OK] Limpeza concluída. $removidos pacotes nativos inúteis foram desinstalados." -ForegroundColor Green
}

# ═══════════════════════════════════════════
# Menu Interativo
# ═══════════════════════════════════════════

function Show-OptimizerMenu {
    while ($true) {
        Clear-Host
        Write-Host "`n"
        Write-Host "  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkMagenta
        Write-Host "  ║              " -NoNewline -ForegroundColor DarkMagenta
        Write-Host "OTIMIZADOR DE SISTEMA (SEGURO)" -NoNewline -ForegroundColor Magenta
        Write-Host "              ║" -ForegroundColor DarkMagenta
        Write-Host "  ╠══════════════════════════════════════════════════════════╣" -ForegroundColor DarkMagenta
        Write-Host "  ║                                                          ║" -ForegroundColor DarkMagenta
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkMagenta
        Write-Host "[1]" -NoNewline -ForegroundColor Green
        Write-Host " Criar Ponto de Restauração de Segurança           " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkMagenta
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkMagenta
        Write-Host "[2]" -NoNewline -ForegroundColor Green
        Write-Host " Desativar Telemetria (Aumentar Privacidade)       " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkMagenta
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkMagenta
        Write-Host "[3]" -NoNewline -ForegroundColor Green
        Write-Host " Remover Bloatware (Limpar Apps Nativos Inúteis)   " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkMagenta
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkMagenta
        Write-Host "[4]" -NoNewline -ForegroundColor Green
        Write-Host " EXECUTAR TODAS AS OTIMIZAÇÕES ACIMA               " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkMagenta
        Write-Host "  ║                                                          ║" -ForegroundColor DarkMagenta
        Write-Host "  ╠══════════════════════════════════════════════════════════╣" -ForegroundColor DarkMagenta
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkMagenta
        Write-Host "[0]" -NoNewline -ForegroundColor Red
        Write-Host " Voltar ao Menu Principal                          " -NoNewline -ForegroundColor DarkGray
        Write-Host "║" -ForegroundColor DarkMagenta
        Write-Host "  ╚══════════════════════════════════════════════════════════╝" -ForegroundColor DarkMagenta
        Write-Host "`n"
        
        $opt = Read-Host "  > Escolha uma opção de otimização"
        Write-Host "`n"
        
        switch ($opt) {
            '1' { Criar-PontoRestauracao }
            '2' { Desativar-Telemetria }
            '3' { Remover-Bloatware }
            '4' { 
                Write-Host "  [!] Iniciando Otimização Completa do Windows..." -ForegroundColor Yellow
                Criar-PontoRestauracao
                Desativar-Telemetria
                Remover-Bloatware
                Write-Host "`n  [OK] Todas as otimizações foram aplicadas!" -ForegroundColor Green
            }
            '0' { break }
            default { 
                Write-Host "    [!] Opção não reconhecida." -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
        
        if ($opt -ne '0') {
            Write-Host "`n  Pressione ENTER para voltar ao menu de otimização..." -ForegroundColor DarkGray
            Read-Host | Out-Null
        } else {
            break
        }
    }
}

Show-OptimizerMenu