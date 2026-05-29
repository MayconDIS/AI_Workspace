#Requires -Version 5.1
<#
.SYNOPSIS
    Painel Central - AI WORKSPACE.
.DESCRIPTION
    Menu principal interativo para acessar de forma simplificada as ferramentas
    de automação, diagnóstico e manutenção do notebook.
#>

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Write-MenuLine ($num, $text, $numColor = "Green", $textColor = "White") {
    $width = 56
    $numStr = if ($num.Length -eq 1) { "  [$num]  " } else { "  [$num] " }
    $leftBorder = "  │"
    $rightBorder = "│"
    
    $padding = $width - $numStr.Length - $text.Length
    if ($padding -lt 0) { $padding = 0 }
    
    Write-Host $leftBorder -NoNewline -ForegroundColor DarkCyan
    Write-Host $numStr -NoNewline -ForegroundColor $numColor
    Write-Host $text -NoNewline -ForegroundColor $textColor
    Write-Host (" " * $padding) -NoNewline
    Write-Host $rightBorder -ForegroundColor DarkCyan
}

function Write-BoxText ($text, $color = "Yellow", $align = "left") {
    $width = 56
    $leftBorder = "  │"
    $rightBorder = "│"
    
    if ($text -eq "") {
        Write-Host $leftBorder -NoNewline -ForegroundColor DarkCyan
        Write-Host (" " * $width) -NoNewline
        Write-Host $rightBorder -ForegroundColor DarkCyan
        return
    }
    
    if ($align -eq "center") {
        $paddingLeft = [Math]::Floor(($width - $text.Length) / 2)
        $paddingRight = $width - $text.Length - $paddingLeft
        if ($paddingLeft -lt 0) { $paddingLeft = 0 }
        if ($paddingRight -lt 0) { $paddingRight = 0 }
        
        Write-Host $leftBorder -NoNewline -ForegroundColor DarkCyan
        Write-Host (" " * $paddingLeft) -NoNewline
        Write-Host $text -NoNewline -ForegroundColor $color
        Write-Host (" " * $paddingRight) -NoNewline
        Write-Host $rightBorder -ForegroundColor DarkCyan
    } else {
        $indent = "    "
        $padding = $width - $indent.Length - $text.Length
        if ($padding -lt 0) { $padding = 0 }
        
        Write-Host $leftBorder -NoNewline -ForegroundColor DarkCyan
        Write-Host $indent -NoNewline
        Write-Host $text -NoNewline -ForegroundColor $color
        Write-Host (" " * $padding) -NoNewline
        Write-Host $rightBorder -ForegroundColor DarkCyan
    }
}

function Write-BoxDivider ($title = $null, $titleColor = "Yellow") {
    $width = 56
    $leftBorder = "  ├"
    $rightBorder = "┤"
    
    if ($null -eq $title) {
        Write-Host ($leftBorder + ("─" * $width) + $rightBorder) -ForegroundColor DarkCyan
    } else {
        $titleStr = "$title "
        $leftDashes = "──"
        $rightDashesCount = 52 - $title.Length
        if ($rightDashesCount -lt 0) { $rightDashesCount = 0 }
        
        Write-Host $leftBorder -NoNewline -ForegroundColor DarkCyan
        Write-Host $leftDashes -NoNewline -ForegroundColor DarkCyan
        Write-Host " $titleStr" -NoNewline -ForegroundColor $titleColor
        Write-Host ("─" * $rightDashesCount) -NoNewline -ForegroundColor DarkCyan
        Write-Host $rightBorder -ForegroundColor DarkCyan
    }
}

function Write-BoxHeader ($title, $subtitle = $null) {
    $width = 56
    $topBorder = "  ╭" + ("─" * $width) + "╮"
    Write-Host $topBorder -ForegroundColor DarkCyan
    Write-BoxText $title -color "Cyan" -align "center"
    if ($null -ne $subtitle) {
        Write-BoxText $subtitle -color "DarkGray" -align "center"
    }
}

function Write-BoxFooter {
    $width = 56
    $bottomBorder = "  ╰" + ("─" * $width) + "╯"
    Write-Host $bottomBorder -ForegroundColor DarkCyan
}

function Show-Menu {
    while ($true) {
        Clear-Host
        Write-Host "`n"
        Write-BoxHeader "AI - WORKSPACE" "Painel Central de Automação & Diagnóstico"
        Write-BoxDivider
        Write-BoxText ""
        Write-BoxDivider "📊 DIAGNÓSTICO & MONITORAMENTO" "Yellow"
        Write-MenuLine "1" "Auditoria de Boot (Iniciando Apps)"
        Write-MenuLine "2" "Diagnóstico de Rede (Ping/Portas)"
        Write-MenuLine "3" "Escanear Redes Wi-Fi (Canal Ideal)"
        Write-MenuLine "4" "Monitor de Hardware (CPU/RAM)"
        Write-BoxText ""
        Write-BoxDivider "🧹 LIMPEZA & ESPAÇO DE DISCO" "Yellow"
        Write-MenuLine "5" "Caçar Arquivos Duplicados"
        Write-MenuLine "6" "Escanear Espaço Ocupado"
        Write-MenuLine "7" "Limpar Arquivos Temporários (Prefetch/Temp)"
        Write-MenuLine "8" "Organizar pasta de Downloads"
        Write-BoxText ""
        Write-BoxDivider "⚙️ MANUTENÇÃO & OTIMIZAÇÃO" "Yellow"
        Write-MenuLine "9" "Gerenciar Layout de Telas (Workspace)"
        Write-MenuLine "10" "Otimizador de Sistema (Seguro)"
        Write-MenuLine "11" "Reparo do Sistema (SFC/DISM)"
        Write-MenuLine "12" "Gerenciar Planos de Energia"
        Write-BoxText ""
        Write-BoxDivider
        Write-MenuLine "0" "Sair do Painel" "Red" "DarkGray"
        Write-BoxFooter
        Write-Host ""
        
        Write-Host "  » " -NoNewline -ForegroundColor Cyan
        Write-Host "Digite a opção desejada: " -NoNewline -ForegroundColor White
        $opcao = Read-Host
        Write-Host "`n"

        switch ($opcao) {
            '1' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\auditoria-boot.ps1" }
            '2' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\diagnostico-rede.ps1" }
            '3' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\scanner-wifi.ps1" }
            '4' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\monitor-hardware.ps1" }
            '5' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\cacar-duplicatas.ps1" }
            '6' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\scanner-espaco.ps1" }
            '7' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\limpar-temporarios.ps1" }
            '8' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\organizar-downloads.ps1" -Path "$env:USERPROFILE\Downloads" }
            '9' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\setup-workspace.ps1" }
            '10' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\otimizador-windows.ps1" }
            '11' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\reparar-sistema.ps1" }
            '12' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\gerenciar-energia.ps1" }
            '0' { break }
            default { 
                Write-Host "    [!] Comando não reconhecido." -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
        
        if ($opcao -ne '0') {
            Write-Host "`n  Pressione ENTER para voltar ao menu principal..." -ForegroundColor DarkGray
            Read-Host | Out-Null
        } else {
            Clear-Host
            exit
        }
    }
}

Show-Menu