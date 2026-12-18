# ==============================================================================
# MODULO: tab_desempenho.ps1 (SUPER ABA DESEMPENHO - FPS, PING, GPU & ENERGIA)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$desempXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <TextBlock Text="ATALHOS RAPIDOS DE POTENCIA &amp; DNS (1 CLIQUE)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,14">
        <Button Name="BtnDesPowerGames" Content="Ativar Plano 'JV - Potente &amp; Jogos'" Background="#00008B" BorderBrush="#60A5FA" Margin="0,0,8,6"/>
        <Button Name="BtnDesVfxFast" Content="Visual 'Rapido, Mas Nao Feio' + Mira 1:1" Margin="0,0,8,6"/>
        <Button Name="BtnDesDnsCf" Content="DNS Cloudflare (1.1.1.1 — Menor Ping)" Margin="0,0,8,6"/>
        <Button Name="BtnDesDnsGoogle" Content="DNS Google (8.8.8.8)" Margin="0,0,8,6"/>
        <Button Name="BtnDesDnsAuto" Content="DNS Automatico (DHCP)" Background="#1E2538" Margin="0,0,8,6"/>
    </WrapPanel>

    <TextBlock Text="LIMPEZA, SSD &amp; CORTE DE PESO EM SEGUNDO PLANO" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="DesTempClean" Content="Limpeza Profunda de Temporarios (%TEMP%, Prefetch e Windows Update)" IsChecked="True" Margin="0,4"/>
        <CheckBox Name="DesNtfsSsd" Content="Otimizacao NTFS + TRIM Seguro no SSD" Margin="0,6"/>
        <CheckBox Name="DesStickyKeys" Content="Desativar Teclas de Aderencia (Impede pop-up ao apertar Shift 5x em jogos)" Margin="0,6"/>
        <CheckBox Name="DesHibernate" Foreground="#FACC15" Content="Desativar Hibernacao (Apaga hiberfil.sys e libera GBs no SSD)" Margin="0,6"/>
        <CheckBox Name="DesReservedStor" Foreground="#FACC15" Content="Desativar Armazenamento Reservado (~7 GB livres no SSD)" Margin="0,6"/>
        <CheckBox Name="DesCopilotRecall" Foreground="#FACC15" Content="Bloquear Windows Copilot e Recall (IA) em Segundo Plano" Margin="0,6"/>
        <CheckBox Name="DesBgApps" Foreground="#FACC15" Content="Bloquear Apps da Store e Microsoft Edge em Segundo Plano (StartupBoost)" Margin="0,6"/>
        <CheckBox Name="DesDeliveryP2P" Foreground="#FACC15" Content="Desativar Entrega Otimizada P2P (Evita picos de ping por upload)" Margin="0,6"/>
        <CheckBox Name="DesSearchIdx" Foreground="#FACC15" Content="Desativar Indexacao de Pesquisa (Reduz picos de 100% de disco)" Margin="0,6"/>
        <CheckBox Name="DesServices" Foreground="#FACC15" Content="Otimizar Servicos Secundarios (Preserva Wi-Fi, Audio, Xbox Login e Impressora)" Margin="0,6"/>
    </StackPanel>

    <TextBlock Text="FPS, GPU, REDE &amp; EMULADORES (MAXIMO DESEMPENHO)" Foreground="#F87171" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,10">
        <CheckBox Name="DesNetPower" Foreground="#FB923C" Content="Rede / Wi-Fi sem Economia de Energia + Desativar Teredo" Margin="0,4"/>
        <CheckBox Name="DesGameDvr" Margin="0,6">
            <TextBlock Text="Desativar Game DVR e Gravacao Xbox (Hibrido: Laranja/Vermelho)">
                <TextBlock.Foreground>
                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                        <GradientStop Color="#FB923C" Offset="0.48"/>
                        <GradientStop Color="#F87171" Offset="0.52"/>
                    </LinearGradientBrush>
                </TextBlock.Foreground>
            </TextBlock>
        </CheckBox>
        <CheckBox Name="DesBitlocker" Margin="0,6">
            <TextBlock Text="Desativar Criptografia BitLocker Automatica (Velocidade Maxima no SSD — Hibrido)">
                <TextBlock.Foreground>
                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                        <GradientStop Color="#FB923C" Offset="0.48"/>
                        <GradientStop Color="#F87171" Offset="0.52"/>
                    </LinearGradientBrush>
                </TextBlock.Foreground>
            </TextBlock>
        </CheckBox>
        <CheckBox Name="DesHags" Foreground="#F87171" Content="Ativar Agendamento de GPU Acelerado por Hardware (HAGS)" Margin="0,6"/>
        <CheckBox Name="DesDisableMpo" Foreground="#F87171" Content="Desativar Multi-Plane Overlay (MPO — corrige stuttering NVIDIA/AMD)" Margin="0,6"/>
        <CheckBox Name="DesNagle" Foreground="#F87171" Content="Algoritmo de Nagle (TCPNoDelay para menor latencia online)" Margin="0,6"/>
        <CheckBox Name="DesSvcHost" Foreground="#F87171" Content="Agrupar Processos SvcHost pela RAM Real (Safeguard >= 8 GB)" Margin="0,6"/>
        <CheckBox Name="DesEmulators" Foreground="#F87171" Content="Prioridade Alta de CPU + GPU Dedicada para Emuladores (HD-Player / BlueStacks / LDPlayer)" Margin="0,6"/>
    </StackPanel>
