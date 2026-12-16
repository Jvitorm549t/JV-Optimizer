# ==============================================================================
# MODULO: tab_info.ps1 (ABA INFO - DIAGNOSTICO COMPLETO DE HARDWARE E DRIVERS)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$infoXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <Border Name="BoxAlertaDriver" Background="#2B1418" BorderBrush="#F87171" BorderThickness="1" CornerRadius="4" Padding="12,8" Margin="0,0,0,12" Visibility="Collapsed">
        <StackPanel>
            <TextBlock Name="TxtAlertaDriverTitulo" Text="ALERTA: Dispositivos sem driver ou com erro detectados!" Foreground="#F87171" FontWeight="Bold" FontSize="13"/>
            <TextBlock Name="TxtAlertaDriverLista" Text="" Foreground="#FECACA" FontSize="12" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>
    </Border>

    <WrapPanel Margin="0,0,0,14">
        <Button Name="BtnInfoRefresh" Content="Atualizar Leitura" Margin="0,0,8,4"/>
        <Button Name="BtnInfoWinUpd" Content="Verificar Drivers no Windows Update" Margin="0,0,8,4"/>
        <Button Name="BtnInfoBattery" Content="Gerar Relatorio de Bateria" Margin="0,0,8,4"/>
    </WrapPanel>

    <Grid Margin="0,0,0,16">
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="16"/>
            <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <StackPanel Grid.Column="0">
            <TextBlock Name="SecSistema" Text="SISTEMA, BIOS E SEGURANCA" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
            <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
            <StackPanel Name="PanelSistema"/>
        </StackPanel>

        <StackPanel Grid.Column="2">
            <TextBlock Name="SecHardware" Text="HARDWARE, MEMORIA E ARMAZENAMENTO" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
            <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
            <StackPanel Name="PanelHardware"/>
        </StackPanel>
    </Grid>

    <TextBlock Name="SecOtimPrev" Text="DETECTOR DE OTIMIZACOES ANTERIORES (11 INDICADORES)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <UniformGrid Name="GridSinaisOtim" Columns="2" Margin="0,0,0,16"/>

    <TextBlock Name="SecDrivers" Text="DRIVERS PRINCIPAIS (VERSAO E DATA)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Name="PanelDrivers" Margin="0,0,0,12"/>
</StackPanel>
"@

$infoReader = New-Object System.Xml.XmlNodeReader $infoXaml
$infoRoot = [Windows.Markup.XamlReader]::Load($infoReader)
$gridAlvo.Children.Add($infoRoot) | Out-Null

$panelSistema   = $infoRoot.FindName("PanelSistema")
$panelHardware  = $infoRoot.FindName("PanelHardware")
$gridSinais     = $infoRoot.FindName("GridSinaisOtim")
$panelDrivers   = $infoRoot.FindName("PanelDrivers")
$boxAlerta      = $infoRoot.FindName("BoxAlertaDriver")
$txtAlertaLista = $infoRoot.FindName("TxtAlertaDriverLista")

function Add-LinhaInfo($painel, [string]$chave, [string]$valor, [string]$corValor = "#F1F5F9") {
    $g = New-Object System.Windows.Controls.Grid
    $g.Margin = "0,3"
    $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "175"
    $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = "*"
    $g.ColumnDefinitions.Add($c1); $g.ColumnDefinitions.Add($c2)

    $t1 = New-Object System.Windows.Controls.TextBlock
    $t1.Text = $chave; $t1.Foreground = "#94A3B8"; $t1.FontSize = 12
    [System.Windows.Controls.Grid]::SetColumn($t1, 0)

    $t2 = New-Object System.Windows.Controls.TextBlock
    $t2.Text = $valor; $t2.Foreground = $corValor; $t2.FontSize = 12; $t2.FontWeight = "SemiBold"; $t2.TextWrapping = "Wrap"
    [System.Windows.Controls.Grid]::SetColumn($t2, 1)

    $g.Children.Add($t1) | Out-Null
    $g.Children.Add($t2) | Out-Null
    $painel.Children.Add($g) | Out-Null
}

