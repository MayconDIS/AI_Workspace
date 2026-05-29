#Requires -Version 5.1
<#
.SYNOPSIS
    Busca de arquivos duplicados com opções de escaneamento normal (rápido) ou avançado (profundo).
.DESCRIPTION
    Consolida as ferramentas de varredura rápida e profunda de duplicatas, permitindo escolher o escopo interativamente.
#>
param(
    [string]$Path = $null,
    [long]$MinSize = 0,
    [string]$Mode = $null,
    [string]$Language = "pt"
)

# Textos localizados
$TxtTitle = "CAÇAR DUPLICATAS"
$TxtChooseMode = if ($Language -eq "en") { "Choose duplicate search mode:" } else { "Escolha a modalidade de busca:" }
$TxtMode1 = if ($Language -eq "en") { "[1] Fast (Normal)" } else { "[1] Rápido (Normal)" }
$TxtMode1Desc1 = if ($Language -eq "en") { "      - Focuses on user folder: $env:USERPROFILE" } else { "      - Foca na pasta do usuário: $env:USERPROFILE" }
$TxtMode1Desc2 = if ($Language -eq "en") { "      - Filters files larger than 1 KB" } else { "      - Filtra arquivos a partir de 1 KB" }
$TxtMode1Desc3 = if ($Language -eq "en") { "      - Ignores AppData and development folders" } else { "      - Ignora a pasta AppData e pastas de desenvolvimento" }
$TxtMode2 = if ($Language -eq "en") { "[2] Deep (Advanced)" } else { "[2] Profundo (Avançado)" }
$TxtMode2Desc1 = if ($Language -eq "en") { "      - Scans system drive (C:\) or custom path" } else { "      - Varre a unidade do sistema (C:\) ou pasta customizada" }
$TxtMode2Desc2 = if ($Language -eq "en") { "      - Filters files larger than 1 MB" } else { "      - Filtra arquivos a partir de 1 MB" }
$TxtMode2Desc3 = if ($Language -eq "en") { "      - Ignores system folders (Windows, Program Files, etc.)" } else { "      - Ignora pastas de sistema (Windows, Program Files, etc.)" }
$TxtMode2Desc4 = if ($Language -eq "en") { "      - Requires Administrator privileges for full scan" } else { "      - Requer privilégios administrativos para varredura completa" }
$TxtCancel = if ($Language -eq "en") { "[0] Cancel and Go Back" } else { "[0] Cancelar e Voltar" }
$TxtEnterChoice = if ($Language -eq "en") { "Choose an option: " } else { "Escolha uma opção: " }
$TxtInvalid = if ($Language -eq "en") { "[!] Invalid option. Returning..." } else { "[!] Opção inválida. Retornando..." }
$TxtWarningAdmin = if ($Language -eq "en") { "  [!] WARNING: Running without Administrator privileges." } else { "  [!] AVISO: Executando sem privilégios de Administrador." }
$TxtWarningAdminDesc = if ($Language -eq "en") { "      Some protected system folders cannot be scanned.`n" } else { "      Algumas pastas protegidas da raiz não poderão ser escaneadas.`n" }
$TxtInvalidDir = if ($Language -eq "en") { "The path '{0}' is not a valid directory." } else { "O caminho '{0}' não é um diretório válido." }
$TxtScanning = if ($Language -eq "en") { "  Scanning: " } else { "  Escaneando: " }
$TxtFilter = if ($Language -eq "en") { "  Filter: Only files >= {0}`n" } else { "  Filtro: Apenas arquivos >= {0}`n" }
$TxtStep1 = if ($Language -eq "en") { "  [1/3] Listing and filtering files..." } else { "  [1/3] Listando e filtrando arquivos..." }
$TxtStep1Done = if ($Language -eq "en") { "  [1/3] Listing and filtering files... done ({0} found)      " } else { "  [1/3] Listando e filtrando arquivos... feito ({0} encontrados)      " }
$TxtNoFiles = if ($Language -eq "en") { "  [-] No files met the criteria in the specified folder." } else { "  [-] Nenhum arquivo atendeu aos critérios na pasta especificada." }
$TxtStep2 = if ($Language -eq "en") { "  [2/3] Grouping potential duplicates by size..." } else { "  [2/3] Agrupando potenciais duplicatas por tamanho..." }
$TxtNoDups = if ($Language -eq "en") { "  [OK] No duplicates found." } else { "  [OK] Nenhuma duplicata encontrada." }
$TxtStep2Done = if ($Language -eq "en") { "  [2/3] Grouping potential duplicates... done ({0} candidates)" } else { "  [2/3] Agrupando potenciais duplicatas... feito ({0} candidatos)" }
$TxtStep3 = if ($Language -eq "en") { "  [3/3] Calculating hashes (SHA-256) of candidates..." } else { "  [3/3] Calculando hashes (SHA-256) dos candidatos..." }
$TxtCalc = if ($Language -eq "en") { "        Calculating: {0}/{1}..." } else { "        Calculando: {0}/{1}..." }
$TxtCalcDone = if ($Language -eq "en") { "        Calculating: complete!                                       " } else { "        Calculando: concluído!                                       " }
$TxtNoDupsConfirm = if ($Language -eq "en") { "  [OK] No duplicates confirmed via hash." } else { "  [OK] Nenhuma duplicata confirmada via hash." }
$TxtDupsConfirm = if ($Language -eq "en") { "  Confirmed Duplicates:`n" } else { "  Duplicatas Confirmadas:`n" }
$TxtCopies = if ($Language -eq "en") { "-- {0} copies -- " } else { "-- {0} cópias -- " }
$TxtRecoverable = if ($Language -eq "en") { "{0} recoverable" } else { "{0} recuperáveis" }
$TxtSummary = if ($Language -eq "en") { "  Scan Summary:" } else { "  Resumo do Escaneamento:" }
$TxtGroups = if ($Language -eq "en") { "    Duplicate groups:  {0}" } else { "    Grupos de duplicatas:  {0}" }
$TxtDupFilesCount = if ($Language -eq "en") { "    Duplicate files:   {0}" } else { "    Arquivos duplicados:   {0}" }
$TxtSpaceRecover = if ($Language -eq "en") { "    Recoverable space:    " } else { "    Espaço recuperável:    " }
$TxtErr = if ($Language -eq "en") { "  [!] ERROR running duplicate scan: " } else { "  [!] ERRO na execução do escaneamento: " }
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
    Write-Host "$TxtMode1Desc3" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  $TxtMode2" -ForegroundColor Yellow
    Write-Host "$TxtMode2Desc1" -ForegroundColor DarkGray
    Write-Host "$TxtMode2Desc2" -ForegroundColor DarkGray
    Write-Host "$TxtMode2Desc3" -ForegroundColor DarkGray
    Write-Host "$TxtMode2Desc4" -ForegroundColor DarkGray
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

