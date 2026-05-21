#Requires -Version 5.1
<#
.SYNOPSIS
    Organiza arquivos por tipo de extensão em subdiretórios.
.DESCRIPTION
    Move arquivos da raiz da pasta alvo para subpastas categorizadas:
    Imagens, Documentos, Vídeos, Áudio, Instaladores, Compactados, Código, Outros.
    Conflitos de nome são resolvidos com sufixo (1), (2), etc.
.PARAMETER Path
    Caminho da pasta a organizar. Padrão: diretório atual.
#>
param(
    [string]$Path = "."
)

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                   ORGANIZAR DOWNLOADS                    ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

try {
    # Resolver caminho
    $Target = (Resolve-Path -Path $Path -ErrorAction SilentlyContinue).Path
    if (-not $Target -or -not (Test-Path -Path $Target -PathType Container)) {
        throw "O caminho '$Path' não é um diretório válido."
    }

    # Mapeamento de extensões para categorias
    $CategoryMap = @{
        # Imagens
        'jpg' = 'Imagens'; 'jpeg' = 'Imagens'; 'png' = 'Imagens'; 'gif' = 'Imagens'
        'bmp' = 'Imagens'; 'svg' = 'Imagens'; 'webp' = 'Imagens'; 'ico' = 'Imagens'
        'tiff' = 'Imagens'; 'heic' = 'Imagens'; 'heif' = 'Imagens'; 'raw' = 'Imagens'
        'cr2' = 'Imagens'; 'nef' = 'Imagens'; 'avif' = 'Imagens'
        # Documentos
        'pdf' = 'Documentos'; 'doc' = 'Documentos'; 'docx' = 'Documentos'
        'xls' = 'Documentos'; 'xlsx' = 'Documentos'; 'ppt' = 'Documentos'
        'pptx' = 'Documentos'; 'odt' = 'Documentos'; 'ods' = 'Documentos'
        'odp' = 'Documentos'; 'rtf' = 'Documentos'; 'tex' = 'Documentos'
        'pages' = 'Documentos'; 'numbers' = 'Documentos'; 'key' = 'Documentos'
        'epub' = 'Documentos'
        # Vídeos
        'mp4' = 'Vídeos'; 'mov' = 'Vídeos'; 'avi' = 'Vídeos'; 'mkv' = 'Vídeos'
        'wmv' = 'Vídeos'; 'flv' = 'Vídeos'; 'webm' = 'Vídeos'; 'm4v' = 'Vídeos'
        'mpg' = 'Vídeos'; 'mpeg' = 'Vídeos'; 'ts' = 'Vídeos'
        # Áudio
        'mp3' = 'Áudio'; 'wav' = 'Áudio'; 'flac' = 'Áudio'; 'aac' = 'Áudio'
        'ogg' = 'Áudio'; 'wma' = 'Áudio'; 'm4a' = 'Áudio'; 'opus' = 'Áudio'
        'aiff' = 'Áudio'; 'alac' = 'Áudio'
        # Instaladores
        'dmg' = 'Instaladores'; 'pkg' = 'Instaladores'; 'exe' = 'Instaladores'
        'msi' = 'Instaladores'; 'deb' = 'Instaladores'; 'rpm' = 'Instaladores'
        'appimage' = 'Instaladores'; 'snap' = 'Instaladores'; 'flatpak' = 'Instaladores'
        # Compactados
        'zip' = 'Compactados'; 'rar' = 'Compactados'; '7z' = 'Compactados'
        'tar' = 'Compactados'; 'gz' = 'Compactados'; 'bz2' = 'Compactados'
        'xz' = 'Compactados'; 'tgz' = 'Compactados'; 'zst' = 'Compactados'
        # Código
        'py' = 'Código'; 'js' = 'Código'; 'html' = 'Código'; 'css' = 'Código'
        'sh' = 'Código'; 'json' = 'Código'; 'xml' = 'Código'; 'yaml' = 'Código'
        'yml' = 'Código'; 'md' = 'Código'; 'csv' = 'Código'; 'sql' = 'Código'
        'rb' = 'Código'; 'go' = 'Código'; 'rs' = 'Código'; 'java' = 'Código'
        'c' = 'Código'; 'cpp' = 'Código'; 'h' = 'Código'; 'swift' = 'Código'
        'kt' = 'Código'; 'lua' = 'Código'; 'r' = 'Código'; 'ps1' = 'Código'
    }

    Write-Host "  Escaneando: " -NoNewline -ForegroundColor DarkGray
    Write-Host "$Target" -ForegroundColor White
    Write-Host ""

    $Moved = 0
    $Failed = 0
    $Counts = @{}

    $Files = Get-ChildItem -Path $Target -File -ErrorAction SilentlyContinue |
        Where-Object { -not $_.Name.StartsWith('.') }

    foreach ($file in $Files) {
        $ext = $file.Extension.TrimStart('.').ToLower()

        # Sem extensão
        if ([string]::IsNullOrEmpty($ext)) {
            $category = 'Outros'
        }
        elseif ($CategoryMap.ContainsKey($ext)) {
            $category = $CategoryMap[$ext]
        }
        else {
            $category = 'Outros'
        }

        # Criar pasta destino
        $destDir = Join-Path -Path $Target -ChildPath $category
        if (-not (Test-Path -Path $destDir)) {
            New-Item -Path $destDir -ItemType Directory -Force | Out-Null
        }

        # Resolver conflito de nomes
        $destFile = Join-Path -Path $destDir -ChildPath $file.Name
        if (Test-Path -Path $destFile) {
            $baseName = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
            $extension = $file.Extension
            $n = 1
            do {
                $newName = "${baseName} (${n})${extension}"
                $destFile = Join-Path -Path $destDir -ChildPath $newName
                $n++
            } while (Test-Path -Path $destFile)
        }

        # Suporte a caminhos longos (>240 chars)
        $srcLong = if ($file.FullName.Length -gt 240) { "\\?\$($file.FullName)" } else { $file.FullName }
        $dstLong = if ($destFile.Length -gt 240) { "\\?\$destFile" } else { $destFile }

        try {
            Move-Item -LiteralPath $srcLong -Destination $dstLong -Force -ErrorAction Stop
            Write-Host "    -> " -NoNewline -ForegroundColor DarkGray
            Write-Host "$($file.Name) " -NoNewline -ForegroundColor White
            Write-Host "movido para" -NoNewline -ForegroundColor DarkGray
            Write-Host " ${category}/" -ForegroundColor Cyan

            if ($Counts.ContainsKey($category)) {
                $Counts[$category]++
            }
            else {
                $Counts[$category] = 1
            }
            $Moved++
        }
        catch {
            $Failed++
            Write-Host "    [!] Falha ao mover: $($file.Name)" -ForegroundColor Red
            Write-Host "        Erro: $($_.Exception.Message)" -ForegroundColor DarkGray
        }
    }

    Write-Host ""

    if ($Moved -eq 0 -and $Failed -eq 0) {
        Write-Host "  [-] Nenhum arquivo encontrado para organizar." -ForegroundColor Yellow
    }
    else {
        Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
        Write-Host "  Resumo da Organização:" -ForegroundColor White
        Write-Host "    Arquivos organizados: $Moved" -ForegroundColor White
        if ($Failed -gt 0) {
            Write-Host "    Falhas (em uso/bloqueados): $Failed" -ForegroundColor Red
        }
        Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
        Write-Host ""

        if ($Moved -gt 0) {
            Write-Host "  Distribuição por pasta:" -ForegroundColor White
            foreach ($entry in $Counts.GetEnumerator() | Sort-Object -Property Value -Descending) {
                $label = "$($entry.Key):".PadRight(16)
                Write-Host "    ${label}" -NoNewline -ForegroundColor Cyan
                Write-Host "$($entry.Value) " -NoNewline -ForegroundColor White
                Write-Host "arquivos" -ForegroundColor DarkGray
            }
        }
    }
    Write-Host ""
    Write-Host "  [OK] Processo de organização finalizado." -ForegroundColor Green
}
catch {
    Write-Host "`n  [!] ERRO ao organizar pasta: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null
