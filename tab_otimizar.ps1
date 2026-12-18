# ==============================================================================
# MODULO: tab_otimizar.ps1 (ABA OTIMIZAR - LIMPEZA, SSD, PRIVACIDADE E SERVICOS)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$otimXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <TextBlock Text="NORMAL: LIMPEZA SEGURA &amp; SSD (100% SEGURO)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="OptTempClean" Content="Limpeza Profunda de Temporarios (%TEMP%, Prefetch e Cache Windows Update)" IsChecked="True" Margin="0,4"/>
        <CheckBox Name="OptDnsFlush" Content="Limpar Cache DNS do Windows (ipconfig /flushdns)" IsChecked="True" Margin="0,6"/>
        <CheckBox Name="OptNtfsSsd" Content="Otimizacao NTFS no SSD (Desativar Ultimo Acesso e Nomes 8.3 para poupar SSD)" Margin="0,6"/>
        <CheckBox Name="OptStickyKeys" Content="Desativar Teclas de Aderencia (Impede pop-up ao apertar Shift 5 vezes em jogos)" Margin="0,6"/>
        <CheckBox Name="OptPreferIpv4" Content="Preferir IPv4 sobre IPv6 (Evita atrasos de resolucao DNS em operadoras locais)" Margin="0,6"/>
    </StackPanel>

    <TextBlock Text="AMARELO: PRIVACIDADE, IA &amp; SEGUNDO PLANO (SE NECESSARIO)" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="OptHibernate" Foreground="#FACC15" Content="Desativar Hibernacao (Apaga hiberfil.sys e libera GBs no SSD — desliga Fast Startup)" Margin="0,4"/>
        <CheckBox Name="OptReservedStor" Foreground="#FACC15" Content="Desativar Armazenamento Reservado do Windows (Libera ~7 GB ocultos no SSD)" Margin="0,6"/>
        <CheckBox Name="OptWpbt" Foreground="#FACC15" Content="Bloquear Injecao de Bloatware pela Placa-Mae / BIOS (WPBT)" Margin="0,6"/>
        <CheckBox Name="OptConsumerFeat" Foreground="#FACC15" Content="Bloquear Instalacao Automatica de Apps Patrocinados (ConsumerFeatures)" Margin="0,6"/>
        <CheckBox Name="OptTelemetry" Foreground="#FACC15" Content="Cortar Telemetria, ID de Propaganda e Sugestoes no Menu Iniciar" Margin="0,6"/>
        <CheckBox Name="OptActivityHist" Foreground="#FACC15" Content="Desativar Historico de Atividades e Sincronizacao na Nuvem (Activity History)" Margin="0,6"/>
        <CheckBox Name="OptCopilotRecall" Foreground="#FACC15" Content="Bloquear Windows Copilot, Recall e Capturas de IA em Segundo Plano" Margin="0,6"/>
        <CheckBox Name="OptLocation" Foreground="#FACC15" Content="Desativar Rastreamento de Localizacao do Dispositivo (Location Tracking)" Margin="0,6"/>
        <CheckBox Name="OptWer" Foreground="#FACC15" Content="Desativar Relatorios de Erros do Windows (Impede travamento ao fechar apps)" Margin="0,6"/>
        <CheckBox Name="OptStorageSense" Foreground="#FACC15" Content="Desativar Sensor de Armazenamento Automatico (Evita varreduras de disco jogando)" Margin="0,6"/>
        <CheckBox Name="OptBgApps" Foreground="#FACC15" Content="Bloquear Apps da Store e Microsoft Edge em Segundo Plano (StartupBoost)" Margin="0,6"/>
        <CheckBox Name="OptDeliveryP2P" Foreground="#FACC15" Content="Desativar Entrega Otimizada P2P (Impede Windows de usar seu upload para updates)" Margin="0,6"/>
        <CheckBox Name="OptRemoteAssist" Foreground="#FACC15" Content="Desativar Assistencia Remota e Compartilhamento Legado" Margin="0,6"/>
        <CheckBox Name="OptNotifTips" Foreground="#FACC15" Content="Cortar Dicas, Notificacoes e Anuncios da Tela de Bloqueio" Margin="0,6"/>
        <CheckBox Name="OptSearchIdx" Foreground="#FACC15" Content="Desativar Indexacao de Pesquisa (Windows Search — reduz uso de disco em 100%)" Margin="0,6"/>
        <CheckBox Name="OptServices" Foreground="#FACC15" Content="Otimizar Servicos Secundarios (Preserva Wi-Fi, Audio, Xbox Login e Impressora)" Margin="0,6"/>
    </StackPanel>

    <TextBlock Text="LARANJA / VERMELHO / HIBRIDO: REDE, GPU &amp; EMULADORES" Foreground="#FB923C" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,10">
        <CheckBox Name="OptNetPower" Foreground="#FB923C" Content="Evitar Economia de Energia na Placa de Rede / Wi-Fi + Desativar Teredo" Margin="0,4"/>
        <CheckBox Name="OptGameDvr" Margin="0,6">
            <TextBlock Text="Desativar Game DVR e Gravacao em Segundo Plano do Xbox (Hibrido: Laranja/Vermelho)">
                <TextBlock.Foreground>
                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                        <GradientStop Color="#FB923C" Offset="0.48"/>
                        <GradientStop Color="#F87171" Offset="0.52"/>
                    </LinearGradientBrush>
                </TextBlock.Foreground>
            </TextBlock>
        </CheckBox>
        <CheckBox Name="OptBitlocker" Margin="0,6">
            <TextBlock Text="Desativar Criptografia BitLocker Automatica (Velocidade Maxima no SSD — Hibrido: Laranja/Vermelho)">
                <TextBlock.Foreground>
                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                        <GradientStop Color="#FB923C" Offset="0.48"/>
                        <GradientStop Color="#F87171" Offset="0.52"/>
                    </LinearGradientBrush>
                </TextBlock.Foreground>
            </TextBlock>
        </CheckBox>
        <CheckBox Name="OptHags" Foreground="#F87171" Content="Ativar Agendamento de GPU Acelerado por Hardware (HAGS)" Margin="0,6"/>
        <CheckBox Name="OptDisableMpo" Foreground="#F87171" Content="Desativar Multi-Plane Overlay (MPO — corrige piscadas e stuttering NVIDIA/AMD)" Margin="0,6"/>
        <CheckBox Name="OptNagle" Foreground="#F87171" Content="Otimizacao de Rede / Algoritmo de Nagle (TCPNoDelay para menor ping)" Margin="0,6"/>
        <CheckBox Name="OptSvcHost" Foreground="#F87171" Content="Agrupar Processos SvcHost pela RAM Real (Derruba processos no Gerenciador)" Margin="0,6"/>
        <CheckBox Name="OptEmulators" Foreground="#F87171" Content="Prioridade Alta de CPU + GPU Dedicada para Emuladores (HD-Player / BlueStacks)" Margin="0,6"/>
    </StackPanel>