# Configurações com base no modo selecionado
if ($Mode -eq "Rapido") {
    if (-not $Path) { $Path = $env:USERPROFILE }
    if ($MinSize -eq 0) { $MinSize = 1024 }
    $SkipDirs = @('node_modules', '.git', '__pycache__', '.venv', 'venv', 'AppData')
    $ModeDesc = if ($Language -eq "en") { "Local fast scan" } else { "Varredura rápida local" }
} elseif ($Mode -eq "Profundo") {
    if (-not $Path) { $Path = "C:\" }
    if ($MinSize -eq 0) { $MinSize = 1048576 }
    $SkipDirs = @('node_modules', '.git', '__pycache__', '.venv', 'venv', 'Windows', 'Program Files', 'Program Files (x86)', 'ProgramData')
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

    function Get-ShortPath {
        param([string]$FullPath)
        $homeDir = $env:USERPROFILE
        if ($FullPath.StartsWith($homeDir)) {
            return "~" + $FullPath.Substring($homeDir.Length)
        }
        return $FullPath
    }

    Write-Host "$TxtScanning" -NoNewline -ForegroundColor DarkGray
    Write-Host "$Target" -ForegroundColor White
    Write-Host "  ($ModeDesc)" -ForegroundColor Yellow
    Write-Host ($TxtFilter -f (Format-HumanSize $MinSize)) -ForegroundColor DarkGray

    Write-Host "$TxtStep1" -NoNewline -ForegroundColor Cyan

    $allFiles = Get-ChildItem -Path $Target -Recurse -File -Attributes !ReparsePoint -ErrorAction SilentlyContinue |
        Where-Object {
            $dominated = $false
            foreach ($skip in $SkipDirs) {
                if ($_.FullName -match "[\\/]${skip}[\\/]") {
                    $dominated = $true
                    break
                }
            }
            (-not $dominated) -and ($_.Length -ge $MinSize) -and ($_.Name -notlike '.*')
        }

    $totalFiles = @($allFiles).Count
    Write-Host ("`r" + ($TxtStep1Done -f $totalFiles)) -ForegroundColor Green
    Write-Host ""

    if ($totalFiles -eq 0) {
        Write-Host "$TxtNoFiles" -ForegroundColor Yellow
    } else {
        Write-Host "$TxtStep2" -NoNewline -ForegroundColor Cyan
        $sizeGroups = $allFiles | Group-Object -Property Length | Where-Object { $_.Count -gt 1 }
        $candidates = @()
        foreach ($group in $sizeGroups) { $candidates += $group.Group }
        $candidateCount = $candidates.Count

        if ($candidateCount -eq 0) {
            Write-Host ("`r" + $TxtStep2Done -f 0) -ForegroundColor Green
            Write-Host "`n$TxtNoDups" -ForegroundColor Green
        } else {
            Write-Host ("`r" + ($TxtStep2Done -f $candidateCount)) -ForegroundColor Green
            Write-Host ""

            Write-Host "$TxtStep3" -ForegroundColor Cyan
            $hashed = 0
            $hashResults = @()

            foreach ($file in $candidates) {
                $hashed++
                Write-Host ("`r" + ($TxtCalc -f $hashed, $candidateCount)) -NoNewline -ForegroundColor DarkGray
                try {
                    $hash = (Get-FileHash -Path $file.FullName -Algorithm SHA256 -ErrorAction Stop).Hash
                    $hashResults += [PSCustomObject]@{ Hash = $hash; Size = $file.Length; Path = $file.FullName }
                } catch {
                    # Ignorar arquivos sem permissão de leitura
                }
            }
            Write-Host "`r$TxtCalcDone" -ForegroundColor DarkGray
            Write-Host ""

            $dupGroups = $hashResults | Group-Object -Property Hash | Where-Object { $_.Count -gt 1 }

            if ($dupGroups.Count -eq 0) {
                Write-Host "$TxtNoDupsConfirm" -ForegroundColor Green
            } else {
                Write-Host "$TxtDupsConfirm" -ForegroundColor Yellow
                $groupNum = 0; $totalDupFiles = 0; $totalRecoverable = [long]0

                foreach ($group in $dupGroups) {
                    $groupNum++; $copies = $group.Count; $firstSize = $group.Group[0].Size
                    $recoverable = [long]$firstSize * ($copies - 1)
                    $totalRecoverable += $recoverable; $totalDupFiles += $copies

                    Write-Host "  Grupo $groupNum " -NoNewline -ForegroundColor Yellow
                    Write-Host ($TxtCopies -f $copies) -NoNewline -ForegroundColor White
                    Write-Host ($TxtRecoverable -f (Format-HumanSize $recoverable)) -ForegroundColor Red
                    Write-Host "  SHA-256: $($group.Name.Substring(0, 16))..." -ForegroundColor DarkGray

                    foreach ($item in $group.Group) {
                        Write-Host "    $(Get-ShortPath $item.Path)" -ForegroundColor White
                    }
                    Write-Host ""
                }

                Write-Host "  --------------------------------------------------" -ForegroundColor Cyan
                Write-Host "$TxtSummary" -ForegroundColor White
                Write-Host ($TxtGroups -f $groupNum) -ForegroundColor White
                Write-Host ($TxtDupFilesCount -f $totalDupFiles) -ForegroundColor White
                Write-Host "$TxtSpaceRecover" -NoNewline -ForegroundColor White
                Write-Host (Format-HumanSize $totalRecoverable) -ForegroundColor Red
                Write-Host "  --------------------------------------------------" -ForegroundColor Cyan
                Write-Host ""
            }
        }
    }
}
catch {
    Write-Host "`n$TxtErr $_" -ForegroundColor Red
}

Write-Host "`n$TxtPressEnter" -ForegroundColor DarkGray
Read-Host | Out-Null
