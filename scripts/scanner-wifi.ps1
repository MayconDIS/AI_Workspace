#Requires -Version 5.1
<#
.SYNOPSIS
    Escaneia redes Wi-Fi e sugere o melhor canal.
.DESCRIPTION
    Usa 'netsh wlan show networks mode=bssid' para listar redes visíveis,
    constrói mapa de congestionamento por canal, e recomenda o canal
    menos congestionado para melhorar o sinal.
#>

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                   ESCANEAR REDES WI-FI                   ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

try {
    Write-Host "  Iniciando varredura das redes sem fio locais..." -ForegroundColor Cyan
    Write-Host ""

    function Get-SignalBar {
        param([int]$Count)
        $filled = [math]::Min($Count, 8)
        $empty = 8 - $filled
        return ("█" * $filled) + ("░" * $empty)
    }

    # Detectar rede atual
    $currentSSID = ""
    $currentChannel = ""

    $interfaceOutput = netsh wlan show interfaces 2>$null
    if ($interfaceOutput) {
        foreach ($line in $interfaceOutput) {
            if ($line -match '^\s*SSID\s*:\s*(.+)$') {
                $currentSSID = $Matches[1].Trim()
            }
            if ($line -match '^\s*Canal\s*:\s*(\d+)' -or $line -match '^\s*Channel\s*:\s*(\d+)') {
                $currentChannel = $Matches[1].Trim()
            }
        }
    }

    # Scan de redes
    $networkOutput = netsh wlan show networks mode=bssid 2>$null
    if (-not $networkOutput) {
        throw "Nenhum adaptador Wi-Fi ativo ou nenhuma rede Wi-Fi encontrada. Certifique-se de que o Wi-Fi está ligado."
    }

    $networks = @()
    $currentNet = @{ SSID = ""; Channel = 0 }

    foreach ($line in $networkOutput) {
        # SSID (pular BSSID)
        if ($line -match '^\s*SSID\s+\d*\s*:\s*(.*)$' -and $line -notmatch 'BSSID') {
            $ssid = $Matches[1].Trim()
            if ($ssid -ne "") {
                $currentNet = @{ SSID = $ssid; Channel = 0 }
            }
        }
        # Canal (pt-BR: "Canal", en: "Channel")
        if ($line -match '^\s*(Canal|Channel)\s*:\s*(\d+)') {
            $ch = [int]$Matches[2]
            if ($currentNet.SSID -ne "" -and $ch -gt 0) {
                $networks += [PSCustomObject]@{
                    SSID    = $currentNet.SSID
                    Channel = $ch
                }
            }
        }
    }

    if ($networks.Count -eq 0) {
        throw "Não foi possível analisar as redes vizinhas. Tente novamente."
    }

    # 1. Canais 2.4 GHz
    Write-Host "  Redes Detectadas (Frequência 2.4 GHz):" -ForegroundColor White
    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
    $header = "   {0,-6} {1,-6} {2,-10} {3}" -f "Canal", "Redes", "Sinal", "Nomes das Redes"
    Write-Host $header -ForegroundColor White
    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan

    $best24Ch = ""
    $best24Count = 999
    $channels24 = 1..13

    foreach ($ch in $channels24) {
        $chNetworks = $networks | Where-Object { $_.Channel -eq $ch }
        $count = @($chNetworks).Count
        $names = ($chNetworks | Select-Object -ExpandProperty SSID -Unique) -join ", "

        # Rastrear melhor canal não-sobreposto clássico (1, 6 ou 11)
        if ($ch -in @(1, 6, 11)) {
            if ($count -lt $best24Count) {
                $best24Count = $count
                $best24Ch = $ch
            }
        }

        # Pular canais vazios que não são 1, 6 ou 11
        if ($count -eq 0 -and $ch -notin @(1, 6, 11)) {
            continue
        }

        $bar = Get-SignalBar -Count $count
        $chStr = "$ch".PadLeft(5)
        $countStr = "$count"
        
        Write-Host "   $chStr    $countStr       " -NoNewline -ForegroundColor DarkGray
        
        if ($count -ge 5) {
            Write-Host "$bar  " -NoNewline -ForegroundColor Red
            Write-Host "$names" -ForegroundColor Red
        }
        elseif ($count -ge 3) {
            Write-Host "$bar  " -NoNewline -ForegroundColor Yellow
            Write-Host "$names" -ForegroundColor Yellow
        }
        elseif ($count -eq 0) {
            Write-Host "$bar  " -NoNewline -ForegroundColor Green
            Write-Host "(vazio)" -ForegroundColor DarkGray
        }
        else {
            Write-Host "$bar  " -NoNewline -ForegroundColor Green
            Write-Host "$names" -ForegroundColor White
        }
    }
    Write-Host ""

    # 2. Canais 5 GHz
    $channels5 = @(36, 40, 44, 48, 52, 56, 60, 64, 149, 153, 157, 161, 165)
    $has5GHz = $false
    $best5Ch = ""
    $best5Count = 999

    foreach ($ch in $channels5) {
        $count = @($networks | Where-Object { $_.Channel -eq $ch }).Count
        if ($count -gt 0) { $has5GHz = $true }
    }

    if ($has5GHz) {
        Write-Host "  Redes Detectadas (Frequência 5 GHz):" -ForegroundColor White
        Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
        Write-Host $header -ForegroundColor White
        Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan

        foreach ($ch in $channels5) {
            $chNetworks = $networks | Where-Object { $_.Channel -eq $ch }
            $count = @($chNetworks).Count
            $names = ($chNetworks | Select-Object -ExpandProperty SSID -Unique) -join ", "

            if ($count -eq 0) {
                if ($best5Ch -eq "") {
                    $best5Ch = $ch
                    $best5Count = 0
                }
                continue
            }

            if ($count -lt $best5Count) {
                $best5Count = $count
                $best5Ch = $ch
            }

            $bar = Get-SignalBar -Count $count
            $chStr = "$ch".PadLeft(5)
            $countStr = "$count"

            Write-Host "   $chStr    $countStr       " -NoNewline -ForegroundColor DarkGray
            Write-Host "$bar  " -NoNewline -ForegroundColor Green
            Write-Host "$names" -ForegroundColor White
        }
        Write-Host ""
    }

    # Diagnóstico e Recomendação
    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
    Write-Host "  Diagnóstico e Análise do Sinal:" -ForegroundColor White
    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
    
    if ($currentSSID) {
        Write-Host "    Sua Rede Wi-Fi: " -NoNewline -ForegroundColor White
        Write-Host "$currentSSID" -ForegroundColor Green
    } else {
        Write-Host "    Sua Rede Wi-Fi: " -NoNewline -ForegroundColor White
        Write-Host "(não conectada/detectada)" -ForegroundColor DarkGray
    }

    if ($currentChannel) {
        $currentCount = @($networks | Where-Object { $_.Channel -eq [int]$currentChannel }).Count
        Write-Host "    Canal Atual:    " -NoNewline -ForegroundColor White
        if ($currentCount -ge 5) {
            Write-Host "$currentChannel (Altamente Congestionado: $currentCount redes)" -ForegroundColor Red
        }
        elseif ($currentCount -ge 3) {
            Write-Host "$currentChannel (Congestionamento Moderado: $currentCount redes)" -ForegroundColor Yellow
        }
        else {
            Write-Host "$currentChannel (Canal Limpo: $currentCount redes)" -ForegroundColor Green
        }
    }
    Write-Host ""

    Write-Host "    Recomendação de Canal Ideal:" -ForegroundColor White
    if ($best24Ch) {
        Write-Host "    -> Frequência 2.4 GHz: Canal " -NoNewline -ForegroundColor DarkGray
        if ($best24Count -eq 0) {
            Write-Host "$best24Ch" -NoNewline -ForegroundColor Green
            Write-Host " (Livre de interferências)" -ForegroundColor Green
        } else {
            Write-Host "$best24Ch" -NoNewline -ForegroundColor Green
            Write-Host " (Apenas $best24Count redes concorrentes)" -ForegroundColor Green
        }
    }
    if ($best5Ch) {
        Write-Host "    -> Frequência 5.0 GHz: Canal " -NoNewline -ForegroundColor DarkGray
        if ($best5Count -eq 0) {
            Write-Host "$best5Ch" -NoNewline -ForegroundColor Green
            Write-Host " (Livre de interferências)" -ForegroundColor Green
        } else {
            Write-Host "$best5Ch" -NoNewline -ForegroundColor Green
            Write-Host " (Apenas $best5Count redes concorrentes)" -ForegroundColor Green
        }
    }
    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
    Write-Host ""
    Write-Host "  Dica: Acesse o painel do seu roteador (ex: 192.168.1.1 ou 192.168.0.1)" -ForegroundColor DarkGray
    Write-Host "        e altere a seleção de canal manual nas configurações Wi-Fi." -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  [OK] Varredura Wi-Fi finalizada." -ForegroundColor Green
}
catch {
    Write-Host "`n  [!] ERRO na varredura Wi-Fi: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null
