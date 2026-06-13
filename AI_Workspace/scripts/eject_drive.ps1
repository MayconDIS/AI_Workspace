# Script para ejetar ou desmontar armazenamentos externos (como SSDs NTFS) no Windows.
# Este script precisa de privilégios de Administrador.

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Warning "Este script precisa ser executado como Administrador para ejetar/desmontar unidades corretamente."
    Write-Host "Tentando reiniciar o script como Administrador..." -ForegroundColor Cyan
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Clear-Host
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Ejetor de Dispositivos Externos (NTFS)  " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# 1. Buscar volumes USB conectados (Fixed ou Removable)
Write-Host "Buscando dispositivos USB conectados..." -ForegroundColor Gray
$usbDrives = Get-Volume | Where-Object {
    $_.DriveLetter -and 
    (($_.DriveType -eq 'Fixed' -or $_.DriveType -eq 'Removable') -and 
    (Get-Disk -Number (Get-Partition -DriveLetter $_.DriveLetter).DiskNumber).BusType -eq 'USB')
}

if (-not $usbDrives) {
    Write-Host "Nenhum drive USB externo com letra de unidade atribuída foi encontrado." -ForegroundColor Yellow
    Read-Host "`nPressione Enter para sair..."
    exit
}

Write-Host "`nDrives USB detectados:" -ForegroundColor Green
$menu = @()
for ($i = 0; $i -lt $usbDrives.Count; $i++) {
    $vol = $usbDrives[$i]
    $disk = Get-Disk -Number (Get-Partition -DriveLetter $vol.DriveLetter).DiskNumber
    $sizeGB = [Math]::Round($vol.Size / 1GB, 2)
    $freeGB = [Math]::Round($vol.SizeRemaining / 1GB, 2)
    Write-Host "[$($i + 1)] Unidade $($vol.DriveLetter): | Nome: $($vol.FileSystemLabel) | Formato: $($vol.FileSystem) | Tamanho: $($sizeGB) GB ($freeGB GB livres) | Modelo: $($disk.Model)"
    $menu += [PSCustomObject]@{
        Index = $i + 1
        DriveLetter = $vol.DriveLetter
        Label = $vol.FileSystemLabel
        DiskNumber = $disk.Number
    }
}
Write-Host "[Q] Sair"

$choice = Read-Host "`nEscolha o número correspondente à unidade que deseja ejetar"
if ($choice -eq 'q' -or $choice -eq 'Q' -or [string]::IsNullOrWhiteSpace($choice)) {
    exit
}

$selected = $menu | Where-Object { $_.Index -eq $choice }
if (-not $selected) {
    Write-Host "Opção inválida." -ForegroundColor Red
    Read-Host "`nPressione Enter para sair..."
    exit
}

$driveLetter = $selected.DriveLetter
Write-Host "`nTentando ejetar de forma segura a unidade ${driveLetter}:..." -ForegroundColor Cyan

# Função para buscar logs de processos bloqueadores (Event 225)
function Get-BlockingProcesses {
    param([string]$letter)
    $recentEvents = Get-WinEvent -FilterHashtable @{LogName='System'; Id=225} -MaxEvents 5 -ErrorAction SilentlyContinue | Where-Object {
        $_.Message -like "*${letter}:*"
    }
    return $recentEvents
}

# Tenta ejeção convencional via Shell.Application
try {
    $shell = New-Object -ComObject Shell.Application
    $shell.Namespace(17).ParseName("$($driveLetter):").InvokeVerb("Eject")
    
    # Aguarda um momento para ver se o drive de fato desapareceu
    Start-Sleep -Seconds 2
    $stillExists = Get-Volume -DriveLetter $driveLetter -ErrorAction SilentlyContinue
    
    if (-not $stillExists) {
        Write-Host "Unidade ${driveLetter}: ejetada com sucesso de forma convencional!" -ForegroundColor Green
    } else {
        throw "O drive ainda está montado."
    }
} catch {
    Write-Warning "`nNão foi possível ejetar a unidade ${driveLetter}: pelo método convencional."
    Write-Host "Geralmente isso ocorre porque arquivos no SSD estão abertos ou o sistema está usando a unidade." -ForegroundColor Yellow
    
    # Tenta ler logs do sistema para saber quem bloqueou
    $blockingEvents = Get-BlockingProcesses -letter $driveLetter
    if ($blockingEvents) {
        Write-Host "`nEventos recentes de bloqueio detectados:" -ForegroundColor Red
        foreach ($evt in $blockingEvents) {
            if ($evt.Message -match "processo (\S+) com o ID de processo (\d+)") {
                Write-Host "  -> Processo: $($Matches[1]) (PID: $($Matches[2]))" -ForegroundColor Yellow
            } else {
                Write-Host "  -> $($evt.Message)" -ForegroundColor Yellow
            }
        }
    } else {
        Write-Host "Não foi possível determinar o processo bloqueador exato (pode ser o Indexador do Windows ou Antivírus)." -ForegroundColor Gray
    }

    # Oferece o Force Dismount
    Write-Host "`nDeseja FORÇAR a desmontagem (Dismount) do volume?" -ForegroundColor Cyan
    Write-Host "Isso fechará todas as conexões e garantirá que todas as gravações pendentes sejam salvas na unidade." -ForegroundColor Gray
    Write-Host "[S] Sim, forçar desmontagem"
    Write-Host "[N] Não, cancelar"
    
    $confirm = Read-Host "Escolha (S/N)"
    if ($confirm -eq 's' -or $confirm -eq 'S') {
        Write-Host "Forçando desmontagem da unidade ${driveLetter}:..." -ForegroundColor Yellow
        try {
            # Dismount do volume
            Dismount-Volume -DriveLetter $driveLetter -Confirm:$false
            Write-Host "Volume desmontado com sucesso! Agora você pode desconectar o SSD externo com segurança." -ForegroundColor Green
        } catch {
            Write-Host "Falha ao forçar a desmontagem do volume: $_" -ForegroundColor Red
        }
    }
}

Read-Host "`nPressione Enter para fechar..."
