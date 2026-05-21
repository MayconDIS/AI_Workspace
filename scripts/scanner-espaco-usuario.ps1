#Requires -Version 5.1
<#
.SYNOPSIS
    Escaneia a pasta do usuário para identificar os maiores arquivos e pastas.
.DESCRIPTION
    Realiza uma varredura rápida na pasta do usuário (padrão %USERPROFILE%),
    listando as maiores pastas e os maiores arquivos (limite de profundidade 4).
#>
param(
    [string]$Path = $env:USERPROFILE,
    [int]$Count = 20
)

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                ESCANEAR ESPAÇO NO USUÁRIO                ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

try {
    $Target = (Resolve-Path -Path $Path -ErrorAction SilentlyContinue).Path
    if (-not $Target -or -not (Test-Path -Path $Target -PathType Container)) {
        throw "O caminho '$Path' não é um diretório válido."
    }

    function Format-HumanSize {
        param([long]$Bytes)
        if ($Bytes -ge 1GB) { return "{0:N1} GB" -f ($Bytes / 1GB) }
        elseif ($Bytes -ge 1MB) { return "{0:N1} MB" -f ($Bytes / 1MB) }
        elseif ($Bytes -ge 1KB) { return "{0:N0} KB" -f ($Bytes / 1KB) }
        else { return "$Bytes B" }
    }

    function Write-ColoredSize {
        param([string]$SizeStr, [long]$Bytes)
        if ($Bytes -ge 5GB) { Write-Host $SizeStr.PadLeft(10) -NoNewline -ForegroundColor Red }
        elseif ($Bytes -ge 1GB) { Write-Host $SizeStr.PadLeft(10) -NoNewline -ForegroundColor Yellow }
        else { Write-Host $SizeStr.PadLeft(10) -NoNewline -ForegroundColor White }
    }

    function Get-ShortPath {
        param([string]$FullPath)
        $homeDir = $env:USERPROFILE
        if ($FullPath.StartsWith($homeDir)) {
            return "~" + $FullPath.Substring($homeDir.Length)
        }
        return $FullPath
    }

    # Resumo visual do disco no topo
    $driveLetter = (Split-Path -Path $Target -Qualifier).TrimEnd(':')
    $driveInfo = Get-PSDrive -Name $driveLetter -ErrorAction SilentlyContinue
    if ($driveInfo) {
        $usedBytes = $driveInfo.Used
        $freeBytes = $driveInfo.Free
        $totalBytes = $usedBytes + $freeBytes
        if ($totalBytes -gt 0) {
            $pct = [math]::Round(($usedBytes / $totalBytes) * 100)
            
            # Barra de progresso do disco
            $filled = [math]::Min(10, [math]::Max(0, [math]::Round($pct / 10)))
            $empty = 10 - $filled
            $bar = ("█" * $filled) + ("░" * $empty)
            $barColor = if ($pct -ge 90) { "Red" } elseif ($pct -ge 75) { "Yellow" } else { "Green" }

            Write-Host "  Uso do Disco ($($driveLetter):): [" -NoNewline -ForegroundColor White
            Write-Host "$bar" -NoNewline -ForegroundColor $barColor
            Write-Host "] " -NoNewline -ForegroundColor White
            Write-Host "$pct% " -NoNewline -ForegroundColor $barColor
            Write-Host "($(Format-HumanSize $usedBytes) usados de $(Format-HumanSize $totalBytes) total)" -ForegroundColor DarkGray
            Write-Host ""
        }
    }

    Write-Host "  Escaneando: " -NoNewline -ForegroundColor DarkGray
    Write-Host "$Target" -ForegroundColor White
    Write-Host "  (Varredura local rápida)" -ForegroundColor DarkGray
    Write-Host ""

    # 1. Maiores pastas
    Write-Host "  [1/2] Calculando tamanho das subpastas (Top $Count):" -ForegroundColor Cyan
    Write-Host "        (Isso pode demorar um momento)" -ForegroundColor DarkGray
    Write-Host ""

    $topDirs = Get-ChildItem -Path $Target -Directory -ErrorAction SilentlyContinue |
        ForEach-Object {
            $dirSize = (Get-ChildItem -Path $_.FullName -Recurse -File -ErrorAction SilentlyContinue |
                Measure-Object -Property Length -Sum).Sum
            if ($null -eq $dirSize) { $dirSize = 0 }
            [PSCustomObject]@{
                Path = $_.FullName
                Size = [long]$dirSize
            }
        } |
        Sort-Object -Property Size -Descending |
        Select-Object -First $Count

    if ($topDirs) {
        foreach ($dir in $topDirs) {
            if ($dir.Size -eq 0) { continue }
            Write-Host "  " -NoNewline
            Write-ColoredSize -SizeStr (Format-HumanSize $dir.Size) -Bytes $dir.Size
            Write-Host "  $(Get-ShortPath $dir.Path)" -ForegroundColor White
        }
    } else {
        Write-Host "        [-] Nenhuma subpasta encontrada." -ForegroundColor DarkGray
    }
    Write-Host ""

    # 2. Maiores arquivos (limite depth 4)
    Write-Host "  [2/2] Buscando maiores arquivos (Top $Count, Profundidade máx 4):" -ForegroundColor Cyan
    Write-Host ""

    $topFiles = Get-ChildItem -Path $Target -Recurse -File -Depth 4 -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notlike '.*' } |
        Sort-Object -Property Length -Descending |
        Select-Object -First $Count

    if ($topFiles) {
        foreach ($file in $topFiles) {
            Write-Host "  " -NoNewline
            Write-ColoredSize -SizeStr (Format-HumanSize $file.Length) -Bytes $file.Length
            Write-Host "  $(Get-ShortPath $file.FullName)" -ForegroundColor White
        }
    } else {
        Write-Host "        [-] Nenhum arquivo encontrado." -ForegroundColor DarkGray
    }
    Write-Host ""
    
    Write-Host "  [OK] Escaneamento concluído." -ForegroundColor Green
}
catch {
    Write-Host "`n  [!] ERRO ao executar varredura: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null