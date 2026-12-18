# ==============================================================================
# MODULO: tab_info.ps1 (ABA INFO - DIAGNOSTICO COMPLETO DE HARDWARE E DRIVERS)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$infoXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <Border Name="BoxAlertaDriver" Background="#2B1419" BorderBrush="#F87171" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,14" Visibility="Collapsed">
        <StackPanel>
            <TextBlock Name="TxtAlertaDriverTitulo" Text="ALERTA DE HARDWARE / DRIVER DETECTADO NO GERENCIADOR DE DISPOSITIVOS" Foreground="#F87171" FontWeight="Bold" FontSize="12.5"/>
            <TextBlock Name="TxtAlertaDriverLista" Text="" Foreground="#FECACA" FontSize="11.5" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>
    </Border>

    <WrapPanel Margin="0,0,0,14">
        <Button Name="BtnInfoRefresh" Content="Atualizar Leitura de Hardware" Background="#00008B" BorderBrush="#60A5FA" Margin="0,0,8,6"/>
        <Button Name="BtnInfoWinUpd" Content="Abrir Historico do Windows Update" Margin="0,0,8,6"/>
        <Button Name="BtnInfoBattery" Content="Gerar Relatorio Completo de Bateria (HTML)" Background="#1E2538" Margin="0,0,8,6"/>
    </WrapPanel>

    <TextBlock Name="LblSecSistema" Text="SISTEMA OPERACIONAL &amp; SEGURANCA DO KERNEL" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Name="PainelSistema" Margin="0,0,0,16"/>

    <TextBlock Name="LblSecSinais" Text="STATUS DE SEGURANCA &amp; INTEGRIDADE (TPM / SECURE BOOT / VIRTUALIZACAO)" Foreground="#4ADE80" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <UniformGrid Name="GridSinaisInfo" Columns="2" Margin="0,0,0,16"/>

    <TextBlock Name="LblSecHardware" Text="ESPECIFICACOES DE HARDWARE &amp; ARMAZENAMENTO" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Name="PainelHardware" Margin="0,0,0,16"/>

    <TextBlock Name="LblSecDrivers" Text="ULTIMA EXECUCAO DO JV OPTIMIZER" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Name="PainelDrivers" Margin="0,0,0,10"/>
</StackPanel>
"@
$infoReader = New-Object System.Xml.XmlNodeReader $infoXaml
$infoRoot = [Windows.Markup.XamlReader]::Load($infoReader)
$gridAlvo.Children.Add($infoRoot) | Out-Null

$painelSistema   = $infoRoot.FindName("PainelSistema")
$painelHardware  = $infoRoot.FindName("PainelHardware")
$gridSinais      = $infoRoot.FindName("GridSinaisInfo")
$painelDrivers   = $infoRoot.FindName("PainelDrivers")
$boxAlerta       = $infoRoot.FindName("BoxAlertaDriver")
$txtAlertaLista  = $infoRoot.FindName("TxtAlertaDriverLista")

function Add-LinhaInfo($painel, [string]$chave, [string]$valor, [string]$corValor = "#F1F5F9") {
    $g = New-Object System.Windows.Controls.Grid
    $g.Margin = "0,3"
    $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "235"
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
    $ch = New-Object System.Windows.Controls.CheckBox
    $ch.Content = $texto
    $ch.IsChecked = $ativo
    $ch.IsHitTestVisible = $false
    $ch.Focusable = $false
    $ch.Margin = "0,4,10,4"
    $ch.Foreground = if ($ativo) { "#4ADE80" } else { "#94A3B8" }
    $gridSinais.Children.Add($ch) | Out-Null
}

$global:InfoHwCache = $null

