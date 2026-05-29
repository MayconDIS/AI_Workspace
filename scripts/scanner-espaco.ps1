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
    [string]$Mode = $null,
    [string]$Language = "pt"
)

# Textos localizados
$TxtTitle = "ESCANEAR ESPAÇO"
$TxtChooseMode = if ($Language -eq "en") { "Choose scanning mode:" } else { "Escolha a modalidade de escaneamento:" }
$TxtMode1 = if ($Language -eq "en") { "[1] Fast (Normal)" } else { "[1] Rápido (Normal)" }
$TxtMode1Desc1 = if ($Language -eq "en") { "      - Focuses on user folder: $env:USERPROFILE" } else { "      - Foca na pasta do usuário: $env:USERPROFILE" }
$TxtMode1Desc2 = if ($Language -eq "en") { "      - Limits file search to a depth of 4 levels" } else { "      - Limita a busca de arquivos a uma profundidade de 4 níveis" }
$TxtMode2 = if ($Language -eq "en") { "[2] Deep (Advanced)" } else { "[2] Profundo (Avançado)" }
$TxtMode2Desc1 = if ($Language -eq "en") { "      - Scans system drive (C:\) or custom path" } else { "      - Varre a unidade do sistema (C:\) ou pasta customizada" }
$TxtMode2Desc2 = if ($Language -eq "en") { "      - Performs full recursive file scan" } else { "      - Realiza varredura recursiva completa de arquivos" }
$TxtMode2Desc3 = if ($Language -eq "en") { "      - Requires Administrator privileges for full scan" } else { "      - Requer privilégios administrativos para varredura completa" }
$TxtCancel = if ($Language -eq "en") { "[0] Cancel and Go Back" } else { "[0] Cancelar e Voltar" }
$TxtEnterChoice = if ($Language -eq "en") { "Choose an option: " } else { "Escolha uma opção: " }
$TxtInvalid = if ($Language -eq "en") { "[!] Invalid option. Returning..." } else { "[!] Opção inválida. Retornando..." }
$TxtWarningAdmin = if ($Language -eq "en") { "  [!] WARNING: Running without Administrator privileges." } else { "  [!] AVISO: Executando sem privilégios de Administrador." }
$TxtWarningAdminDesc = if ($Language -eq "en") { "      Protected system files and folders will not be accounted.`n" } else { "      Arquivos e pastas de sistema protegidos não serão contabilizados.`n" }
$TxtInvalidDir = if ($Language -eq "en") { "The path '{0}' is not a valid directory." } else { "O caminho '{0}' não é um diretório válido." }
$TxtDiskUsage = if ($Language -eq "en") { "  Disk Usage ({0}:): [" } else { "  Uso do Disco ({0}:): [" }
$TxtUsedOf = if ($Language -eq "en") { "({0} used of {1} total)" } else { "({0} usados de {1} total)" }
$TxtScanning = if ($Language -eq "en") { "  Scanning: " } else { "  Escaneando: " }
$TxtStep1 = if ($Language -eq "en") { "  [1/2] Calculating size of subfolders (Top {0}):" } else { "  [1/2] Calculando tamanho das subpastas (Top {0}):" }
$TxtStep1Desc = if ($Language -eq "en") { "        (This may take a moment)" } else { "        (Isso pode demorar um momento)" }
$TxtNoDirs = if ($Language -eq "en") { "        [-] No subfolders found." } else { "        [-] Nenhuma subpasta encontrada." }
$TxtStep2Fast = if ($Language -eq "en") { "  [2/2] Searching largest files (Top {0}, Max depth 4):" } else { "  [2/2] Buscando maiores arquivos (Top {0}, Profundidade máx 4):" }
$TxtStep2Deep = if ($Language -eq "en") { "  [2/2] Searching largest files recursively (Top {0}):" } else { "  [2/2] Buscando os maiores arquivos recursivamente (Top {0}):" }
$TxtStep2DeepDesc = if ($Language -eq "en") { "        (Scanning deep files on disk)" } else { "        (Varrendo arquivos profundos no disco)" }
$TxtNoFiles = if ($Language -eq "en") { "        [-] No files found." } else { "        [-] Nenhum arquivo encontrado." }
$TxtDone = if ($Language -eq "en") { "  [OK] Space scan completed." } else { "  [OK] Escaneamento concluído." }
$TxtErr = if ($Language -eq "en") { "  [!] ERROR executing space scan: " } else { "  [!] ERRO ao executar varredura: " }
$TxtPressEnter = if ($Language -eq "en") { "  Press ENTER to exit..." } else { "  Pressione ENTER para sair..." }