</StackPanel>
"@
$desempReader = New-Object System.Xml.XmlNodeReader $desempXaml
$desempRoot = [Windows.Markup.XamlReader]::Load($desempReader)
$gridAlvo.Children.Add($desempRoot) | Out-Null

function Set-RegDes([string]$path, [string]$name, $value, [string]$type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}

function Add-AcaoDes([string]$ctrlName, [string]$nomeAmigavel, [scriptblock]$apply, [scriptblock]$undo, [string]$dica = "") {
    $cb = $desempRoot.FindName($ctrlName)
    if ($cb) {
        if ($dica) { $cb.ToolTip = $dica }
        $global:AcoesDesempenho += [PSCustomObject]@{
            Nome        = $nomeAmigavel
            CheckBox    = $cb
            ApplyScript = $apply
            UndoScript  = $undo
        }
    }
}

# Botoes Rapidos do Topo (Energia, Visual/Mouse e DNS)
$desempRoot.FindName("BtnDesPowerGames").Add_Click({
    if ($pwrRoot -and $pwrRoot.FindName("BtnPwrGames")) {
        $pwrRoot.FindName("BtnPwrGames").RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
    } else {
        powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
        $txtStatus.Text = "Plano de Alta Performance ativado!"
    }
})

$desempRoot.FindName("BtnDesVfxFast").Add_Click({
    Set-RegDes "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 3
    Set-RegDes "HKCU:\Control Panel\Desktop" "FontSmoothing" "2" "String"
    Set-RegDes "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" "0" "String"
    Set-RegDes "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 0
    Set-RegDes "HKCU:\Control Panel\Mouse" "MouseSpeed" "0" "String"
    Set-RegDes "HKCU:\Control Panel\Mouse" "MouseThreshold1" "0" "String"
    Set-RegDes "HKCU:\Control Panel\Mouse" "MouseThreshold2" "0" "String"
    $txtStatus.Text = "Visual 'Rapido, Mas Nao Feio' + Mira 1:1 sem aceleracao aplicados!"
})

function Definir-DnsAtivo([string[]]$servidores, [string]$label) {
    $adaptadores = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" }
    foreach ($ad in $adaptadores) {
        if ($servidores.Count -eq 0) {
            Set-DnsClientServerAddress -InterfaceIndex $ad.InterfaceIndex -ResetServerAddresses -ErrorAction SilentlyContinue
        } else {
            Set-DnsClientServerAddress -InterfaceIndex $ad.InterfaceIndex -ServerAddresses $servidores -ErrorAction SilentlyContinue
        }
    }
    ipconfig /flushdns | Out-Null
    $txtStatus.Text = "DNS alterado para $label e cache DNS limpo!"
}

