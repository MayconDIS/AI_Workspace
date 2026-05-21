#Requires -Version 5.1
<#
.SYNOPSIS
    Auditoria de Boot - AI WORKSPACE.
.DESCRIPTION
    Lista os programas e comandos configurados para inicializar junto com o Windows.
#>

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                    AUDITORIA DE BOOT                     ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

if (-not $isAdmin) {
    Write-Host "  [!] AVISO: Executando sem privilégios de Administrador." -ForegroundColor Yellow
    Write-Host "      Alguns itens de inicialização de sistema podem não ser listados.`n" -ForegroundColor DarkGray
}

try {
    Write-Host "  Buscando itens de inicialização do Windows...`n" -ForegroundColor Cyan
    $startupItems = Get-CimInstance Win32_StartupCommand -ErrorAction Stop | Select-Object Name, Command, Location
    
    if ($startupItems) {
        $startupItems | Format-Table -AutoSize
    } else {
        Write-Host "  [-] Nenhum item de inicialização encontrado." -ForegroundColor Yellow
    }
    Write-Host "`n  [OK] Auditoria concluída com sucesso." -ForegroundColor Green
}
catch {
    Write-Host "`n  [!] ERRO ao listar itens de inicialização: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null