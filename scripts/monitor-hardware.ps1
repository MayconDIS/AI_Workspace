#Requires -Version 5.1
<#
.SYNOPSIS
    Monitor de Hardware em tempo real.
.DESCRIPTION
    Exibe ciclicamente o consumo de CPU e RAM (independente de idioma)
    e lista os processos ativos mais pesados. Pressione Ctrl+C para sair.
#>

$host.UI.RawUI.WindowTitle = "Monitor de Hardware"

function Get-ProgressBar {
    param([double]$Percent)
    $filled = [math]::Min(10, [math]::Max(0, [math]::Round($Percent / 10)))
    $empty = 10 - $filled
    return ("█" * $filled) + ("░" * $empty)
}

function Format-HumanSize {
    param([long]$KB)
    $Bytes = $KB * 1024
    if ($Bytes -ge 1GB) { return "{0:N1} GB" -f ($Bytes / 1GB) }
    elseif ($Bytes -ge 1MB) { return "{0:N1} MB" -f ($Bytes / 1MB) }
    else { return "$KB KB" }
}

try {
    while ($true) {
        Clear-Host
        Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
        Write-Host "  ║                   MONITOR DE HARDWARE                    ║" -ForegroundColor Cyan
        Write-Host "  ╚══════════════════════════════════════════════════════════╝" -ForegroundColor DarkCyan
        Write-Host "  Pressione CTRL+C para voltar ao menu principal.`n" -ForegroundColor DarkGray

        # Obter dados de CPU via WMI/CIM (independente de idioma)
        $cpuData = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue
        $cpuPercent = if ($cpuData) { $cpuData.PercentProcessorTime } else { 0 }

        # Obter dados de RAM via WMI/CIM
        $osData = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        if ($osData) {
            $totalRamKB = $osData.TotalVisibleMemorySize
            $freeRamKB = $osData.FreePhysicalMemory
            $usedRamKB = $totalRamKB - $freeRamKB
            $ramPercent = ($usedRamKB / $totalRamKB) * 100
        } else {
            $totalRamKB = 1
            $usedRamKB = 0
            $ramPercent = 0
        }

        # Progress Bars
        $cpuBar = Get-ProgressBar -Percent $cpuPercent
        $ramBar = Get-ProgressBar -Percent $ramPercent

        # Colorir baseado no uso
        $cpuColor = if ($cpuPercent -ge 85) { "Red" } elseif ($cpuPercent -ge 60) { "Yellow" } else { "Green" }
        $ramColor = if ($ramPercent -ge 85) { "Red" } elseif ($ramPercent -ge 60) { "Yellow" } else { "Green" }

        # Imprimir estatísticas
        Write-Host "  CPU: [" -NoNewline -ForegroundColor White
        Write-Host "$cpuBar" -NoNewline -ForegroundColor $cpuColor
        Write-Host "] " -NoNewline -ForegroundColor White
        Write-Host "$([math]::Round($cpuPercent,1))%".PadRight(7) -ForegroundColor $cpuColor
        
        Write-Host " | " -NoNewline -ForegroundColor DarkGray
        
        Write-Host "RAM: [" -NoNewline -ForegroundColor White
        Write-Host "$ramBar" -NoNewline -ForegroundColor $ramColor
        Write-Host "] " -NoNewline -ForegroundColor White
        Write-Host "$([math]::Round($ramPercent,1))%".PadRight(7) -ForegroundColor $ramColor
        Write-Host ""
        
        Write-Host "  Uso de RAM: $(Format-HumanSize $usedRamKB) / $(Format-HumanSize $totalRamKB)" -ForegroundColor DarkGray
        Write-Host ""

        # Obter top 5 processos por consumo de tempo de CPU
        Write-Host "  Top 5 Processos ativos (tempo de CPU acumulado):" -ForegroundColor White
        Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
        
        $topProcess = Get-Process -ErrorAction SilentlyContinue | 
            Where-Object { $_.CPU -ne $null } | 
            Sort-Object CPU -Descending | 
            Select-Object -First 5
            
        if ($topProcess) {
            foreach ($p in $topProcess) {
                $cpuTimeStr = if ($p.CPU -ge 60) {
                    "{0:N1} min" -f ($p.CPU / 60)
                } else {
                    "{0:N1} s" -f $p.CPU
                }
                
                # Formatar nome do processo com padding
                $pName = if ($p.ProcessName.Length -gt 25) { $p.ProcessName.Substring(0, 22) + "..." } else { $p.ProcessName }
                $pNameFormatted = $pName.PadRight(25)
                $pidFormatted = "[$($p.Id)]".PadRight(8)
                
                Write-Host "  " -NoNewline
                Write-Host $pNameFormatted -NoNewline -ForegroundColor White
                Write-Host $pidFormatted -NoNewline -ForegroundColor DarkGray
                Write-Host $cpuTimeStr -ForegroundColor Yellow
            }
        } else {
            Write-Host "  Não foi possível ler dados de processos." -ForegroundColor Yellow
        }
        
        Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
        
        Start-Sleep -Seconds 2
    }
}
catch {
    Write-Host "`n  [!] Ocorreu um erro no monitoramento: $_" -ForegroundColor Red
    Write-Host "  Pressione ENTER para sair..." -ForegroundColor DarkGray
    Read-Host | Out-Null
}