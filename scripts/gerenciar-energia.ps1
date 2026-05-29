#Requires -Version 5.1
<#
.SYNOPSIS
    Gerencia os planos de energia do Windows.
.DESCRIPTION
    Lista os planos de energia existentes usando powercfg, destaca o plano
    atualmente ativo e permite ao usuário mudar de plano de forma rápida e segura.
#>

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Get-PowerPlans {
    $output = powercfg /list
    $plans = @()
    foreach ($line in $output) {
        if ($line -match 'GUID.*?([0-9a-fA-F-]{36})\s*(?:\(([^)]+)\))?\s*(\*)?') {
            $guid = $Matches[1]
            $name = if ($Matches[2]) { $Matches[2].Trim() } else { "Sem Nome" }
            $isActive = if ($Matches[3]) { $true } else { $false }
            $plans += [PSCustomObject]@{
                GUID = $guid
                Name = $name
                IsActive = $isActive
            }
        }
    }
    return $plans
}

function Show-EnergyMenu {
    while ($true) {
        Clear-Host
        Write-Host "`n"
        Write-Host "  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
        Write-Host "  ║              " -NoNewline -ForegroundColor DarkCyan
        Write-Host "GERENCIADOR DE PLANOS DE ENERGIA" -NoNewline -ForegroundColor Cyan
        Write-Host "            ║" -ForegroundColor DarkCyan
        Write-Host "  ╠══════════════════════════════════════════════════════════╣" -ForegroundColor DarkCyan
        Write-Host "  ║                                                          ║" -ForegroundColor DarkCyan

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
                $nameStr = "$nameStr (Ativo)"
            }
            
            $leftBorder = "  ║    "
            $rightBorder = "║"
            $padding = 52 - $optionStr.Length - $nameStr.Length
            if ($padding -lt 0) { $padding = 0 }
            
            Write-Host $leftBorder -NoNewline -ForegroundColor DarkCyan
            Write-Host $optionStr -NoNewline -ForegroundColor Green
            Write-Host $nameStr -NoNewline -ForegroundColor $textColor
            Write-Host (" " * $padding) -NoNewline
            Write-Host $rightBorder -ForegroundColor DarkCyan
            
            $idx++
        }

        Write-Host "  ║                                                          ║" -ForegroundColor DarkCyan
        Write-Host "  ╠══════════════════════════════════════════════════════════╣" -ForegroundColor DarkCyan
        Write-Host "  ║    " -NoNewline -ForegroundColor DarkCyan
        Write-Host "[0]" -NoNewline -ForegroundColor Red
        Write-Host " Voltar ao Menu Principal                          " -NoNewline -ForegroundColor DarkGray
        Write-Host "║" -ForegroundColor DarkCyan
        Write-Host "  ╚══════════════════════════════════════════════════════════╝" -ForegroundColor DarkCyan
        Write-Host "`n"

        Write-Host "  » " -NoNewline -ForegroundColor Cyan
        Write-Host "Escolha o plano de energia desejado: " -NoNewline -ForegroundColor White
        $opt = Read-Host
        Write-Host "`n"

        if ($opt -eq "0") {
            break
        }

        if ($opt -match '^\d+$') {
            $num = [int]$opt
            if ($num -ge 1 -and $num -le $plans.Count) {
                $selectedPlan = $plans[$num - 1]
                Write-Host "  Alterando plano para: $($selectedPlan.Name)..." -ForegroundColor Cyan
                try {
                    powercfg /setactive $selectedPlan.GUID
                    Write-Host "  [OK] Plano de energia alterado com sucesso!" -ForegroundColor Green
                } catch {
                    Write-Host "  [!] ERRO: Não foi possível alterar o plano: $_" -ForegroundColor Red
                }
                Start-Sleep -Seconds 1.5
            } else {
                Write-Host "    [!] Opção inválida." -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        } else {
            Write-Host "    [!] Opção inválida." -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
}

Show-EnergyMenu