function Obter-CacheHardware([bool]$forcar = $false) {
    if ($global:InfoHwCache -and -not $forcar) { return $global:InfoHwCache }

    $dispErro = Get-CimInstance Win32_PnPEntity -Filter "ConfigManagerErrorCode != 0" -ErrorAction SilentlyContinue
    $os   = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $bios = Get-CimInstance Win32_BIOS -ErrorAction SilentlyContinue
    $bat  = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    $cpu  = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    $cs   = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue | Select-Object -First 1
    $gpus = (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) -join " | "
    $ram  = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    $discos = (Get-PhysicalDisk -ErrorAction SilentlyContinue | ForEach-Object { "$($_.FriendlyName) ($([math]::Round($_.Size/1GB)) GB - $($_.MediaType))" }) -join " | "

    $secReg = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State" -Name "UEFISecureBootEnabled" -ErrorAction SilentlyContinue).UEFISecureBootEnabled
    $tpmOk = $false
    try {
        $t = Get-Tpm -ErrorAction Stop
        if ($t.TpmPresent -and $t.TpmReady) { $tpmOk = $true }
    } catch {
        $tDev = Get-CimInstance Win32_PnPEntity -Filter "Name LIKE '%Trusted Platform Module%'" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($tDev -and $tDev.ConfigManagerErrorCode -eq 0) { $tpmOk = $true }
    }

    $batSaude = $null
    if ($bat) {
        try {
            $full = (Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction Stop | Select-Object -First 1).FullChargedCapacity
            $stat = (Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction Stop | Select-Object -First 1).DesignedCapacity
            if ($stat -gt 0) { $batSaude = [math]::Min(100, [math]::Round(($full / $stat) * 100)) }
        } catch {}
    }

    $global:InfoHwCache = [PSCustomObject]@{
        DispErro   = $dispErro
        OsCaption  = ($os.Caption -replace 'Microsoft ', '')
        BiosStr    = "$($bios.Manufacturer) $($bios.SMBIOSBIOSVersion)"
        TemBat     = ($null -ne $bat)
        BatCarga   = if ($bat) { $bat.EstimatedChargeRemaining } else { 0 }
        BatSaude   = $batSaude
        SecureBoot = ($secReg -eq 1)
        TpmOk      = $tpmOk
        VirtOk     = [bool]($cpu.VirtualizationFirmwareEnabled -or $cs.HypervisorPresent)
        CpuNome    = $cpu.Name.Trim()
        GpuNome    = $gpus
        RamGB      = $ram
        DiscosStr  = $discos
        LastBoot   = $os.LastBootUpTime
    }
    return $global:InfoHwCache
}
function Carregar-DadosAbaInfo([bool]$forcarRefresh = $false) {
    $pt = ($global:IdiomaAtual -eq "PT")
    $painelSistema.Children.Clear()
    $painelHardware.Children.Clear()
    $gridSinais.Children.Clear()
    $painelDrivers.Children.Clear()

    $hw = Obter-CacheHardware $forcarRefresh

    if ($hw.DispErro) {
        $boxAlerta.Visibility = "Visible"
        $txtAlertaLista.Text = ($hw.DispErro | ForEach-Object { "• $($_.Name) (Codigo: $($_.ConfigManagerErrorCode))" }) -join "`n"
    } else {
        $boxAlerta.Visibility = "Collapsed"
    }

    $tipoMaq = if ($hw.TemBat) { if ($pt) { "Notebook (Laptop)" } else { "Laptop (Notebook)" } } else { if ($pt) { "PC de Mesa (Desktop)" } else { "Desktop PC" } }
    $arq = if ($env:PROCESSOR_ARCHITECTURE -match "ARM") { "ARM64" } elseif ([System.Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
    $dispVer = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue).DisplayVersion
    $modoBios = if ($env:firmware_type -eq "UEFI") { "UEFI" } else { "Legacy (MBR)" }

    Add-LinhaInfo $painelSistema (if ($pt){"Tipo de Maquina"}else{"Machine Type"}) $tipoMaq "#4ADE80"
    Add-LinhaInfo $painelSistema (if ($pt){"Sistema Operacional"}else{"Operating System"}) "$($hw.OsCaption) ($dispVer / Build $([System.Environment]::OSVersion.Version.Build)) [$arq]"
    Add-LinhaInfo $painelSistema "BIOS / Firmware" "$($hw.BiosStr) [$modoBios]"

    Add-CheckSinal "Secure Boot (UEFI)" $hw.SecureBoot
    Add-CheckSinal "TPM 2.0" $hw.TpmOk
    Add-CheckSinal (if ($pt){"Virtualizacao (VT-x / AMD-V)"}else{"Virtualization (VT-x / AMD-V)"}) $hw.VirtOk
    Add-CheckSinal (if ($pt){"Modo Administrador Ativo"}else{"Administrator Privileges"}) $global:IsAdmin

    $batStr = if (-not $hw.TemBat) { if ($pt) { "Nao aplicavel (PC de Mesa)" } else { "N/A (Desktop PC)" } }
              elseif ($null -ne $hw.BatSaude) { "$($hw.BatSaude)% ($($hw.BatCarga)%)" }
              else { "$($hw.BatCarga)%" }

    Add-LinhaInfo $painelHardware (if ($pt){"Processador (CPU)"}else{"Processor (CPU)"}) $hw.CpuNome "#74C0FC"
    Add-LinhaInfo $painelHardware (if ($pt){"Placa de Video (GPU)"}else{"Graphics (GPU)"}) $hw.GpuNome "#74C0FC"
    Add-LinhaInfo $painelHardware (if ($pt){"Memoria RAM Total"}else{"Total RAM"}) "$($hw.RamGB) GB"
    Add-LinhaInfo $painelHardware (if ($pt){"Armazenamento (Discos)"}else{"Storage Drives"}) $hw.DiscosStr
    Add-LinhaInfo $painelHardware (if ($pt){"Saude da Bateria"}else{"Battery Health"}) $batStr

    $uptime = (Get-Date) - $hw.LastBoot
    $upStr = "{0}d {1}h {2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes
    Add-LinhaInfo $painelHardware (if ($pt){"Tempo Ligado (Uptime)"}else{"System Uptime"}) $upStr "#FACC15"

    $jvReg = Get-ItemProperty "HKLM:\SOFTWARE\JVOptimizer" -ErrorAction SilentlyContinue
    $ultRun = if ($jvReg.LastRun) { $jvReg.LastRun } else { if ($pt){"Nenhuma execucao registrada ainda"}else{"No runs recorded yet"} }
    Add-LinhaInfo $painelDrivers (if ($pt){"Ultima Otimizacao"}else{"Last Optimization"}) $ultRun "#4ADE80"
}

$infoRoot.FindName("BtnInfoRefresh").Add_Click({
    Carregar-DadosAbaInfo $true
    $txtStatus.Text = if ($global:IdiomaAtual -eq "PT") { "Leitura de hardware atualizada!" } else { "Hardware telemetry refreshed!" }
})

$infoRoot.FindName("BtnInfoWinUpd").Add_Click({ Start-Process "ms-settings:windowsupdate-history" })
$infoRoot.FindName("BtnInfoBattery").Add_Click({
    $rep = "$env:TEMP\battery-report.html"
    powercfg /batteryreport /output $rep | Out-Null
    if (Test-Path $rep) { Start-Process $rep }
})

$global:CallbacksIdiomaModulos += {
    param($lang)
    $pt = ($lang -eq "PT")
    $infoRoot.FindName("BtnInfoRefresh").Content = if ($pt) { "Atualizar Leitura de Hardware" } else { "Refresh Hardware Info" }
    $infoRoot.FindName("BtnInfoWinUpd").Content  = if ($pt) { "Abrir Historico do Windows Update" } else { "Open Windows Update History" }
    $infoRoot.FindName("BtnInfoBattery").Content = if ($pt) { "Gerar Relatorio Completo de Bateria (HTML)" } else { "Generate Battery Report (HTML)" }
    $infoRoot.FindName("LblSecSistema").Text     = if ($pt) { "SISTEMA OPERACIONAL & SEGURANCA DO KERNEL" } else { "OPERATING SYSTEM & KERNEL SECURITY" }
    $infoRoot.FindName("LblSecSinais").Text      = if ($pt) { "STATUS DE SEGURANCA & INTEGRIDADE (TPM / SECURE BOOT / VIRTUALIZACAO)" } else { "SECURITY & INTEGRITY STATUS (TPM / SECURE BOOT / VIRTUALIZATION)" }
    $infoRoot.FindName("LblSecHardware").Text    = if ($pt) { "ESPECIFICACOES DE HARDWARE & ARMAZENAMENTO" } else { "HARDWARE & STORAGE SPECIFICATIONS" }
    $infoRoot.FindName("LblSecDrivers").Text     = if ($pt) { "ULTIMA EXECUCAO DO JV OPTIMIZER" } else { "LAST JV OPTIMIZER RUN" }
    Carregar-DadosAbaInfo $false
}

Carregar-DadosAbaInfo $false