</StackPanel>
"@
$otimReader = New-Object System.Xml.XmlNodeReader $otimXaml
$otimRoot = [Windows.Markup.XamlReader]::Load($otimReader)
$gridAlvo.Children.Add($otimRoot) | Out-Null

function Set-RegOtim([string]$path, [string]$name, $value, [string]$type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}

function Add-AcaoOtim([string]$ctrlName, [string]$nomeAmigavel, [scriptblock]$apply, [scriptblock]$undo, [string]$dica = "") {
    $cb = $otimRoot.FindName($ctrlName)
    if ($cb) {
        if ($dica) { $cb.ToolTip = $dica }
        $global:AcoesOtimizar += [PSCustomObject]@{
            Nome        = $nomeAmigavel
            CheckBox    = $cb
            ApplyScript = $apply
            UndoScript  = $undo
        }
    }
}

function Ler-EstadoOtimizar {
    $hib = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "HibernateEnabled" -ErrorAction SilentlyContinue).HibernateEnabled
    if ($hib -eq 0) { $otimRoot.FindName("OptHibernate").IsChecked = $true }

    $tel = (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -ErrorAction SilentlyContinue).AllowTelemetry
    if ($tel -eq 0) { $otimRoot.FindName("OptTelemetry").IsChecked = $true }

    $cop = (Get-ItemProperty "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -ErrorAction SilentlyContinue).TurnOffWindowsCopilot
    if ($cop -eq 1) { $otimRoot.FindName("OptCopilotRecall").IsChecked = $true }

    $bg = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -ErrorAction SilentlyContinue).GlobalUserDisabled
    if ($bg -eq 1) { $otimRoot.FindName("OptBgApps").IsChecked = $true }

    $dvr = (Get-ItemProperty "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -ErrorAction SilentlyContinue).GameDVR_Enabled
    if ($dvr -eq 0) { $otimRoot.FindName("OptGameDvr").IsChecked = $true }

    $hags = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -ErrorAction SilentlyContinue).HwSchMode
    if ($hags -eq 2) { $otimRoot.FindName("OptHags").IsChecked = $true }

    $mpo = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue).OverlayTestMode
    if ($mpo -eq 5) { $otimRoot.FindName("OptDisableMpo").IsChecked = $true }
}