$desempRoot.FindName("BtnDesDnsCf").Add_Click({     Definir-DnsAtivo @("1.1.1.1", "1.0.0.1") "Cloudflare (1.1.1.1)" })
$desempRoot.FindName("BtnDesDnsGoogle").Add_Click({ Definir-DnsAtivo @("8.8.8.8", "8.8.4.4") "Google (8.8.8.8)" })
$desempRoot.FindName("BtnDesDnsAuto").Add_Click({   Definir-DnsAtivo @() "Automatico (DHCP)" })

# Acoes de Limpeza, SSD e Segundo Plano
Add-AcaoDes "DesTempClean" "Limpeza de Temporarios (Desempenho)" {
    @("$env:TEMP\*", "C:\Windows\Temp\*", "C:\Windows\Prefetch\*", "C:\Windows\SoftwareDistribution\Download\*") | ForEach-Object {
        Get-ChildItem -Path $_ -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    }
} { }

Add-AcaoDes "DesNtfsSsd" "Otimizacao NTFS + TRIM no SSD (Desempenho)" {
    fsutil behavior set disablelastaccess 1 | Out-Null
    fsutil behavior set disable8dot3 1 | Out-Null
    if (Get-PhysicalDisk -ErrorAction SilentlyContinue | Where-Object { $_.MediaType -eq "SSD" }) { Optimize-Volume -DriveLetter C -ReTrim -ErrorAction SilentlyContinue }
} {
    fsutil behavior set disablelastaccess 0 | Out-Null
    fsutil behavior set disable8dot3 0 | Out-Null
}

Add-AcaoDes "DesStickyKeys" "Desativar Teclas de Aderencia (Desempenho)" {
    Set-RegDes "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "506" "String"
    Set-RegDes "HKCU:\Control Panel\Accessibility\ToggleKeys" "Flags" "58" "String"
} {
    Set-RegDes "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "510" "String"
}

Add-AcaoDes "DesHibernate" "Desativar Hibernacao (Desempenho)" { powercfg -h off | Out-Null } { powercfg -h on | Out-Null }

Add-AcaoDes "DesReservedStor" "Desativar Armazenamento Reservado ~7 GB (Desempenho)" {
    Set-WindowsReservedStorageState -State Disabled -ErrorAction SilentlyContinue
} {
    Set-WindowsReservedStorageState -State Enabled -ErrorAction SilentlyContinue
}

Add-AcaoDes "DesCopilotRecall" "Bloquear Copilot e Recall IA (Desempenho)" {
    Set-RegDes "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
    Set-RegDes "HKCU:\Software\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis" 1
} {
    Set-RegDes "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 0
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 0
}

Add-AcaoDes "DesBgApps" "Bloquear Apps e Edge em 2o Plano (Desempenho)" {
    Set-RegDes "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsRunInBackground" 2
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "BackgroundModeEnabled" 0
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "StartupBoostEnabled" 0
} {
    Set-RegDes "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 0
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "StartupBoostEnabled" 1
}

Add-AcaoDes "DesDeliveryP2P" "Desativar Entrega Otimizada P2P (Desempenho)" {
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" 0
} {
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" 1
}

Add-AcaoDes "DesSearchIdx" "Desativar Indexacao de Pesquisa (Desempenho)" {
    Stop-Service "WSearch" -Force -ErrorAction SilentlyContinue
    Set-Service "WSearch" -StartupType Disabled -ErrorAction SilentlyContinue
} {
    Set-Service "WSearch" -StartupType Automatic -ErrorAction SilentlyContinue
    Start-Service "WSearch" -ErrorAction SilentlyContinue
}

