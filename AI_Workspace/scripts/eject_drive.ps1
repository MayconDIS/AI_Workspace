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
    if ($partition.IsSystem -or $partition.IsBoot) { return $false }
    
    $disk = Get-Disk -Number $partition.DiskNumber -ErrorAction SilentlyContinue
    if (-not $disk) { return $false }
    if ($disk.IsSystem -or $disk.IsBoot) { return $false }
    
    # Detecção robusta de dispositivos USB externos, incluindo SSDs com protocolo UASP (SCSI)
    $isUsb = ($disk.BusType -eq 'USB' -or $disk.BusType -eq 'UASP')
    if (-not $isUsb) {
        $wmiDisk = Get-CimInstance -ClassName Win32_DiskDrive -Filter "Index=$($disk.Number)" -ErrorAction SilentlyContinue
        if ($wmiDisk) {
            if ($wmiDisk.InterfaceType -eq 'USB' -or 
                $wmiDisk.PNPDeviceID -like "*USBSTOR*" -or 
                $wmiDisk.PNPDeviceID -like "*UASPstor*" -or 
                $wmiDisk.Capabilities -contains 4) {
                $isUsb = $true
            } else {
                $pnp = Get-PnpDevice -InstanceId $wmiDisk.PNPDeviceID -ErrorAction SilentlyContinue
                if ($pnp -and ($pnp.Service -eq 'UASPstor' -or $pnp.Service -eq 'USBSTOR')) {
                    $isUsb = $true
                }
            }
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
            
            # 1. Tenta desmontar via API Win32_Volume
            $volObj = Get-CimInstance -ClassName Win32_Volume -Filter "DriveLetter = '$($driveLetter):'" -ErrorAction SilentlyContinue
            if ($volObj) {
                Write-Host "Executando desmontagem forçada via API CIM (Win32_Volume)..." -ForegroundColor Gray
                $res = Invoke-CimMethod -InputObject $volObj -MethodName Dismount -Arguments @{ Force = $true; Permanent = $false } -ErrorAction SilentlyContinue
                if ($res -and $res.ReturnValue -eq 0) {
                    $dismounted = $true
                }
            }
            
            # 2. Tenta desmontar via API MSFT_Volume (se o anterior falhar)
            if (-not $dismounted) {
                $msftVol = Get-CimInstance -Namespace Root/Microsoft/Windows/Storage -ClassName MSFT_Volume -Filter "DriveLetter = '$driveLetter'" -ErrorAction SilentlyContinue
                if ($msftVol) {
                    Write-Host "Executando desmontagem forçada via API CIM (MSFT_Volume)..." -ForegroundColor Gray
                    $res = Invoke-CimMethod -InputObject $msftVol -MethodName Dismount -Arguments @{ Force = $true } -ErrorAction SilentlyContinue
                    # MSFT_Volume.Dismount retorna 0 para sucesso
                    if ($res -and $res.ReturnValue -eq 0) {
                        $dismounted = $true
                    }
                }
            }
            
            # 3. Fallback de segurança: offline/online via diskpart com tripla proteção de AutoPlay
            $stillExists = Get-Volume -DriveLetter $driveLetter -ErrorAction SilentlyContinue
            if (-not $dismounted -or $stillExists) {
                Write-Host "APIs nativas indisponíveis. Tentando desmontagem alternativa..." -ForegroundColor Yellow
                
                # Coloca o disco offline para fechar todas as conexões
                "select disk $diskNumber`noffline disk" | diskpart | Out-Null
                Start-Sleep -Seconds 1
                $stillExists = Get-Volume -DriveLetter $driveLetter -ErrorAction SilentlyContinue
                if (-not $stillExists) {
                    $dismounted = $true
                }
                
                # Proteção 1: Desativa temporariamente o serviço ShellHWDetection (AutoPlay) do Windows
                $serviceStopped = $false
                try {
                    $service = Get-Service -Name "ShellHWDetection" -ErrorAction SilentlyContinue
                    if ($service -and $service.Status -eq 'Running') {
                        Write-Host "Pausando temporariamente o serviço de AutoPlay..." -ForegroundColor Gray
                        Stop-Service -Name "ShellHWDetection" -Force -ErrorAction SilentlyContinue
                        $serviceStopped = $true
                    }
                } catch {}

                # Proteção 2: Desativa temporariamente o AutoPlay no registro do usuário atual
                $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers"
                $oldAutoplay = $null
                if (Test-Path $regPath) {
                    $oldAutoplay = Get-ItemPropertyValue -Path $regPath -Name "DisableAutoplay" -ErrorAction SilentlyContinue
                } else {
                    New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion" -Name "AutoplayHandlers" -Force -ErrorAction SilentlyContinue | Out-Null
                }
                Set-ItemProperty -Path $regPath -Name "DisableAutoplay" -Value 1 -Type DWord -ErrorAction SilentlyContinue | Out-Null
                
                # Liga o disco novamente para que esteja pronto no próximo uso (já liberado e sem travas)
                "select disk $diskNumber`nonline disk" | diskpart | Out-Null
                
                # Restaura o valor original do AutoPlay no registro
                if ($null -ne $oldAutoplay) {
                    Set-ItemProperty -Path $regPath -Name "DisableAutoplay" -Value $oldAutoplay -Type DWord -ErrorAction SilentlyContinue | Out-Null
                } else {
                    Remove-ItemProperty -Path $regPath -Name "DisableAutoplay" -ErrorAction SilentlyContinue | Out-Null
                }

                # Restaura o serviço ShellHWDetection (AutoPlay) do Windows
                if ($serviceStopped) {
                    Write-Host "Restaurando serviço de AutoPlay..." -ForegroundColor Gray
                    Start-Service -Name "ShellHWDetection" -ErrorAction SilentlyContinue
                }
                
                # Proteção 3: Loop ultrarrápido COM (a cada 20ms) para fechar imediatamente qualquer janela do Explorer que possa escapar
                $shellObj = New-Object -ComObject Shell.Application -ErrorAction SilentlyContinue
                if ($shellObj) {
                    $startTime = Get-Date
                    while ((Get-Date) -lt $startTime.AddSeconds(2)) {
                        try {
                            $shellObj.Windows() | Where-Object {
                                $_.LocationURL -like "*file:///$($driveLetter):*" -or 
                                $_.LocationName -like "*($($driveLetter):)*"
                            } | ForEach-Object { $_.Quit() }
                        } catch {}
                        Start-Sleep -Milliseconds 20
                    }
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