function Add-CheckSinal([string]$texto, [bool]$ativo) {
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Content = $texto
    $cb.IsChecked = $ativo
    $cb.IsHitTestVisible = $false
    $cb.Focusable = $false
    $cb.Foreground = if ($ativo) { "#4ADE80" } else { "#94A3B8" }
    $cb.FontSize = 12
    $cb.Margin = "0,3,8,3"
    $gridSinais.Children.Add($cb) | Out-Null
}
function Carregar-DadosAbaInfo {
    $pt = ($global:IdiomaAtual -eq "PT")
    $panelSistema.Children.Clear()
    $panelHardware.Children.Clear()
    $gridSinais.Children.Clear()
    $panelDrivers.Children.Clear()

    $dispositivosErro = Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.ConfigManagerErrorCode -ne 0 }
    if ($dispositivosErro) {
        $boxAlerta.Visibility = "Visible"
        $listaNomes = ($dispositivosErro | ForEach-Object { "• $($_.Name) (Codigo: $($_.ConfigManagerErrorCode))" }) -join "`n"
        $txtAlertaLista.Text = $listaNomes
    } else {
        $boxAlerta.Visibility = "Collapsed"
    }

    $os   = Get-CimInstance Win32_OperatingSystem
    $bios = Get-CimInstance Win32_BIOS
    $bat  = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    $isNotebook = ($null -ne $bat)

    $tipoMaquina = if ($isNotebook) { if ($pt) { "Notebook (Laptop)" } else { "Laptop (Notebook)" } } else { if ($pt) { "PC de Mesa (Desktop)" } else { "Desktop PC" } }
    $arq = if ($env:PROCESSOR_ARCHITECTURE -match "ARM") { "ARM64" } elseif ([System.Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
    $dispVer = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue).DisplayVersion
    $winStr = "$($os.Caption -replace 'Microsoft ','') ($dispVer / Build $($os.BuildNumber)) [$arq]"

    $modoBios = if ($env:firmware_type -eq "UEFI") { "UEFI" } else { if ($pt) { "Legado (Legacy / MBR)" } else { "Legacy (MBR)" } }
    $biosStr = "$($bios.Manufacturer) $($bios.SMBIOSBIOSVersion) [$modoBios]"

        $sbReg = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State" -Name "UEFISecureBootEnabled" -ErrorAction SilentlyContinue).UEFISecureBootEnabled
    $sbStatus = if ($sbReg -eq 1) { if ($pt) { "Habilitado" } else { "Enabled" } } elseif ($sbReg -eq 0) { if ($pt) { "Desabilitado" } else { "Disabled" } } else { if ($pt) { "Nao Suportado (Legado)" } else { "Unsupported (Legacy)" } }

        $tpmStatus = $null
    try {
        $tpmCmd = Get-Tpm -ErrorAction Stop
        if ($tpmCmd.TpmPresent -and $tpmCmd.TpmReady) {
            $tpmStatus = if ($pt) { "Habilitado e Ativo (TPM 2.0)" } else { "Enabled & Active (TPM 2.0)" }
        } elseif (-not $tpmCmd.TpmPresent) {
            $tpmStatus = if ($pt) { "Desabilitado / Ausente" } else { "Disabled / Missing" }
        }
    } catch {}

    if (-not $tpmStatus) {
        try {
            $tpmWmi = Get-CimInstance -Namespace "root\cimv2\security\microsofttpm" -ClassName "Win32_Tpm" -ErrorAction Stop
            if ($tpmWmi -and $tpmWmi.IsEnabled_InitialValue -and $tpmWmi.IsActivated_InitialValue) {
                $verTpm = ($tpmWmi.SpecVersion -split ",")[0]
                $tpmStatus = if ($pt) { "Habilitado e Ativo (TPM $verTpm)" } else { "Enabled & Active (TPM $verTpm)" }
            }
        } catch {}
    }

    if (-not $tpmStatus) {
        try {
            $tpmDev = Get-CimInstance Win32_PnPEntity -ErrorAction Stop | Where-Object { $_.Name -match "Trusted Platform Module|TPM" } | Select-Object -First 1
            if ($tpmDev -and $tpmDev.ConfigManagerErrorCode -eq 0) {
                $tpmStatus = if ($pt) { "Habilitado e Ativo (TPM 2.0)" } else { "Enabled & Active (TPM 2.0)" }
            } elseif ($tpmDev) {
                $tpmStatus = if ($pt) { "Detectado com erro (cheque tpm.msc)" } else { "Detected with error (check tpm.msc)" }
            }
        } catch {}
    }

    if (-not $tpmStatus) {
        $tpmStatus = if ($pt) { "Nao foi possivel verificar (cheque via tpm.msc)" } else { "Unable to verify (check via tpm.msc)" }
    }


        $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $cs  = Get-CimInstance Win32_ComputerSystem | Select-Object -First 1
    $virtAtiva = ($cpu.VirtualizationFirmwareEnabled -or $cs.HypervisorPresent)
    $virtStatus = if ($virtAtiva) { if ($pt) { "Habilitada (VT-x / AMD-V)" } else { "Enabled (VT-x / AMD-V)" } } else { if ($pt) { "Desabilitada na BIOS" } else { "Disabled in BIOS" } }

    $batStr = if (-not $isNotebook) {
        if ($pt) { "Nao aplicavel (PC de Mesa)" } else { "N/A (Desktop PC)" }
    } else {
        try {
            $full = (Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction Stop | Select-Object -First 1).FullChargedCapacity
            $stat = (Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction Stop | Select-Object -First 1).DesignedCapacity
            if ($stat -gt 0) {
                $saude = [math]::Min(100, [math]::Round(($full / $stat) * 100))
                "$saude% (Carga atual: $($bat.EstimatedChargeRemaining)%)"
            } else { "$($bat.EstimatedChargeRemaining)%" }
        } catch { "$($bat.EstimatedChargeRemaining)%" }
    }

    $uptime = (Get-Date) - $os.LastBootUpTime
    $uptimeStr = "$($uptime.Days)d $($uptime.Hours)h $($uptime.Minutes)m"

    Add-LinhaInfo $panelSistema $(if ($pt) {"Tipo de Maquina:"} else {"Machine Type:"}) $tipoMaquina "#74C0FC" $(if ($pt) {"Identifica se e Desktop ou Notebook para ajustar o semaforo Laranja."} else {"Identifies Desktop vs Laptop to adjust Orange warnings."})
    Add-LinhaInfo $panelSistema "Windows:" $winStr "#F1F5F9" $(if ($pt) {"Edicao, versao, compilacao e arquitetura (x64, ARM64 ou x86)."} else {"Edition, version, build and CPU architecture."})
    Add-LinhaInfo $panelSistema "BIOS:" $biosStr "#F1F5F9" $(if ($pt) {"UEFI e o padrao moderno necessario para Secure Boot e Windows 11."} else {"UEFI is the modern firmware standard required for Secure Boot."})
    Add-LinhaInfo $panelSistema "Secure Boot:" $sbStatus $(if ($sbReg -eq 1) {"#4ADE80"} else {"#FACC15"}) $(if ($pt) {"Protege a inicializacao contra malware e e exigido por jogos competitivos."} else {"Protects boot process and is required by competitive anti-cheats."})
    Add-LinhaInfo $panelSistema "TPM:" $tpmStatus $(if ($tpmStatus -match "Habilitado|Enabled") {"#4ADE80"} else {"#FACC15"}) $(if ($pt) {"Chip de seguranca exigido oficialmente pelo Windows 11."} else {"Hardware security module officially required by Windows 11."})
    Add-LinhaInfo $panelSistema $(if ($pt) {"Virtualizacao:"} else {"Virtualization:"}) $virtStatus $(if ($cpu.VirtualizationFirmwareEnabled) {"#4ADE80"} else {"#F87171"}) $(if ($pt) {"Essencial para emuladores Android rodarem sem travamentos."} else {"Essential for Android emulators to run smoothly without lag."})
    Add-LinhaInfo $panelSistema $(if ($pt) {"Saude da Bateria:"} else {"Battery Health:"}) $batStr "#F1F5F9" $(if ($pt) {"Compara a capacidade atual com a capacidade original de fabrica."} else {"Compares current full charge capacity against original design capacity."})
    Add-LinhaInfo $panelSistema $(if ($pt) {"Tempo Ligado:"} else {"System Uptime:"}) $uptimeStr "#F1F5F9" $(if ($pt) {"Se passar de muitos dias, reinicie o PC para limpar a memoria."} else {"If uptime is several days high, reboot to clear system memory."})

    $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
    $vramBytes = (Get-ItemProperty "HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000" -Name "HardwareInformation.qwMemorySize" -ErrorAction SilentlyContinue)."HardwareInformation.qwMemorySize"
    if (-not $vramBytes) { $vramBytes = $gpu.AdapterRAM }
    $vramGB = if ($vramBytes -gt 0) { "$([math]::Round($vramBytes / 1GB, 1)) GB VRAM" } else { "N/A" }

    $pentes = @(Get-CimInstance Win32_PhysicalMemory)
    $totalRamGB = [math]::Round(($pentes | Measure-Object -Property Capacity -Sum).Sum / 1GB, 1)
    $mhzRam = ($pentes | Select-Object -First 1).Speed
    $canalStr = switch ($pentes.Count) {
        1 { "Single-Channel (1 pente)" }
        2 { "Dual-Channel (2 pentes)" }
        4 { "Dual/Quad-Channel (4 pentes)" }
        default { "$($pentes.Count) pentes" }
    }
    $ramStr = "$totalRamGB GB @ $mhzRam MHz — $canalStr"

    $disco = Get-PhysicalDisk -ErrorAction SilentlyContinue | Select-Object -First 1
    $volC  = Get-Volume -DriveLetter C -ErrorAction SilentlyContinue
    $tipoDisco = if ($disco.BusType -eq "NVMe") { "NVMe SSD" } elseif ($disco.MediaType -eq "SSD") { "SATA SSD" } else { "HD / Disco" }
    $saudeDisco = if ($disco.HealthStatus -eq "Healthy") { if ($pt) {"Saudavel (OK)"} else {"Healthy (OK)"} } else { "$($disco.HealthStatus)" }
    $livreGB = if ($volC) { "$([math]::Round($volC.SizeRemaining / 1GB, 1)) GB livres" } else { "" }
    $discoStr = "$tipoDisco ($($disco.FriendlyName)) — $saudeDisco ($livreGB)"

    $pf = Get-CimInstance Win32_PageFileUsage -ErrorAction SilentlyContinue | Select-Object -First 1
    $pfStr = if ($pf) { "$([math]::Round($pf.AllocatedBaseSize / 1024, 1)) GB (Em uso: $([math]::Round($pf.CurrentUsage / 1024, 1)) GB)" } else { if ($pt) {"Desativado / Automatico"} else {"Disabled / Auto"} }

    $hz = $gpu.CurrentRefreshRate
    $monStr = "$($gpu.CurrentHorizontalResolution)x$($gpu.CurrentVerticalResolution) @ ${hz}Hz"

    $net = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
    $ip  = (Get-NetIPAddress -InterfaceIndex $net.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).IPAddress
    $netStr = if ($net) { "$($net.Name) ($($net.LinkSpeed)) — IP: $ip" } else { if ($pt) {"Desconectado"} else {"Disconnected"} }

    Add-LinhaInfo $panelHardware $(if ($pt) {"Processador:"} else {"Processor:"}) "$($cpu.Name) ($($cpu.NumberOfCores)C / $($cpu.NumberOfLogicalProcessors)T)" "#F1F5F9" $(if ($pt) {"Nucleos fisicos (C) e threads logicas (T) da CPU."} else {"Physical cores (C) and logical threads (T) of the CPU."})
    Add-LinhaInfo $panelHardware $(if ($pt) {"Placa de Video:"} else {"Graphics Card:"}) "$($gpu.Name) ($vramGB)" "#F1F5F9" $(if ($pt) {"GPU ativa e memoria de video dedicada (VRAM)."} else {"Active GPU and dedicated video memory (VRAM)."})
    Add-LinhaInfo $panelHardware $(if ($pt) {"Memoria RAM:"} else {"Memory (RAM):"}) $ramStr $(if ($pentes.Count -eq 1) {"#FACC15"} else {"#4ADE80"}) $(if ($pt) {"Dual-Channel (2+ pentes) dobra a largura de banda e melhora o FPS."} else {"Dual-Channel (2+ sticks) doubles memory bandwidth and boosts FPS."})
    Add-LinhaInfo $panelHardware $(if ($pt) {"Armazenamento:"} else {"Storage:"}) $discoStr "#F1F5F9" $(if ($pt) {"Tipo de disco principal, saude SMART e espaco livre em C:."} else {"Primary drive type, SMART health status and free space on C:."})
    Add-LinhaInfo $panelHardware "PageFile:" $pfStr "#F1F5F9" $(if ($pt) {"Memoria virtual no disco usada quando a RAM fisica enche."} else {"Virtual memory on disk used when physical RAM fills up."})
    Add-LinhaInfo $panelHardware "Monitor:" $monStr "#F1F5F9" $(if ($pt) {"Confira se os Hz estao no maximo suportado pelo seu monitor."} else {"Check if refresh rate (Hz) is set to your monitor maximum."})
    Add-LinhaInfo $panelHardware $(if ($pt) {"Rede Ativa:"} else {"Active Network:"}) $netStr "#F1F5F9" $(if ($pt) {"Adaptador fisico conectado, velocidade do cabo/Wi-Fi e IP local."} else {"Active physical network adapter, link speed and local IP."})


    $jvReg = Get-ItemProperty "HKLM:\SOFTWARE\JVOptimizer" -ErrorAction SilentlyContinue
    Add-CheckSinal $(if ($jvReg) { "Assinatura JV Optimizer ($($jvReg.LastRun) - $($jvReg.Preset))" } else { if ($pt) {"Assinatura JV Optimizer (Nunca rodado)"} else {"JV Optimizer Signature (Never run)"} }) ($null -ne $jvReg)

    $planoAtivo = (powercfg /getactivescheme) -join " "
    $planoAlterado = ($planoAtivo -notmatch "381b4222-f694-41f0-9685-ff5bb260df2e")
    Add-CheckSinal $(if ($pt) {"Plano de Energia alterado (diferente do Equilibrado)"} else {"Power Plan changed (non-default Balanced)"}) $planoAlterado

    $vfx = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -ErrorAction SilentlyContinue).VisualFXSetting
    Add-CheckSinal $(if ($pt) {"Efeitos Visuais alterados"} else {"Visual Effects modified"}) ($vfx -eq 2 -or $vfx -eq 3)

    $hiber = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "HibernateEnabled" -ErrorAction SilentlyContinue).HibernateEnabled
    Add-CheckSinal $(if ($pt) {"Hibernacao desativada"} else {"Hibernation disabled"}) ($hiber -eq 0)

    $telem = (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -ErrorAction SilentlyContinue).AllowTelemetry
    Add-CheckSinal $(if ($pt) {"Telemetria reduzida no Registro"} else {"Telemetry reduced in Registry"}) ($telem -eq 0)

    $faxSvc = Get-Service -Name "Fax" -ErrorAction SilentlyContinue
    Add-CheckSinal $(if ($pt) {"Servicos secundarios ajustados (Fax/DiagTrack)"} else {"Secondary services tweaked (Fax/DiagTrack)"}) ($null -eq $faxSvc -or $faxSvc.StartType -eq "Disabled" -or $faxSvc.StartType -eq "Manual")

    $bgApps = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -ErrorAction SilentlyContinue).GlobalUserDisabled
    Add-CheckSinal $(if ($pt) {"Apps em Segundo Plano bloqueados"} else {"Background Apps disabled"}) ($bgApps -eq 1)

    $hags = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -ErrorAction SilentlyContinue).HwSchMode
    Add-CheckSinal $(if ($pt) {"Agendamento de GPU (HAGS) alterado"} else {"Hardware GPU Scheduling (HAGS) modified"}) ($null -ne $hags)

    $dnsServers = (Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
    $dnsCustom = ($dnsServers -contains "1.1.1.1" -or $dnsServers -contains "8.8.8.8" -or $dnsServers -contains "9.9.9.9")
    Add-CheckSinal $(if ($pt) {"DNS Customizado ou Tweaks de Rede"} else {"Custom DNS or Network Tweaks"}) $dnsCustom

    $copilotPkg = Get-AppxPackage -Name "*Copilot*" -ErrorAction SilentlyContinue
    Add-CheckSinal $(if ($pt) {"Bloatwares nativos removidos"} else {"Built-in Bloatware removed"}) ($null -eq $copilotPkg)

$wuPol = Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -ErrorAction SilentlyContinue
Add-CheckSinal $(if ($pt) {"Politicas do Windows Update alteradas"} else {"Windows Update policies modified"}) ($null -ne $wuPol)
    $drivers = Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue |
        Where-Object {
            $_.DeviceClass -in @("DISPLAY","NET","MEDIA","SCSIADAPTER") -and
            $_.DeviceName -and
            $_.DeviceName -notmatch "WAN Miniport|Microsoft|Generic|Root|Virtual|Remote|Debug|Print|Hid|Bluetooth" -and
            $_.DriverProviderName -ne "Microsoft"
        } | Select-Object DeviceClass, DeviceName, DriverVersion, DriverDate -Unique | Select-Object -First 8

    foreach ($drv in $drivers) {
        $cat = switch ($drv.DeviceClass) {
            "DISPLAY"     { if ($pt) {"[Video / GPU]"} else {"[Video / GPU]"} }
            "NET"         { if ($pt) {"[Rede / LAN]"}  else {"[Network]"} }
            "MEDIA"       { if ($pt) {"[Audio]"}       else {"[Audio]"} }
            "SCSIADAPTER" { if ($pt) {"[Storage]"}     else {"[Storage]"} }
            default       { "[Driver]" }
        }
        $dataFmt = if ($drv.DriverDate) { ([DateTime]$drv.DriverDate).ToString("dd/MM/yyyy") } else { "N/A" }
        $corDrv = if ($drv.DriverDate -and ([DateTime]$drv.DriverDate) -lt (Get-Date).AddYears(-2)) { "#FACC15" } else { "#CBD5E1" }
        Add-LinhaInfo $panelDrivers "$cat $($drv.DeviceName):" "v$($drv.DriverVersion)  ($dataFmt)" $corDrv $(if ($pt) {"Drivers em amarelo tem mais de 2 anos e podem ter atualizacao."} else {"Drivers in yellow are over 2 years old and may have updates."})
    }

}
$infoRoot.FindName("BtnInfoRefresh").Add_Click({ Carregar-DadosAbaInfo })
$infoRoot.FindName("BtnInfoWinUpd").Add_Click({ Start-Process "ms-settings:windowsupdate-optionalupdates" })
$infoRoot.FindName("BtnInfoBattery").Add_Click({
$repPath = "$env:TEMP\jv_battery_report.html"
powercfg /batteryreport /output $repPath | Out-Null
if (Test-Path $repPath) { Start-Process $repPath }
})
$global:CallbacksIdiomaModulos += {
param($lang)
$pt = ($lang -eq "PT")
$infoRoot.FindName("TxtAlertaDriverTitulo").Text = if ($pt) { "ALERTA: Dispositivos sem driver ou com erro detectados!" } else { "ALERT: Devices with missing or faulty drivers detected!" }
$infoRoot.FindName("BtnInfoRefresh").Content     = if ($pt) { "Atualizar Leitura" } else { "Refresh Scan" }
$infoRoot.FindName("BtnInfoWinUpd").Content      = if ($pt) { "Verificar Drivers no Windows Update" } else { "Check Drivers in Windows Update" }
$infoRoot.FindName("BtnInfoBattery").Content     = if ($pt) { "Gerar Relatorio de Bateria" } else { "Generate Battery Report" }
$infoRoot.FindName("SecSistema").Text            = if ($pt) { "SISTEMA, BIOS E SEGURANCA" } else { "SYSTEM, BIOS & SECURITY" }
$infoRoot.FindName("SecHardware").Text           = if ($pt) { "HARDWARE, MEMORIA E ARMAZENAMENTO" } else { "HARDWARE, MEMORY & STORAGE" }
$infoRoot.FindName("SecOtimPrev").Text           = if ($pt) { "DETECTOR DE OTIMIZACOES ANTERIORES (11 INDICADORES)" } else { "PREVIOUS OPTIMIZATION DETECTOR (11 INDICATORS)" }
$infoRoot.FindName("SecDrivers").Text            = if ($pt) { "DRIVERS PRINCIPAIS (VERSAO E DATA)" } else { "KEY DRIVERS (VERSION & DATE)" }
Carregar-DadosAbaInfo
}
Carregar-DadosAbaInfo
