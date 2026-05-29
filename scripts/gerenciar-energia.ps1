#Requires -Version 5.1
<#
.SYNOPSIS
    Gerencia os planos de energia do Windows.
.DESCRIPTION
    Lista os planos de energia existentes usando powercfg, destaca o plano
    atualmente ativo e permite ao usuário mudar de plano de forma rápida e segura.
#>
param(
    [string]$Language = "pt"
)

# Textos localizados
$TxtTitle = "GERENCIADOR DE PLANOS DE ENERGIA"
$TxtActive = if ($Language -eq "en") { "{0} (Active)" } else { "{0} (Ativo)" }
$TxtEnterChoice = if ($Language -eq "en") { "Choose the desired power plan: " } else { "Escolha o plano de energia desejado: " }
$TxtChanging = if ($Language -eq "en") { "  Changing power plan to: {0}..." } else { "  Alterando plano para: {0}..." }
$TxtSuccess = if ($Language -eq "en") { "  [OK] Power plan changed successfully!" } else { "  [OK] Plano de energia alterado com sucesso!" }
$TxtErr = if ($Language -eq "en") { "  [!] ERROR: Could not change power plan: {0}" } else { "  [!] ERRO: Não foi possível alterar o plano: {0}" }
$TxtInvalid = if ($Language -eq "en") { "    [!] Invalid option." } else { "    [!] Opção inválida." }

function Get-PowerPlans {
    $output = powercfg /list
    $plans = @()
    foreach ($line in $output) {
        if ($line -match 'GUID.*?([0-9a-fA-F-]{36})\s*(?:\(([^)]+)\))?\s*(\*)?') {
            $guid = $Matches[1]
            $name = $Matches[2]
            if ($name -and $name.Trim() -ne "") {
                $isActive = if ($Matches[3]) { $true } else { $false }
                $plans += [PSCustomObject]@{
                    GUID = $guid
                    Name = $name.Trim()
                    IsActive = $isActive
                }
            }
        }
    }
    return $plans
}

function Show-EnergyMenu {
    while ($true) {
        Clear-Host
        Write-Host "`n"
        Write-Host "  ┌────────────────────────────────────────────────────────┐" -ForegroundColor Cyan
        
        # Linha de Título Centrada Dinamicamente
        $titleText = "GERENCIADOR DE PLANOS DE ENERGIA"
        $paddingLeft = [Math]::Floor((56 - $titleText.Length) / 2)
        $paddingRight = 56 - $titleText.Length - $paddingLeft
        Write-Host "  │" -NoNewline -ForegroundColor Cyan
        Write-Host (" " * $paddingLeft) -NoNewline
        Write-Host $titleText -NoNewline -ForegroundColor Cyan
        Write-Host (" " * $paddingRight) -NoNewline
        Write-Host "│" -ForegroundColor Cyan
        
        Write-Host "  ├────────────────────────────────────────────────────────┤" -ForegroundColor Cyan
        Write-Host ("  │" + (" " * 56) + "│") -ForegroundColor Cyan

        $plans = Get-PowerPlans
        $idx = 1
        foreach ($plan in $plans) {
            $textColor = "White"
            if ($plan.IsActive) {
                $textColor = "Green"
            }
            
            $optionStr = "[$idx] "
            $nameStr = $plan.Name
            if ($plan.IsActive) {
                $nameStr = $TxtActive -f $nameStr
            }
            
            $leftBorder = "  │    "
            $rightBorder = "│"
            $padding = 52 - $optionStr.Length - $nameStr.Length
            if ($padding -lt 0) { $padding = 0 }
            
            Write-Host $leftBorder -NoNewline -ForegroundColor Cyan
            Write-Host $optionStr -NoNewline -ForegroundColor Green
            Write-Host $nameStr -NoNewline -ForegroundColor $textColor
            Write-Host (" " * $padding) -NoNewline
            Write-Host $rightBorder -ForegroundColor Cyan
            
            $idx++
        }

        Write-Host ("  │" + (" " * 56) + "│") -ForegroundColor Cyan
        Write-Host "  ├────────────────────────────────────────────────────────┤" -ForegroundColor Cyan
        
        # Linha de Saída/Voltar Centrada Dinamicamente
        $backText = if ($Language -eq "en") { " Go Back to Main Menu" } else { " Voltar ao Menu Principal" }
        $paddingBack = 49 - $backText.Length
        if ($paddingBack -lt 0) { $paddingBack = 0 }
        
        Write-Host "  │    " -NoNewline -ForegroundColor Cyan
        Write-Host "[0]" -NoNewline -ForegroundColor Red
        Write-Host $backText -NoNewline -ForegroundColor DarkGray
        Write-Host (" " * $paddingBack) -NoNewline
        Write-Host "│" -ForegroundColor Cyan
        
        Write-Host "  └────────────────────────────────────────────────────────┘" -ForegroundColor Cyan
        Write-Host "`n"

        Write-Host "  » " -NoNewline -ForegroundColor Cyan
        Write-Host $TxtEnterChoice -NoNewline -ForegroundColor White
        $opt = Read-Host
        Write-Host "`n"

        if ($opt -eq "0") {
            break
        }

        if ($opt -match '^\d+$') {
            $num = [int]$opt
            if ($num -ge 1 -and $num -le $plans.Count) {
                $selectedPlan = $plans[$num - 1]
                Write-Host ($TxtChanging -f $selectedPlan.Name) -ForegroundColor Cyan
                try {
                    powercfg /setactive $selectedPlan.GUID
                    Write-Host $TxtSuccess -ForegroundColor Green
                } catch {
                    Write-Host ($TxtErr -f $_) -ForegroundColor Red
                }
                Start-Sleep -Seconds 1.5
            } else {
                Write-Host $TxtInvalid -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        } else {
            Write-Host $TxtInvalid -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
}

Show-EnergyMenu
