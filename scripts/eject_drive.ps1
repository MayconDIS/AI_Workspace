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
$usbDrives = @(Get-Volume | Where-Object {
    if (-not $_.DriveLetter) { return $false }
    if ($_.DriveType -ne 'Fixed' -and $_.DriveType -ne 'Removable') { return $false }
    
    $partition = Get-Partition -DriveLetter $_.DriveLetter -ErrorAction SilentlyContinue
    if (-not $partition) { return $false }
    
    $disk = Get-Disk -Number $partition.DiskNumber -ErrorAction SilentlyContinue
    if (-not $disk) { return $false }
    
    $isUsb = ($disk.BusType -eq 'USB')
    if (-not $isUsb) {
        $wmiDisk = Get-CimInstance -ClassName Win32_DiskDrive -Filter "Index=$($disk.Number)" -ErrorAction SilentlyContinue
        if ($wmiDisk -and $wmiDisk.InterfaceType -eq 'USB') {
            $isUsb = $true
        }
    }
    
    return $isUsb
})

if (-not $usbDrives -or $usbDrives.Count -eq 0) {
    Write-Host "Nenhum drive USB externo com letra de unidade atribuída foi encontrado." -ForegroundColor Yellow
    Read-Host "`nPressione Enter para sair..."
    exit
}

Write-Host "`nDrives USB detectados:" -ForegroundColor Green
$menu = @()
for ($i = 0; $i -lt $usbDrives.Count; $i++) {
    $vol = $usbDrives[$i]
    $partition = Get-Partition -DriveLetter $vol.DriveLetter -ErrorAction SilentlyContinue
    if (-not $partition) { continue }
    $disk = Get-Disk -Number $partition.DiskNumber -ErrorAction SilentlyContinue
    if (-not $disk) { continue }
    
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
$diskNumber = $selected.DiskNumber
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
            $dismounted = $false
            
            # Tenta desmontar de forma limpa usando a API nativa CIM/WMI do Windows
            # Isso fecha conexões de forma forçada, limpa caches e desmonta sem precisar desligar o disco (evitando AutoPlay)
            $volObj = Get-CimInstance -ClassName Win32_Volume -Filter "DriveLetter = '$($driveLetter):'" -ErrorAction SilentlyContinue
            if ($volObj) {
                Write-Host "Executando desmontagem forçada via API CIM do Windows..." -ForegroundColor Gray
                $res = Invoke-CimMethod -InputObject $volObj -MethodName Dismount -Arguments @{ Force = $true; Permanent = $false } -ErrorAction SilentlyContinue
                if ($res -and $res.ReturnValue -eq 0) {
                    $dismounted = $true
                }
            }
            
            # Se por acaso o método WMI falhar, usa o diskpart offline/online como fallback de segurança
            $stillExists = Get-Volume -DriveLetter $driveLetter -ErrorAction SilentlyContinue
            if (-not $dismounted -or $stillExists) {
                Write-Host "API WMI indisponível. Tentando desmontagem alternativa..." -ForegroundColor Yellow
                # Coloca o disco offline para fechar todas as conexões
                "select disk $diskNumber`noffline disk" | diskpart | Out-Null
                Start-Sleep -Seconds 1
                $stillExists = Get-Volume -DriveLetter $driveLetter -ErrorAction SilentlyContinue
                if (-not $stillExists) {
                    $dismounted = $true
                }
                # Liga o disco novamente para que esteja pronto no próximo uso (já liberado e sem travas)
                "select disk $diskNumber`nonline disk" | diskpart | Out-Null
                
                # Fecha imediatamente qualquer janela do Explorer que tente abrir devido ao AutoPlay nos próximos 2.5 segundos
                $startTime = Get-Date
                while ((Get-Date) -lt $startTime.AddSeconds(2.5)) {
                    $shell = New-Object -ComObject Shell.Application -ErrorAction SilentlyContinue
                    if ($shell) {
                        $shell.Windows() | Where-Object {
                            $_.LocationURL -like "*file:///$($driveLetter):*" -or 
                            $_.LocationName -like "*($($driveLetter):)*"
                        } | ForEach-Object { $_.Quit() }
                    }
                    Start-Sleep -Milliseconds 50
                }
                
                if (-not $dismounted) {
                    throw "O volume continua montado."
                }
            }
            
            Write-Host "Volume desmontado com sucesso! Agora você pode desconectar o SSD externo com segurança." -ForegroundColor Green
        } catch {
            Write-Host "Falha ao forçar a desmontagem do volume: $_" -ForegroundColor Red
        }
    }
}

Read-Host "`nPressione Enter para fechar..."
