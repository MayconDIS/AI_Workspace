#Requires -Version 5.1
<#
.SYNOPSIS
    Busca de arquivos duplicados na raiz do sistema (C:\).
.DESCRIPTION
    Varre recursivamente o diretório raiz para identificar arquivos duplicados com base no hash SHA-256.
    Por padrão, ignora pastas do sistema como Windows e diretórios comuns de desenvolvimento.
#>
param(
    [string]$Path = "C:\",
    [long]$MinSize = 1048576 # 1MB mínimo na raiz para evitar lentidão
)

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                 CAÇAR DUPLICATAS NA RAIZ                 ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

if (-not $isAdmin) {
    Write-Host "  [!] AVISO: Executando sem privilégios de Administrador." -ForegroundColor Yellow
    Write-Host "      Algumas pastas protegidas da raiz não poderão ser escaneadas.`n" -ForegroundColor DarkGray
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

    function Get-ShortPath {
        param([string]$FullPath)
        $homeDir = $env:USERPROFILE
        if ($FullPath.StartsWith($homeDir)) {
            return "~" + $FullPath.Substring($homeDir.Length)
        }
        return $FullPath
    }

    $SkipDirs = @('node_modules', '.git', '__pycache__', '.venv', 'venv', 'Windows', 'Program Files', 'Program Files (x86)', 'ProgramData')

    Write-Host "  Escaneando: " -NoNewline -ForegroundColor DarkGray
    Write-Host "$Target" -ForegroundColor White
    Write-Host "  (Varredura profunda: isso pode levar bastante tempo...)" -ForegroundColor Yellow
    Write-Host "  Filtro: Apenas arquivos >= $(Format-HumanSize $MinSize)`n" -ForegroundColor DarkGray

    Write-Host "  [1/3] Listando e filtrando arquivos..." -NoNewline -ForegroundColor Cyan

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
    Write-Host "`r  [1/3] Listando e filtrando arquivos... feito ($totalFiles encontrados)      " -ForegroundColor Green
    Write-Host ""

    if ($totalFiles -eq 0) {
        Write-Host "  [-] Nenhum arquivo atendeu aos critérios na pasta especificada." -ForegroundColor Yellow
    } else {
        Write-Host "  [2/3] Agrupando potenciais duplicatas por tamanho..." -NoNewline -ForegroundColor Cyan
        $sizeGroups = $allFiles | Group-Object -Property Length | Where-Object { $_.Count -gt 1 }
        $candidates = @()
        foreach ($group in $sizeGroups) { $candidates += $group.Group }
        $candidateCount = $candidates.Count

        if ($candidateCount -eq 0) {
            Write-Host "`r  [2/3] Agrupando potenciais duplicatas por tamanho... feito (Nenhuma duplicata)  " -ForegroundColor Green
            Write-Host "`n  [OK] Nenhuma duplicata encontrada." -ForegroundColor Green
        } else {
            Write-Host "`r  [2/3] Agrupando potenciais duplicatas por tamanho... feito ($candidateCount candidatos)" -ForegroundColor Green
            Write-Host ""

            Write-Host "  [3/3] Calculando hashes (SHA-256) dos candidatos..." -ForegroundColor Cyan
            $hashed = 0
            $hashResults = @()

            foreach ($file in $candidates) {
                $hashed++
                Write-Host "`r        Calculando: $hashed/$candidateCount..." -NoNewline -ForegroundColor DarkGray
                try {
                    $hash = (Get-FileHash -Path $file.FullName -Algorithm SHA256 -ErrorAction Stop).Hash
                    $hashResults += [PSCustomObject]@{ Hash = $hash; Size = $file.Length; Path = $file.FullName }
                } catch {
                    # Ignorar arquivos sem permissão de leitura
                }
            }
            Write-Host "`r        Calculando: concluído!                                       " -ForegroundColor DarkGray
            Write-Host ""

            $dupGroups = $hashResults | Group-Object -Property Hash | Where-Object { $_.Count -gt 1 }

            if ($dupGroups.Count -eq 0) {
                Write-Host "  [OK] Nenhuma duplicata confirmada via hash." -ForegroundColor Green
            } else {
                Write-Host "  Duplicatas Confirmadas:`n" -ForegroundColor Yellow
                $groupNum = 0; $totalDupFiles = 0; $totalRecoverable = [long]0

                foreach ($group in $dupGroups) {
                    $groupNum++; $copies = $group.Count; $firstSize = $group.Group[0].Size
                    $recoverable = [long]$firstSize * ($copies - 1)
                    $totalRecoverable += $recoverable; $totalDupFiles += $copies

                    Write-Host "  Grupo $groupNum " -NoNewline -ForegroundColor Yellow
                    Write-Host "-- $copies cópias -- " -NoNewline -ForegroundColor White
                    Write-Host "$(Format-HumanSize $recoverable) recuperáveis" -ForegroundColor Red
                    Write-Host "  SHA-256: $($group.Name.Substring(0, 16))..." -ForegroundColor DarkGray

                    foreach ($item in $group.Group) {
                        Write-Host "    $(Get-ShortPath $item.Path)" -ForegroundColor White
                    }
                    Write-Host ""
                }

                Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
                Write-Host "  Resumo do Escaneamento:" -ForegroundColor White
                Write-Host "    Grupos de duplicatas:  $groupNum" -ForegroundColor White
                Write-Host "    Arquivos duplicados:   $totalDupFiles" -ForegroundColor White
                Write-Host "    Espaço recuperável:    " -NoNewline -ForegroundColor White
                Write-Host "$(Format-HumanSize $totalRecoverable)" -ForegroundColor Red
                Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
                Write-Host ""
            }
        }
    }
}
catch {
    Write-Host "`n  [!] ERRO na execução do escaneamento: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null