Add-AcaoDes "DesServices" "Otimizar Servicos Secundarios (Desempenho)" {
    @("DiagTrack", "dmwappushservice", "Fax", "MapsBroker", "RetailDemo", "RemoteRegistry") | ForEach-Object {
        Stop-Service $_ -Force -ErrorAction SilentlyContinue
        Set-Service $_ -StartupType Disabled -ErrorAction SilentlyContinue
    }
} {
    @("DiagTrack", "dmwappushservice", "Fax", "MapsBroker") | ForEach-Object { Set-Service $_ -StartupType Manual -ErrorAction SilentlyContinue }
}
Add-AcaoDes "DesNetPower" "Rede / Wi-Fi sem Economia + Desativar Teredo (Desempenho)" {
    netsh interface teredo set state disabled | Out-Null
    Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object { Disable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue }
} {
    netsh interface teredo set state default | Out-Null
    Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object { Enable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue }
}

Add-AcaoDes "DesGameDvr" "Desativar Game DVR e Gravacao Xbox (Desempenho)" {
    Set-RegDes "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0
    Set-RegDes "HKCU:\System\GameConfigStore" "GameDVR_FSEBehaviorMode" 2
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 0
} {
    Set-RegDes "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 1
    Set-RegDes "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 1
}

Add-AcaoDes "DesBitlocker" "Desativar Criptografia BitLocker Automatica (Desempenho)" {
    Set-RegDes "HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker" "PreventDeviceEncryption" 1
    Disable-BitLocker -MountPoint "C:" -ErrorAction SilentlyContinue | Out-Null
} {
    Set-RegDes "HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker" "PreventDeviceEncryption" 0
}

Add-AcaoDes "DesHags" "Agendamento de GPU por Hardware — HAGS (Desempenho)" {
    Set-RegDes "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 2
} {
    Set-RegDes "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 1
}

Add-AcaoDes "DesDisableMpo" "Desativar Multi-Plane Overlay — MPO (Desempenho)" {
    Set-RegDes "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" "OverlayTestMode" 5
} {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue
}

Add-AcaoDes "DesNagle" "Algoritmo de Nagle — TCPNoDelay (Desempenho)" {
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue | ForEach-Object {
        Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    }
} {
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -ErrorAction SilentlyContinue
    }
}

Add-AcaoDes "DesSvcHost" "Agrupar Processos SvcHost pela RAM Real (Desempenho)" {
    $ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).TotalPhysicalMemory / 1GB)
    if ($ramGB -ge 8) {
        Set-RegDes "HKLM:\SYSTEM\CurrentControlSet\Control" "SvcHostSplitThresholdInKB" ([uint32]($ramGB * 1024 * 1024))
    }
} {
    Set-RegDes "HKLM:\SYSTEM\CurrentControlSet\Control" "SvcHostSplitThresholdInKB" 3670016
}

Add-AcaoDes "DesEmulators" "Prioridade Alta + GPU Dedicada para Emuladores (Desempenho)" {
    @("HD-Player.exe", "Bluestacks.exe", "dnplayer.exe") | ForEach-Object {
        Set-RegDes "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$_\PerfOptions" "CpuPriorityClass" 3
    }
    @("C:\Program Files\BlueStacks_nxt\HD-Player.exe", "C:\Program Files\BlueStacks\HD-Player.exe", "C:\Program Files\LDPlayer\LDPlayer9\dnplayer.exe") | ForEach-Object {
        if (Test-Path $_) { Set-RegDes "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences" $_ "GpuPreference=2;" "String" }
    }
} {
    @("HD-Player.exe", "Bluestacks.exe", "dnplayer.exe") | ForEach-Object {
        Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$_" -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if (-not $global:IsAdmin) {
    $desempRoot.FindName("BtnDesPowerGames").IsEnabled = $false
    $desempRoot.FindName("BtnDesDnsCf").IsEnabled = $false
    $desempRoot.FindName("BtnDesDnsGoogle").IsEnabled = $false
    $desempRoot.FindName("BtnDesDnsAuto").IsEnabled = $false
}
