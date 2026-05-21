#Requires -Version 5.1
<#
.SYNOPSIS
    Painel de Reparo e Manutenção do Windows.
.DESCRIPTION
    Executa diagnósticos e correções de integridade do sistema operacional,
    incluindo SFC, DISM, CHKDSK, redefinição de rede e redefinição do Windows Update.
#>

# Check for Administrator privileges
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "`n  [!] ERRO: Este script precisa ser executado como Administrador." -ForegroundColor Red
    Write-Host "      Abra o PowerShell como Administrador e tente novamente." -ForegroundColor Yellow
    Read-Host "`n  Pressione Enter para sair"
    exit
}

# ═══════════════════════════════════════════
# Funções de Reparo
# ═══════════════════════════════════════════

function Invoke-SfcDism {
    Write-Host "`n  [1/2] Executando SFC /scannow (Verificação de Arquivos)..." -ForegroundColor Cyan
    Write-Host "  (Não feche a janela, isso pode demorar alguns minutos)" -ForegroundColor DarkGray
    sfc /scannow
    
    Write-Host "`n  [2/2] Executando DISM RestoreHealth (Correção da Imagem)..." -ForegroundColor Cyan
    Write-Host "  (Não feche a janela, isso pode demorar alguns minutos)" -ForegroundColor DarkGray
    DISM /Online /Cleanup-Image /RestoreHealth
    
    Write-Host "`n  [OK] Reparo de arquivos e imagem finalizado." -ForegroundColor Green
}

function Invoke-ComponentCleanup {
    Write-Host "`n  Executando limpeza da Component Store (DISM StartComponentCleanup)..." -ForegroundColor Cyan
    Write-Host "  (Isso remove versões antigas de atualizações e pode liberar bastante espaço)" -ForegroundColor DarkGray
    DISM /Online /Cleanup-Image /StartComponentCleanup
    Write-Host "`n  [OK] Limpeza da Component Store concluída." -ForegroundColor Green
}

function Invoke-Chkdsk {
    Write-Host "`n  Executando verificação de disco (chkdsk C: /scan)..." -ForegroundColor Cyan
    Write-Host "  (Esta verificação roda de forma online e não exige reinicialização)" -ForegroundColor DarkGray
    chkdsk C: /scan
    Write-Host "`n  [OK] Verificação de disco finalizada." -ForegroundColor Green
}

function Invoke-ResetWindowsUpdate {
    Write-Host "`n  Iniciando redefinição do Windows Update..." -ForegroundColor Cyan
    
    Write-Host "  -> Parando serviço do Windows Update (wuauserv)..." -ForegroundColor DarkGray
    Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
    
    Write-Host "  -> Parando serviço de Transferência Inteligente (BITS)..." -ForegroundColor DarkGray
    Stop-Service -Name bits -Force -ErrorAction SilentlyContinue
    
    $cacheDir = "$env:SystemRoot\SoftwareDistribution\Download"
    if (Test-Path $cacheDir) {
        Write-Host "  -> Limpando cache de download de atualizações..." -ForegroundColor DarkGray
        Remove-Item -Path "$cacheDir\*" -Recurse -Force -ErrorAction SilentlyContinue
    }
    
    Write-Host "  -> Reiniciando serviço do Windows Update..." -ForegroundColor DarkGray
    Start-Service -Name wuauserv -ErrorAction SilentlyContinue
    
    Write-Host "  -> Reiniciando serviço BITS..." -ForegroundColor DarkGray
    Start-Service -Name bits -ErrorAction SilentlyContinue
    
    Write-Host "`n  [OK] Windows Update redefinido com sucesso." -ForegroundColor Green
}

function Invoke-ResetNetwork {
    Write-Host "`n  Iniciando redefinição de rede..." -ForegroundColor Cyan
    
    Write-Host "  -> Limpando cache DNS (ipconfig /flushdns)..." -ForegroundColor DarkGray
    ipconfig /flushdns | Out-Null
    
    Write-Host "  -> Redefinindo Winsock (netsh winsock reset)..." -ForegroundColor DarkGray
    netsh winsock reset | Out-Null
    
    Write-Host "  -> Redefinindo pilha TCP/IP (netsh int ip reset)..." -ForegroundColor DarkGray
    netsh int ip reset | Out-Null
    
    Write-Host "`n  [OK] Rede e DNS redefinidos com sucesso." -ForegroundColor Green
    Write-Host "  Nota: Pode ser necessário reiniciar o computador para aplicar as alterações de rede." -ForegroundColor Yellow
}

# ═══════════════════════════════════════════
# Menu Interativo
# ═══════════════════════════════════════════

function Show-Menu {
    while ($true) {
        Clear-Host
        Write-Host "`n"
        Write-Host "  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkYellow
        Write-Host "  ║                 " -NoNewline -ForegroundColor DarkYellow
        Write-Host "REPARO DO SISTEMA" -NoNewline -ForegroundColor Yellow
        Write-Host "                 ║" -ForegroundColor DarkYellow
        Write-Host "  ╠══════════════════════════════════════════════════════════╣" -ForegroundColor DarkYellow
        Write-Host "  ║                                                          ║" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[1]" -NoNewline -ForegroundColor Green
        Write-Host " Reparo de Arquivos e Imagem (SFC + DISM)          " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[2]" -NoNewline -ForegroundColor Green
        Write-Host " Limpeza do Component Store (WinSxS / DISM)        " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[3]" -NoNewline -ForegroundColor Green
        Write-Host " Escanear Integridade do Disco (chkdsk online)   " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[4]" -NoNewline -ForegroundColor Green
        Write-Host " Restaurar Windows Update (Limpar Cache)           " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[5]" -NoNewline -ForegroundColor Green
        Write-Host " Redefinir Rede e Limpar DNS                       " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[6]" -NoNewline -ForegroundColor Green
        Write-Host " Super Reparo (Executar todos os reparos)          " -NoNewline -ForegroundColor White
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ║                                                          ║" -ForegroundColor DarkYellow
        Write-Host "  ╠══════════════════════════════════════════════════════════╣" -ForegroundColor DarkYellow
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkYellow
        Write-Host "[0]" -NoNewline -ForegroundColor Red
        Write-Host " Voltar ao Menu Principal                          " -NoNewline -ForegroundColor DarkGray
        Write-Host "║" -ForegroundColor DarkYellow
        Write-Host "  ╚══════════════════════════════════════════════════════════╝" -ForegroundColor DarkYellow
        Write-Host "`n"
        
        $opcao = Read-Host "  > Escolha uma opção de reparo"
        Write-Host "`n"

        switch ($opcao) {
            '1' { Invoke-SfcDism }
            '2' { Invoke-ComponentCleanup }
            '3' { Invoke-Chkdsk }
            '4' { Invoke-ResetWindowsUpdate }
            '5' { Invoke-ResetNetwork }
            '6' { 
                Write-Host "  [!] Iniciando Super Reparo. Todos os procedimentos serão executados." -ForegroundColor Yellow
                Invoke-SfcDism
                Invoke-ComponentCleanup
                Invoke-Chkdsk
                Invoke-ResetWindowsUpdate
                Invoke-ResetNetwork
                Write-Host "`n  [OK] Super Reparo concluído!" -ForegroundColor Green
            }
            '0' { break }
            default { 
                Write-Host "    [!] Opção não reconhecida." -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
        
        if ($opcao -ne '0') {
            Write-Host "`n  Pressione ENTER para voltar ao menu de reparos..." -ForegroundColor DarkGray
            Read-Host | Out-Null
        } else {
            break
        }
    }
}

Show-Menu