Clear-Host
Write-Host "`n  ┌────────────────────────────────────────────────────────┐" -ForegroundColor Cyan
$titleText = $TxtTitle
$paddingLeft = [Math]::Floor((56 - $titleText.Length) / 2)
$paddingRight = 56 - $titleText.Length - $paddingLeft
Write-Host "  │" -NoNewline -ForegroundColor Cyan
Write-Host (" " * $paddingLeft) -NoNewline
Write-Host $titleText -NoNewline -ForegroundColor Cyan
Write-Host (" " * $paddingRight) -NoNewline
Write-Host "│" -ForegroundColor Cyan
Write-Host "  └────────────────────────────────────────────────────────┘`n" -ForegroundColor Cyan

if ($null -eq $Mode) {
    Write-Host "  $TxtChooseMode" -ForegroundColor White
    Write-Host ""
    Write-Host "  $TxtMode1" -ForegroundColor Green
    Write-Host "$TxtMode1Desc1" -ForegroundColor DarkGray
    Write-Host "$TxtMode1Desc2" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  $TxtMode2" -ForegroundColor Yellow
    Write-Host "$TxtMode2Desc1" -ForegroundColor DarkGray
    Write-Host "$TxtMode2Desc2" -ForegroundColor DarkGray
    Write-Host "$TxtMode2Desc3" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  $TxtCancel" -ForegroundColor Red
    Write-Host ""
    Write-Host "  » " -NoNewline -ForegroundColor Cyan
    Write-Host "$TxtEnterChoice" -NoNewline -ForegroundColor White
    $choice = Read-Host
    
    switch ($choice) {
        '1' { $Mode = "Rapido" }
        '2' { $Mode = "Profundo" }
        '0' { return }
        default {
            Write-Host "`n  $TxtInvalid" -ForegroundColor Red
            Start-Sleep -Seconds 1
            return
        }
    }
}

if ($Mode -eq "Rapido") {
    if (-not $Path) { $Path = $env:USERPROFILE }
    $ModeDesc = if ($Language -eq "en") { "Local fast scan" } else { "Varredura local rápida" }
} elseif ($Mode -eq "Profundo") {
    if (-not $Path) { $Path = "C:\" }
    $ModeDesc = if ($Language -eq "en") { "Deep scan on root" } else { "Varredura profunda na raiz" }
    
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "  $TxtWarningAdmin" -ForegroundColor Yellow
        Write-Host "$TxtWarningAdminDesc" -ForegroundColor DarkGray
    }
}

try {
    $Target = (Resolve-Path -Path $Path -ErrorAction SilentlyContinue).Path
    if (-not $Target -or -not (Test-Path -Path $Target -PathType Container)) {
        throw ($TxtInvalidDir -f $Path)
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

            Write-Host ($TxtDiskUsage -f $driveLetter) -NoNewline -ForegroundColor White
            Write-Host "$bar" -NoNewline -ForegroundColor $barColor
            Write-Host "] " -NoNewline -ForegroundColor White
            Write-Host "$pct% " -NoNewline -ForegroundColor $barColor
            Write-Host ($TxtUsedOf -f (Format-HumanSize $usedBytes), (Format-HumanSize $totalBytes)) -ForegroundColor DarkGray
            Write-Host ""
        }
    }

    Write-Host "$TxtScanning" -NoNewline -ForegroundColor DarkGray
    Write-Host "$Target" -ForegroundColor White
    Write-Host "  ($ModeDesc)" -ForegroundColor Yellow
    Write-Host ""

    # 1. Maiores pastas
    Write-Host ($TxtStep1 -f $Count) -ForegroundColor Cyan
    Write-Host "$TxtStep1Desc" -ForegroundColor DarkGray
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
        Write-Host "$TxtNoDirs" -ForegroundColor DarkGray
    }
    Write-Host ""

    # 2. Maiores arquivos (rápido usa depth 4, profundo usa total recursivo)
    if ($Mode -eq "Rapido") {
        Write-Host ($TxtStep2Fast -f $Count) -ForegroundColor Cyan
        Write-Host ""
        $topFiles = Get-ChildItem -Path $Target -Recurse -File -Depth 4 -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notlike '.*' } |
            Sort-Object -Property Length -Descending |
            Select-Object -First $Count
    } else {
        Write-Host ($TxtStep2Deep -f $Count) -ForegroundColor Cyan
        Write-Host "$TxtStep2DeepDesc" -ForegroundColor DarkGray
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
        Write-Host "$TxtNoFiles" -ForegroundColor DarkGray
    }
    Write-Host ""
    
    Write-Host "$TxtDone" -ForegroundColor Green
}
catch {
    Write-Host "`n$TxtErr $_" -ForegroundColor Red
}

Write-Host "`n$TxtPressEnter" -ForegroundColor DarkGray
Read-Host | Out-Null