Add-AcaoOtim "OptTempClean" "Limpeza de Temporarios" {
    $pastas = @("$env:TEMP\*", "C:\Windows\Temp\*", "C:\Windows\Prefetch\*", "C:\Windows\SoftwareDistribution\Download\*")
    foreach ($p in $pastas) {
        Get-ChildItem -Path $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    }
} { } "Remove lixo acumulado ignorando com seguranca arquivos que estejam em uso pelo Windows."

Add-AcaoOtim "OptDnsFlush" "Limpar Cache DNS" {
    ipconfig /flushdns | Out-Null
} { } "Renova o cache de enderecos de internet para corrigir sites lentos."

Add-AcaoOtim "OptNtfsSsd" "Otimizacao NTFS no SSD" {
    fsutil behavior set disablelastaccess 1 | Out-Null
    fsutil behavior set disable8dot3 1 | Out-Null
    $isSsd = (Get-PhysicalDisk -ErrorAction SilentlyContinue | Where-Object { $_.MediaType -eq "SSD" })
    if ($isSsd) { Optimize-Volume -DriveLetter C -ReTrim -ErrorAction SilentlyContinue }
} {
    fsutil behavior set disablelastaccess 0 | Out-Null
    fsutil behavior set disable8dot3 0 | Out-Null
} "Acelera leitura de pastas e aplica TRIM seguro se detectar SSD."

Add-AcaoOtim "OptStickyKeys" "Desativar Teclas de Aderencia" {
    Set-RegOtim "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "506" "String"
    Set-RegOtim "HKCU:\Control Panel\Accessibility\ToggleKeys" "Flags" "58" "String"
} {
    Set-RegOtim "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "510" "String"
    Set-RegOtim "HKCU:\Control Panel\Accessibility\ToggleKeys" "Flags" "62" "String"
} "Impede que o Windows minimize seu jogo se voce apertar Shift 5 vezes."

Add-AcaoOtim "OptPreferIpv4" "Preferir IPv4 sobre IPv6" {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" "DisabledComponents" 32
} {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" "DisabledComponents" 0
} "Prioriza conexoes IPv4 mantendo IPv6 funcional para evitar engasgos de DNS."
Add-AcaoOtim "OptHibernate" "Desativar Hibernacao" {
    powercfg -h off | Out-Null
} {
    powercfg -h on | Out-Null
} "Apaga o arquivo oculto hiberfil.sys e libera GBs no SSD (desativa a Inicializacao Rapida)."

Add-AcaoOtim "OptReservedStor" "Desativar Armazenamento Reservado (~7 GB)" {
    Set-WindowsReservedStorageState -State Disabled -ErrorAction SilentlyContinue
} {
    Set-WindowsReservedStorageState -State Enabled -ErrorAction SilentlyContinue
} "Libera cerca de 7 GB ocultos que o Windows reserva para atualizacoes futuras."

Add-AcaoOtim "OptWpbt" "Bloquear Bloatware da Placa-Mae (WPBT)" {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" "DisableWpbtExecution" 1
} {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" "DisableWpbtExecution" 0
} "Impede a BIOS/placa-mae de instalar utilitarios de fabrica automaticamente ao formatar."

Add-AcaoOtim "OptConsumerFeat" "Bloquear Apps Patrocinados (ConsumerFeatures)" {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" 1
} {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" 0
} "Impede o Windows de baixar sozinho jogos e apps patrocinados no Menu Iniciar."

Add-AcaoOtim "OptTelemetry" "Cortar Telemetria e Propaganda" {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 0
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 0
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338388Enabled" 0
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SystemPaneSuggestionsEnabled" 0
} {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 1
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 1
} "Bloqueia coleta de telemetria e sugestoes de apps no Menu Iniciar."

