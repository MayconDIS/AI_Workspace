#Requires -Version 5.1
<#
.SYNOPSIS
    Diagnóstico de rede, latência e portas locais.
.DESCRIPTION
    Verifica o estado da conexão com a Internet, testa a resolução DNS e latência,
    e lista as conexões de rede locais em escuta associando com os nomes dos processos.
#>

Clear-Host
Write-Host "`n  ╔══════════════════════════════════════════════════════════╗" -ForegroundColor DarkCyan
Write-Host "  ║                   DIAGNÓSTICO DE REDE                    ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════════════════╝`n" -ForegroundColor DarkCyan

try {
    # 1. Testar conexões e adaptadores
    Write-Host "  [1/3] Verificando adaptadores de rede ativos..." -ForegroundColor Cyan
    $adapters = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" }
    if ($adapters) {
        foreach ($adapter in $adapters) {
            Write-Host "        -> Interface: $($adapter.InterfaceDescription) | Status: Ativo | Velocidade: $($adapter.LinkSpeed)" -ForegroundColor White
        }
    } else {
        Write-Host "        [!] Nenhum adaptador físico ativo encontrado." -ForegroundColor Yellow
    }
    Write-Host ""

    # 2. Testar Conectividade & DNS
    Write-Host "  [2/3] Testando latência e resolução de nomes (DNS)..." -ForegroundColor Cyan
    
    # Ping IP direto (8.8.8.8) - testa conexão IP pura
    $pingIP = Test-Connection -ComputerName 8.8.8.8 -Count 2 -ErrorAction SilentlyContinue
    if ($pingIP) {
        $avgTime = ($pingIP | Measure-Object -Property ResponseTime -Average).Average
        Write-Host "        [OK] Conectividade com a Internet ativa (Ping 8.8.8.8: ${avgTime}ms)" -ForegroundColor Green
    } else {
        Write-Host "        [!] Falha ao pingar 8.8.8.8 (Sem conectividade IP básica)." -ForegroundColor Red
    }
    
    # Ping com resolução DNS (google.com)
    $pingDNS = Test-Connection -ComputerName google.com -Count 2 -ErrorAction SilentlyContinue
    if ($pingDNS) {
        $avgTimeDNS = ($pingDNS | Measure-Object -Property ResponseTime -Average).Average
        Write-Host "        [OK] Resolução de nomes (DNS) funcionando (Ping google.com: ${avgTimeDNS}ms)" -ForegroundColor Green
    } else {
        Write-Host "        [!] Falha na resolução de nomes DNS para google.com." -ForegroundColor Red
    }
    Write-Host ""

    # 3. Listar portas TCP em escuta com processo
    Write-Host "  [3/3] Mapeando portas TCP locais em estado LISTEN (Top 15)..." -ForegroundColor Cyan
    Write-Host ""
    
    $connections = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | 
        Sort-Object LocalPort | 
        Select-Object -First 15
        
    if ($connections) {
        # Formatar a saída
        $formatted = foreach ($conn in $connections) {
            $procName = "Desconhecido"
            if ($conn.OwningProcess) {
                $proc = Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue
                if ($proc) { $procName = $proc.Name }
            }
            [PSCustomObject]@{
                "Porta Local" = $conn.LocalPort
                "Processo (ID)" = "$procName ($($conn.OwningProcess))"
                "Endereço Local" = $conn.LocalAddress
            }
        }
        $formatted | Format-Table -AutoSize
    } else {
        Write-Host "        [-] Nenhuma porta local em escuta detectada." -ForegroundColor Yellow
    }

    Write-Host "`n  [OK] Diagnóstico finalizado." -ForegroundColor Green
}
catch {
    Write-Host "`n  [!] ERRO ao executar diagnóstico de rede: $_" -ForegroundColor Red
}

Write-Host "`n  Pressione ENTER para sair..." -ForegroundColor DarkGray
Read-Host | Out-Null