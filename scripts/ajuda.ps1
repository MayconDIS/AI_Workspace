#Requires -Version 5.1
<#
.SYNOPSIS
    Painel Central - AI WORKSPACE.
.DESCRIPTION
    Menu principal interativo para acessar de forma simplificada as ferramentas
    de automação, diagnóstico e manutenção do notebook.
#>

param(
    [string]$Language = "pt"
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Textos localizados
$TextTitle = "AI - WORKSPACE"
$TextSubtitle = if ($Language -eq "en") { "Automation & Diagnostics Central Panel" } else { "Painel Central de Automação & Diagnóstico" }
$CatDiag = if ($Language -eq "en") { "DIAGNOSTICS & MONITORING" } else { "DIAGNÓSTICO & MONITORAMENTO" }
$CatClean = if ($Language -eq "en") { "CLEANUP & DISK SPACE" } else { "LIMPEZA & ESPAÇO DE DISCO" }
$CatMaint = if ($Language -eq "en") { "MAINTENANCE & OPTIMIZATION" } else { "MANUTENÇÃO & OTIMIZAÇÃO" }

$Opt1 = if ($Language -eq "en") { "Boot Audit (Startup Apps)" } else { "Auditoria de Boot (Iniciando Apps)" }
$Opt2 = if ($Language -eq "en") { "Network Diagnostics (Ping/Ports)" } else { "Diagnóstico de Rede (Ping/Portas)" }
$Opt3 = if ($Language -eq "en") { "Scan Wi-Fi Networks (Ideal Channel)" } else { "Escanear Redes Wi-Fi (Canal Ideal)" }
$Opt4 = if ($Language -eq "en") { "Hardware Monitor (CPU/RAM)" } else { "Monitor de Hardware (CPU/RAM)" }

$Opt5 = if ($Language -eq "en") { "Find Duplicate Files" } else { "Caçar Arquivos Duplicados" }
$Opt6 = if ($Language -eq "en") { "Scan Used Space" } else { "Escanear Espaço Ocupado" }
$Opt7 = if ($Language -eq "en") { "Clean Temporary Files (Prefetch/Temp)" } else { "Limpar Arquivos Temporários (Prefetch/Temp)" }
$Opt8 = if ($Language -eq "en") { "Organize Downloads Folder" } else { "Organizar pasta de Downloads" }

$Opt9 = if ($Language -eq "en") { "Manage Screen Layouts (Workspace)" } else { "Gerenciar Layout de Telas (Workspace)" }
$Opt10 = if ($Language -eq "en") { "System Optimizer (Safe)" } else { "Otimizador de Sistema (Seguro)" }
$Opt11 = if ($Language -eq "en") { "System Repair (SFC/DISM)" } else { "Reparo do Sistema (SFC/DISM)" }
$Opt12 = if ($Language -eq "en") { "Manage Power Plans" } else { "Gerenciar Planos de Energia" }
$Opt13 = if ($Language -eq "en") { "Eject External Storage (SSD/USB)" } else { "Ejetar Armazenamento Externo (SSD/USB)" }

$Opt0 = if ($Language -eq "en") { "Exit Panel" } else { "Sair do Painel" }

$PromptChoice = if ($Language -eq "en") { "Enter your choice: " } else { "Digite a opção desejada: " }
$ErrInvalid = if ($Language -eq "en") { "    [!] Command not recognized." } else { "    [!] Comando não reconhecido." }
$PromptBack = if ($Language -eq "en") { "  Press ENTER to return to the main menu..." } else { "  Pressione ENTER para voltar ao menu principal..." }

function Write-MenuLine ($num, $text, $numColor = "Green", $textColor = "White") {
    $width = 56
    $numStr = if ($num.Length -eq 1) { "  [$num]  " } else { "  [$num] " }
    $leftBorder = "  │"
    $rightBorder = "│"
    
    $padding = $width - $numStr.Length - $text.Length
    if ($padding -lt 0) { $padding = 0 }
    
    Write-Host $leftBorder -NoNewline -ForegroundColor Cyan
    Write-Host $numStr -NoNewline -ForegroundColor $numColor
    Write-Host $text -NoNewline -ForegroundColor $textColor
    Write-Host (" " * $padding) -NoNewline
    Write-Host $rightBorder -ForegroundColor Cyan
}

function Write-BoxText ($text, $color = "Yellow", $align = "left") {
    $width = 56
    $leftBorder = "  │"
    $rightBorder = "│"
    
    if ($text -eq "") {
        Write-Host $leftBorder -NoNewline -ForegroundColor Cyan
        Write-Host (" " * $width) -NoNewline
        Write-Host $rightBorder -ForegroundColor Cyan
        return
    }
    
    if ($align -eq "center") {
        $paddingLeft = [Math]::Floor(($width - $text.Length) / 2)
        $paddingRight = $width - $text.Length - $paddingLeft
        if ($paddingLeft -lt 0) { $paddingLeft = 0 }
        if ($paddingRight -lt 0) { $paddingRight = 0 }
        
        Write-Host $leftBorder -NoNewline -ForegroundColor Cyan
        Write-Host (" " * $paddingLeft) -NoNewline
        Write-Host $text -NoNewline -ForegroundColor $color
        Write-Host (" " * $paddingRight) -NoNewline
        Write-Host $rightBorder -ForegroundColor Cyan
    } else {
        $indent = "    "
        $padding = $width - $indent.Length - $text.Length
        if ($padding -lt 0) { $padding = 0 }
        
        Write-Host $leftBorder -NoNewline -ForegroundColor Cyan
        Write-Host $indent -NoNewline
        Write-Host $text -NoNewline -ForegroundColor $color
        Write-Host (" " * $padding) -NoNewline
        Write-Host $rightBorder -ForegroundColor Cyan
    }
}

function Write-BoxDivider ($title = $null, $titleColor = "Yellow") {
    $width = 56
    $leftBorder = "  ├"
    $rightBorder = "┤"
    
    if ($null -eq $title) {
        Write-Host ($leftBorder + ("─" * $width) + $rightBorder) -ForegroundColor Cyan
    } else {
        $titleStr = "$title "
        $leftDashes = "──"
        $rightDashesCount = 52 - $title.Length
        if ($rightDashesCount -lt 0) { $rightDashesCount = 0 }
        
        Write-Host $leftBorder -NoNewline -ForegroundColor Cyan
        Write-Host $leftDashes -NoNewline -ForegroundColor Cyan
        Write-Host " $titleStr" -NoNewline -ForegroundColor $titleColor
        Write-Host ("─" * $rightDashesCount) -NoNewline -ForegroundColor Cyan
        Write-Host $rightBorder -ForegroundColor Cyan
    }
}

function Write-BoxHeader ($title, $subtitle = $null) {
    $width = 56
    $topBorder = "  ┌" + ("─" * $width) + "┐"
    Write-Host $topBorder -ForegroundColor Cyan
    Write-BoxText $title -color "Cyan" -align "center"
    if ($null -ne $subtitle) {
        Write-BoxText $subtitle -color "DarkGray" -align "center"
    }
}

function Write-BoxFooter {
    $width = 56
    $bottomBorder = "  └" + ("─" * $width) + "┘"
    Write-Host $bottomBorder -ForegroundColor Cyan
}

function Show-Menu {
    while ($true) {
        Clear-Host
        Write-Host "`n"
        Write-BoxHeader $TextTitle $TextSubtitle
        Write-BoxDivider
        Write-BoxText ""
        Write-BoxDivider $CatDiag "Yellow"
        Write-MenuLine "1" $Opt1
        Write-MenuLine "2" $Opt2
        Write-MenuLine "3" $Opt3
        Write-MenuLine "4" $Opt4
        Write-BoxText ""
        Write-BoxDivider $CatClean "Yellow"
        Write-MenuLine "5" $Opt5
        Write-MenuLine "6" $Opt6
        Write-MenuLine "7" $Opt7
        Write-MenuLine "8" $Opt8
        Write-BoxText ""
        Write-BoxDivider $CatMaint "Yellow"
        Write-MenuLine "9" $Opt9
        Write-MenuLine "10" $Opt10
        Write-MenuLine "11" $Opt11
        Write-MenuLine "12" $Opt12
        Write-MenuLine "13" $Opt13
        Write-BoxText ""
        Write-BoxDivider
        Write-MenuLine "0" $Opt0 "Red" "DarkGray"
        Write-BoxFooter
        Write-Host ""
        
        Write-Host "  » " -NoNewline -ForegroundColor Cyan
        Write-Host $PromptChoice -NoNewline -ForegroundColor White
        $opcao = Read-Host
        Write-Host "`n"

        switch ($opcao) {
            '1' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\auditoria-boot.ps1" }
            '2' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\diagnostico-rede.ps1" }
            '3' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\scanner-wifi.ps1" }
            '4' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\monitor-hardware.ps1" }
            '5' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\cacar-duplicatas.ps1" -Language $Language }
            '6' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\scanner-espaco.ps1" -Language $Language }
            '7' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\limpar-temporarios.ps1" }
            '8' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\organizar-downloads.ps1" -Path "$env:USERPROFILE\Downloads" }
            '9' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\setup-workspace.ps1" }
            '10' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\otimizador-windows.ps1" }
            '11' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\reparar-sistema.ps1" }
            '12' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\gerenciar-energia.ps1" -Language $Language }
            '13' { powershell -NoLogo -ExecutionPolicy Bypass -File "$PSScriptRoot\eject_drive.ps1" }
            '0' { break }
            default { 
                Write-Host $ErrInvalid -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
        
        if ($opcao -ne '0') {
            Write-Host "`n$PromptBack" -ForegroundColor DarkGray
            Read-Host | Out-Null
        } else {
            Clear-Host
            exit
        }
    }
}

Show-Menu