Add-AcaoOtim "OptActivityHist" "Desativar Historico de Atividades" {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "UploadUserActivities" 0
} {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed" 1
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities" 1
} "Impede o Windows de registrar historico de apps e arquivos abertos."

Add-AcaoOtim "OptCopilotRecall" "Bloquear Copilot e Recall (IA)" {
    Set-RegOtim "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
    Set-RegOtim "HKCU:\Software\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis" 1
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis" 1
} {
    Set-RegOtim "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 0
    Set-RegOtim "HKCU:\Software\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis" 0
} "Desativa Copilot e capturas de IA em segundo plano para poupar RAM."

Add-AcaoOtim "OptLocation" "Desativar Rastreamento de Localizacao" {
    Set-RegOtim "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" "Value" "Deny" "String"
} {
    Set-RegOtim "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" "Value" "Allow" "String"
} "Impede o Windows e aplicativos de rastrearem sua localizacao geografica."

Add-AcaoOtim "OptWer" "Desativar Relatorios de Erros (WER)" {
    Set-RegOtim "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" "Disabled" 1
} {
    Set-RegOtim "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" "Disabled" 0
} "Evita travamentos ao fechar programas que falharam."

Add-AcaoOtim "OptStorageSense" "Desativar Sensor de Armazenamento" {
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" "01" 0
} {
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" "01" 1
} "Impede varreduras automaticas de disco em segundo plano enquanto voce joga."

Add-AcaoOtim "OptBgApps" "Bloquear Apps e Edge em 2o Plano" {
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsRunInBackground" 2
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "BackgroundModeEnabled" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "StartupBoostEnabled" 0
} {
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsRunInBackground" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "BackgroundModeEnabled" 1
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "StartupBoostEnabled" 1
} "Impede apps da Store e o Microsoft Edge de ficarem abertos ocultos consumindo RAM."

Add-AcaoOtim "OptDeliveryP2P" "Desativar Entrega Otimizada P2P" {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" 0
} {
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" 1
} "Impede o Windows de usar seu upload para distribuir atualizacoes na internet (evita picos de ping)."

Add-AcaoOtim "OptRemoteAssist" "Desativar Assistencia Remota" {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance" "fAllowToGetHelp" 0
} {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance" "fAllowToGetHelp" 1
} "Fecha recursos legados de ajuda remota e poupa memoria."

Add-AcaoOtim "OptNotifTips" "Cortar Dicas e Anuncios Tela Bloqueio" {
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "RotatingLockScreenOverlayEnabled" 0
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338389Enabled" 0
} {
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "RotatingLockScreenOverlayEnabled" 1
    Set-RegOtim "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338389Enabled" 1
} "Remove dicas, propagandas e sugestoes da Tela de Bloqueio."

Add-AcaoOtim "OptSearchIdx" "Desativar Indexacao de Pesquisa" {
    Stop-Service "WSearch" -Force -ErrorAction SilentlyContinue
    Set-Service "WSearch" -StartupType Disabled -ErrorAction SilentlyContinue
} {
    Set-Service "WSearch" -StartupType Automatic -ErrorAction SilentlyContinue
    Start-Service "WSearch" -ErrorAction SilentlyContinue
} "Desliga o servico Windows Search para eliminar picos de 100% de disco."

Add-AcaoOtim "OptServices" "Otimizar Servicos Secundarios" {
    $servicosAlvo = @("DiagTrack", "dmwappushservice", "Fax", "MapsBroker", "RetailDemo", "RemoteRegistry")
    foreach ($svc in $servicosAlvo) {
        Stop-Service $svc -Force -ErrorAction SilentlyContinue
        Set-Service $svc -StartupType Disabled -ErrorAction SilentlyContinue
    }
} {
    $servicosAlvo = @("DiagTrack", "dmwappushservice", "Fax", "MapsBroker")
    foreach ($svc in $servicosAlvo) {
        Set-Service $svc -StartupType Manual -ErrorAction SilentlyContinue
    }
} "Desativa telemetria, Fax e mapas offline preservando Wi-Fi, Audio, Xbox Login e Impressora."
Add-AcaoOtim "OptNetPower" "Rede sem Economia de Energia + Desativar Teredo" {
    netsh interface teredo set state disabled | Out-Null
    Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object {
        Disable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue
    }
} {
    netsh interface teredo set state default | Out-Null
    Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object {
        Enable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue
    }
} "Evita picos de ping desligando economia de energia do adaptador de rede e tuneis Teredo (aumenta consumo em notebooks)."

