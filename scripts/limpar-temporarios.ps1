#Requires -Version 5.1
<#
.SYNOPSIS
    Limpa diretórios temporários do Windows de forma segura.
.DESCRIPTION
    Esvazia %TEMP%, C:\Windows\Temp e C:\Windows\Prefetch.
    Ignora arquivos em uso pelo sistema sem gerar erros na tela.
#>

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                  LIMPEZA DE TEMPORÁRIOS                  ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

# Verifica se o terminal possui permissão de Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "  [!] AVISO: Executando sem privilégios de Administrador." -ForegroundColor Yellow
    Write-Host "      A limpeza do Temp do Sistema e do Prefetch será limitada.`n" -ForegroundColor DarkGray
}

try {
    function Format-HumanSize {
        param([long]$Bytes)
        if ($Bytes -ge 1GB) { return "{0:N2} GB" -f ($Bytes / 1GB) }
        elseif ($Bytes -ge 1MB) { return "{0:N1} MB" -f ($Bytes / 1MB) }
        elseif ($Bytes -ge 1KB) { return "{0:N0} KB" -f ($Bytes / 1KB) }
        else { return "$Bytes B" }
    }

    # Mapeamento exato das três pastas solicitadas
    $targets = @(
        [PSCustomObject]@{ Nome = "Cache do Usuário (%temp%)"; Caminho = $env:TEMP },
        [PSCustomObject]@{ Nome = "Cache do Sistema (Temp)"; Caminho = "$env:SystemRoot\Temp" },
        [PSCustomObject]@{ Nome = "Prefetch (Otimização)"; Caminho = "$env:SystemRoot\Prefetch" }
    )

    $espacoTotalRecuperado = 0

    foreach ($target in $targets) {
        Write-Host "  Limpando: $($target.Nome)..." -ForegroundColor White

        if (-not (Test-Path $target.Caminho)) {
            Write-Host "    -> Pasta não encontrada.`n" -ForegroundColor DarkGray
            continue
        }

        # Calcula o tamanho antes da limpeza
        $itensAntes = Get-ChildItem -Path $target.Caminho -Recurse -Force -ErrorAction SilentlyContinue
        $tamanhoAntes = ($itensAntes | Measure-Object -Property Length -Sum).Sum
        if ($tamanhoAntes -eq $null) { $tamanhoAntes = 0 }

        # Deleta forçadamente tudo o que não estiver "trancado" pelo Windows
        $itensAntes | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

        # Calcula o tamanho que sobrou
        $itensDepois = Get-ChildItem -Path $target.Caminho -Recurse -Force -ErrorAction SilentlyContinue
        $tamanhoDepois = ($itensDepois | Measure-Object -Property Length -Sum).Sum
        if ($tamanhoDepois -eq $null) { $tamanhoDepois = 0 }

        $recuperado = $tamanhoAntes - $tamanhoDepois
        if ($recuperado -lt 0) { $recuperado = 0 }
        $espacoTotalRecuperado += $recuperado

        $arquivosDeletados = @($itensAntes).Count - @($itensDepois).Count
        if ($arquivosDeletados -lt 0) { $arquivosDeletados = 0 }

        Write-Host "    -> " -NoNewline -ForegroundColor DarkGray
        Write-Host "$arquivosDeletados arquivos removidos " -NoNewline -ForegroundColor Green
        Write-Host "(" -NoNewline -ForegroundColor DarkGray
        Write-Host "$(Format-HumanSize $recuperado)" -NoNewline -ForegroundColor Red
        Write-Host " liberados)" -ForegroundColor DarkGray

        $preservados = @($itensDepois).Count
        if ($preservados -gt 0) {
            Write-Host "    -> $preservados arquivos em uso pelo sistema foram preservados." -ForegroundColor DarkGray
        }
        Write-Host ""
    }

    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
    Write-Host "  Espaço Total Recuperado: " -NoNewline -ForegroundColor White
    Write-Host "$(Format-HumanSize $espacoTotalRecuperado)" -ForegroundColor Red
    Write-Host "  --------------------------------------------------" -ForegroundColor DarkCyan
    Write-Host ""
    Write-Host "  [OK] Limpeza de arquivos temporários finalizada." -ForegroundColor Green
}
catch {
    Write-Host "`n  [!] ERRO ao executar a limpeza: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null