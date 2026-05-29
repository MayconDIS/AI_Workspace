#Requires -Version 5.1
<#
.SYNOPSIS
    Escaneia o disco para identificar os maiores arquivos e pastas.
.DESCRIPTION
    Consolida as ferramentas de varredura rápida e profunda de espaço, permitindo escolher o escopo interativamente.
#>
param(
    [string]$Path = $null,
    [int]$Count = 20,
    [string]$Mode = $null
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                   ESCANEAR ESPAÇO                        ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

if ($null -eq $Mode) {
    Write-Host "  Escolha a modalidade de escaneamento:" -ForegroundColor White
    Write-Host ""
    Write-Host "  [1] Rápido (Normal)" -ForegroundColor Green
    Write-Host "      - Foca na pasta do usuário: $env:USERPROFILE" -ForegroundColor DarkGray
    Write-Host "      - Limita a busca de arquivos a uma profundidade de 4 níveis" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  [2] Profundo (Avançado)" -ForegroundColor Yellow
    Write-Host "      - Varre a unidade do sistema (C:\) ou pasta customizada" -ForegroundColor DarkGray
    Write-Host "      - Realiza varredura recursiva completa de arquivos" -ForegroundColor DarkGray
    Write-Host "      - Requer privilégios administrativos para varredura completa" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  [0] Cancelar e Voltar" -ForegroundColor Red
    Write-Host ""
    Write-Host "  » " -NoNewline -ForegroundColor Cyan
    Write-Host "Escolha uma opção: " -NoNewline -ForegroundColor White
    $choice = Read-Host
    
    switch ($choice) {
        '1' { $Mode = "Rapido" }
        '2' { $Mode = "Profundo" }
        '0' { return }
        default {
            Write-Host "`n  [!] Opção inválida. Retornando..." -ForegroundColor Red
            Start-Sleep -Seconds 1
            return
        }
    }
}

if ($Mode -eq "Rapido") {
    if (-not $Path) { $Path = $env:USERPROFILE }
    $ModeDesc = "Varredura local rápida"
} elseif ($Mode -eq "Profundo") {
    if (-not $Path) { $Path = "C:\" }
    $ModeDesc = "Varredura profunda na raiz"
    
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "  [!] AVISO: Executando sem privilégios de Administrador." -ForegroundColor Yellow
        Write-Host "      Arquivos e pastas de sistema protegidos não serão contabilizados.`n" -ForegroundColor DarkGray
    }
}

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
    Write-Host "  ($ModeDesc)" -ForegroundColor Yellow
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

    # 2. Maiores arquivos (rápido usa depth 4, profundo usa total recursivo)
    if ($Mode -eq "Rapido") {
        Write-Host "  [2/2] Buscando maiores arquivos (Top $Count, Profundidade máx 4):" -ForegroundColor Cyan
        Write-Host ""
        $topFiles = Get-ChildItem -Path $Target -Recurse -File -Depth 4 -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notlike '.*' } |
            Sort-Object -Property Length -Descending |
            Select-Object -First $Count
    } else {
        Write-Host "  [2/2] Buscando os maiores arquivos recursivamente (Top $Count):" -ForegroundColor Cyan
        Write-Host "        (Varrendo arquivos profundos no disco)" -ForegroundColor DarkGray
        Write-Host ""
        $topFiles = Get-ChildItem -Path $Target -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notlike '.*' } |
            Sort-Object -Property Length -Descending |
            Select-Object -First $Count
    }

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