Add-AcaoOtim "OptGameDvr" "Desativar Game DVR e Gravacao Xbox" {
    Set-RegOtim "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0
    Set-RegOtim "HKCU:\System\GameConfigStore" "GameDVR_FSEBehaviorMode" 2
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 0
} {
    Set-RegOtim "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 1
    Set-RegOtim "HKCU:\System\GameConfigStore" "GameDVR_FSEBehaviorMode" 0
    Set-RegOtim "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 1
} "Aumenta estabilidade de FPS e reduz input lag (desativa gravacao automatica de clipes da Xbox Game Bar)."

Add-AcaoOtim "OptBitlocker" "Desativar Criptografia BitLocker Automatica" {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker" "PreventDeviceEncryption" 1
    Disable-BitLocker -MountPoint "C:" -ErrorAction SilentlyContinue | Out-Null
} {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker" "PreventDeviceEncryption" 0
} "Extrai velocidade maxima de escrita do SSD (desativa criptografia automatica em notebooks)."

Add-AcaoOtim "OptHags" "Agendamento de GPU por Hardware (HAGS)" {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 2
} {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 1
} "Transfere fila de renderizacao direto para a GPU (recomendado para GTX 10 / RTX / RX 5000+)."

Add-AcaoOtim "OptDisableMpo" "Desativar Multi-Plane Overlay (MPO)" {
    Set-RegOtim "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" "OverlayTestMode" 5
} {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue
} "Corrige piscadas de tela, tela preta e stuttering em placas NVIDIA e AMD."

Add-AcaoOtim "OptNagle" "Algoritmo de Nagle (TCPNoDelay)" {
    $ifaces = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue
    foreach ($if in $ifaces) {
        Set-ItemProperty -Path $if.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $if.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    }
} {
    $ifaces = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue
    foreach ($if in $ifaces) {
        Remove-ItemProperty -Path $if.PSPath -Name "TcpAckFrequency" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $if.PSPath -Name "TCPNoDelay" -ErrorAction SilentlyContinue
    }
} "Envia pacotes de rede imediatamente sem aguardar acumulo, reduzindo latencia em jogos online."

Add-AcaoOtim "OptSvcHost" "Agrupar Processos SvcHost pela RAM Real" {
    $ramBytes = (Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).TotalPhysicalMemory
    $ramGB = [math]::Round($ramBytes / 1GB)
    if ($ramGB -ge 8) {
        $ramKB = [uint32]($ramGB * 1024 * 1024)
        Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control" "SvcHostSplitThresholdInKB" $ramKB
    }
} {
    Set-RegOtim "HKLM:\SYSTEM\CurrentControlSet\Control" "SvcHostSplitThresholdInKB" 3670016
} "Safeguard ativo: so agrupa servicos se houver 8 GB+ de RAM, reduzindo drasticamente processos no Gerenciador."

Add-AcaoOtim "OptEmulators" "Prioridade Alta + GPU Dedicada para Emuladores" {
    $exes = @("HD-Player.exe", "Bluestacks.exe", "dnplayer.exe")
    foreach ($e in $exes) {
        Set-RegOtim "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$e\PerfOptions" "CpuPriorityClass" 3
    }
    $caminhosGpu = @(
        "C:\Program Files\BlueStacks_nxt\HD-Player.exe",
        "C:\Program Files\BlueStacks\HD-Player.exe",
        "C:\Program Files\LDPlayer\LDPlayer9\dnplayer.exe"
    )
    foreach ($c in $caminhosGpu) {
        if (Test-Path $c) {
            Set-RegOtim "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences" $c "GpuPreference=2;" "String"
        }
    }
} {
    $exes = @("HD-Player.exe", "Bluestacks.exe", "dnplayer.exe")
    foreach ($e in $exes) {
        Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$e" -Recurse -Force -ErrorAction SilentlyContinue
    }
} "Forca prioridade alta de CPU e placa de video dedicada no Registro para BlueStacks e LDPlayer."

Ler-EstadoOtimizar
