# ==============================================================================
# MODULO: tab_updates.ps1 (ABA ATUALIZACOES - CONTROLE TOTAL DO WINDOWS UPDATE)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$updXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <TextBlock Text="MODOS RAPIDOS DO WINDOWS UPDATE (3 PERFIS)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,14">
        <Button Name="BtnUpdDefault" Content="1. Padrao do Windows (Restaurar Fabrica)" Margin="0,0,8,6"/>
        <Button Name="BtnUpdSecurity" Content="2. Recomendado (Apenas Seguranca + Sem Reinicio Forcado)" Foreground="#FACC15" Margin="0,0,8,6"/>
        <Button Name="BtnUpdPause2050" Content="3. Pausar Tudo ate 2050 (Alto Risco)" Foreground="#F87171" Margin="0,0,8,6"/>
    </WrapPanel>

    <Border Background="#171D2B" BorderBrush="#232C42" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,14">
        <StackPanel>
            <TextBlock Text="STATUS ATUAL DAS POLITICAS DE UPDATE:" Foreground="#94A3B8" FontSize="11" FontWeight="Bold" Margin="0,0,0,4"/>
            <TextBlock Name="TxtUpdStatusAtual" Text="Verificando configuracao atual..." Foreground="#4ADE80" FontSize="12.5" FontWeight="SemiBold"/>
        </StackPanel>
    </Border>

    <TextBlock Text="CONTROLES INDIVIDUAIS &amp; SAFEGUARDS DE DRIVERS" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="ChkUpdNoDrivers" Foreground="#FACC15" Content="Bloquear Instalacao Automatica de Drivers via Windows Update (Protege drivers NVIDIA/AMD)" Margin="0,4"/>
        <CheckBox Name="ChkUpdNoAutoReboot" Foreground="#FACC15" Content="Impedir Reinicializacao Automatica Enquanto Houver Usuario Logado" Margin="0,6"/>
        <CheckBox Name="ChkUpdDeferFeature" Foreground="#FACC15" Content="Adiar Atualizacoes Grandes de Recursos (Feature Updates) por 365 Dias" Margin="0,6"/>
        <CheckBox Name="ChkUpdDeferQuality" Foreground="#FACC15" Content="Adiar Atualizacoes Mensais de Qualidade por 30 Dias (Evita bugs recem-lancados)" Margin="0,6"/>
    </StackPanel>

    <TextBlock Text="MANUTENCAO &amp; LIMPEZA DO WINDOWS UPDATE" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,10">
        <Button Name="BtnUpdCleanCache" Content="Limpar Cache Corrompido do Windows Update (SoftwareDistribution)" Margin="0,0,8,6"/>
        <Button Name="BtnUpdOpenWin" Content="Abrir Windows Update do Sistema" Background="#1E2538" Margin="0,0,8,6"/>
    </WrapPanel>
</StackPanel>
"@
$updReader = New-Object System.Xml.XmlNodeReader $updXaml
$updRoot = [Windows.Markup.XamlReader]::Load($updReader)
$gridAlvo.Children.Add($updRoot) | Out-Null

$txtUpdStatus   = $updRoot.FindName("TxtUpdStatusAtual")
$chkNoDrivers   = $updRoot.FindName("ChkUpdNoDrivers")
$chkNoReboot    = $updRoot.FindName("ChkUpdNoAutoReboot")
$chkDeferFeat   = $updRoot.FindName("ChkDeferFeature")
$chkDeferQual   = $updRoot.FindName("ChkDeferQuality")

function Set-RegUpd([string]$path, [string]$name, $value, [string]$type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}

# Safeguard: Backup das chaves originais antes da primeira alteracao
function Backup-PoliticasWu {
    $bkpDir = "$env:ProgramData\JVOptimizer\WU_Backup"
    if (-not (Test-Path $bkpDir)) {
        New-Item -Path $bkpDir -Force | Out-Null
        reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "$bkpDir\wu_policies.reg" /y 2>$null | Out-Null
    }
}

function Ler-EstadoUpdates {
    $wuPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $auPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
    $uxSet = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"

    $noDrv = (Get-ItemProperty $wuPol -Name "ExcludeWUDriversInQualityUpdate" -ErrorAction SilentlyContinue).ExcludeWUDriversInQualityUpdate
    $chkNoDrivers.IsChecked = ($noDrv -eq 1)

    $noReb = (Get-ItemProperty $auPol -Name "NoAutoRebootWithLoggedOnUsers" -ErrorAction SilentlyContinue).NoAutoRebootWithLoggedOnUsers
    $chkNoReboot.IsChecked = ($noReb -eq 1)

    $defF = (Get-ItemProperty $wuPol -Name "DeferFeatureUpdatesPeriodInDays" -ErrorAction SilentlyContinue).DeferFeatureUpdatesPeriodInDays
    $chkDeferFeat.IsChecked = ($defF -ge 365)

    $defQ = (Get-ItemProperty $wuPol -Name "DeferQualityUpdatesPeriodInDays" -ErrorAction SilentlyContinue).DeferQualityUpdatesPeriodInDays
    $chkDeferQual.IsChecked = ($defQ -ge 30)

    $pauseEnd = (Get-ItemProperty $uxSet -Name "PauseUpdatesExpiryTime" -ErrorAction SilentlyContinue).PauseUpdatesExpiryTime
    if ($pauseEnd -like "2050*") {
        $txtUpdStatus.Text = "PAUSADO ATE 2050 (Todas as atualizacoes bloqueadas)"
        $txtUpdStatus.Foreground = "#F87171"
    } elseif ($noDrv -eq 1 -or $defF -ge 365) {
        $txtUpdStatus.Text = "MODO RECOMENDADO ATIVO (Apenas Seguranca / Drivers Protegidos)"
        $txtUpdStatus.Foreground = "#FACC15"
    } else {
        $txtUpdStatus.Text = "PADRAO DO WINDOWS (Atualizacoes automaticas normais)"
        $txtUpdStatus.Foreground = "#4ADE80"
    }
}

$updRoot.FindName("BtnUpdDefault").Add_Click({
    Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Recurse -Force -ErrorAction SilentlyContinue
    $ux = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
    if (Test-Path $ux) {
        Remove-ItemProperty $ux -Name "PauseUpdatesExpiryTime" -ErrorAction SilentlyContinue
        Remove-ItemProperty $ux -Name "PauseFeatureUpdatesEndTime" -ErrorAction SilentlyContinue
        Remove-ItemProperty $ux -Name "PauseQualityUpdatesEndTime" -ErrorAction SilentlyContinue
    }
    Set-Service "wuauserv" -StartupType Manual -ErrorAction SilentlyContinue
    Start-Service "wuauserv" -ErrorAction SilentlyContinue
    Ler-EstadoUpdates
    $txtStatus.Text = "Windows Update restaurado para o padrao de fabrica!"
})
$updReader = New-Object System.Xml.XmlNodeReader $updXaml
$updRoot = [Windows.Markup.XamlReader]::Load($updReader)
$gridAlvo.Children.Add($updRoot) | Out-Null

$txtUpdStatus   = $updRoot.FindName("TxtUpdStatusAtual")
$chkNoDrivers   = $updRoot.FindName("ChkUpdNoDrivers")
$chkNoReboot    = $updRoot.FindName("ChkUpdNoAutoReboot")
$chkDeferFeat   = $updRoot.FindName("ChkDeferFeature")
$chkDeferQual   = $updRoot.FindName("ChkDeferQuality")

function Set-RegUpd([string]$path, [string]$name, $value, [string]$type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}

# Safeguard: Backup das chaves originais antes da primeira alteracao
function Backup-PoliticasWu {
    $bkpDir = "$env:ProgramData\JVOptimizer\WU_Backup"
    if (-not (Test-Path $bkpDir)) {
        New-Item -Path $bkpDir -Force | Out-Null
        reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "$bkpDir\wu_policies.reg" /y 2>$null | Out-Null
    }
}

function Ler-EstadoUpdates {
    $wuPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $auPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
    $uxSet = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"

    $noDrv = (Get-ItemProperty $wuPol -Name "ExcludeWUDriversInQualityUpdate" -ErrorAction SilentlyContinue).ExcludeWUDriversInQualityUpdate
    $chkNoDrivers.IsChecked = ($noDrv -eq 1)

    $noReb = (Get-ItemProperty $auPol -Name "NoAutoRebootWithLoggedOnUsers" -ErrorAction SilentlyContinue).NoAutoRebootWithLoggedOnUsers
    $chkNoReboot.IsChecked = ($noReb -eq 1)

    $defF = (Get-ItemProperty $wuPol -Name "DeferFeatureUpdatesPeriodInDays" -ErrorAction SilentlyContinue).DeferFeatureUpdatesPeriodInDays
    $chkDeferFeat.IsChecked = ($defF -ge 365)

    $defQ = (Get-ItemProperty $wuPol -Name "DeferQualityUpdatesPeriodInDays" -ErrorAction SilentlyContinue).DeferQualityUpdatesPeriodInDays
    $chkDeferQual.IsChecked = ($defQ -ge 30)

    $pauseEnd = (Get-ItemProperty $uxSet -Name "PauseUpdatesExpiryTime" -ErrorAction SilentlyContinue).PauseUpdatesExpiryTime
    if ($pauseEnd -like "2050*") {
        $txtUpdStatus.Text = "PAUSADO ATE 2050 (Todas as atualizacoes bloqueadas)"
        $txtUpdStatus.Foreground = "#F87171"
    } elseif ($noDrv -eq 1 -or $defF -ge 365) {
        $txtUpdStatus.Text = "MODO RECOMENDADO ATIVO (Apenas Seguranca / Drivers Protegidos)"
        $txtUpdStatus.Foreground = "#FACC15"
    } else {
        $txtUpdStatus.Text = "PADRAO DO WINDOWS (Atualizacoes automaticas normais)"
        $txtUpdStatus.Foreground = "#4ADE80"
    }
}

$updRoot.FindName("BtnUpdDefault").Add_Click({
    Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Recurse -Force -ErrorAction SilentlyContinue
    $ux = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
    if (Test-Path $ux) {
        Remove-ItemProperty $ux -Name "PauseUpdatesExpiryTime" -ErrorAction SilentlyContinue
        Remove-ItemProperty $ux -Name "PauseFeatureUpdatesEndTime" -ErrorAction SilentlyContinue
        Remove-ItemProperty $ux -Name "PauseQualityUpdatesEndTime" -ErrorAction SilentlyContinue
    }
    Set-Service "wuauserv" -StartupType Manual -ErrorAction SilentlyContinue
    Start-Service "wuauserv" -ErrorAction SilentlyContinue
    Ler-EstadoUpdates
    $txtStatus.Text = "Windows Update restaurado para o padrao de fabrica!"
})
$updRoot.FindName("BtnUpdSecurity").Add_Click({
    Backup-PoliticasWu
    $wu = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $au = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
    Set-RegUpd $wu "ExcludeWUDriversInQualityUpdate" 1
    Set-RegUpd $wu "DeferFeatureUpdates" 1
    Set-RegUpd $wu "DeferFeatureUpdatesPeriodInDays" 365
    Set-RegUpd $wu "DeferQualityUpdates" 1
    Set-RegUpd $wu "DeferQualityUpdatesPeriodInDays" 30
    Set-RegUpd $au "NoAutoRebootWithLoggedOnUsers" 1
    Set-RegUpd $au "AUOptions" 3
    Ler-EstadoUpdates
    $txtStatus.Text = "Modo Recomendado aplicado: Apenas seguranca + drivers protegidos!"
})

$updRoot.FindName("BtnUpdPause2050").Add_Click({
    Backup-PoliticasWu
    $ux = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
    Set-RegUpd $ux "FlightSettingsMaxPauseDays" 9500
    Set-RegUpd $ux "PauseFeatureUpdatesStartTime" "2024-01-01T00:00:00Z" "String"
    Set-RegUpd $ux "PauseFeatureUpdatesEndTime" "2050-01-01T00:00:00Z" "String"
    Set-RegUpd $ux "PauseQualityUpdatesStartTime" "2024-01-01T00:00:00Z" "String"
    Set-RegUpd $ux "PauseQualityUpdatesEndTime" "2050-01-01T00:00:00Z" "String"
    Set-RegUpd $ux "PauseUpdatesExpiryTime" "2050-01-01T00:00:00Z" "String"
    Ler-EstadoUpdates
    $txtStatus.Text = "Windows Update pausado ate o ano 2050!"
})

$chkNoDrivers.Add_Checked({   Backup-PoliticasWu; Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ExcludeWUDriversInQualityUpdate" 1; Ler-EstadoUpdates })
$chkNoDrivers.Add_Unchecked({ Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ExcludeWUDriversInQualityUpdate" 0; Ler-EstadoUpdates })

$chkNoReboot.Add_Checked({    Backup-PoliticasWu; Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoRebootWithLoggedOnUsers" 1; Ler-EstadoUpdates })
$chkNoReboot.Add_Unchecked({  Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoRebootWithLoggedOnUsers" 0; Ler-EstadoUpdates })

$chkDeferFeat.Add_Checked({
    Backup-PoliticasWu
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdates" 1
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdatesPeriodInDays" 365
    Ler-EstadoUpdates
})
$chkDeferFeat.Add_Unchecked({
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdates" 0
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdatesPeriodInDays" 0
    Ler-EstadoUpdates
})

$chkDeferQual.Add_Checked({
    Backup-PoliticasWu
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferQualityUpdates" 1
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferQualityUpdatesPeriodInDays" 30
    Ler-EstadoUpdates
})
$chkDeferQual.Add_Unchecked({
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferQualityUpdates" 0
    Set-RegUpd "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferQualityUpdatesPeriodInDays" 0
    Ler-EstadoUpdates
})

$updRoot.FindName("BtnUpdCleanCache").Add_Click({
    $txtStatus.Text = "Limpando cache de downloads do Windows Update..."
    $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Stop-Service "wuauserv" -Force -ErrorAction SilentlyContinue
    Stop-Service "bits" -Force -ErrorAction SilentlyContinue
    Remove-Item "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
    Start-Service "bits" -ErrorAction SilentlyContinue
    Start-Service "wuauserv" -ErrorAction SilentlyContinue
    $txtStatus.Text = "Cache do Windows Update limpo com sucesso!"
})

$updRoot.FindName("BtnUpdOpenWin").Add_Click({ Start-Process "ms-settings:windowsupdate" })

if (-not $global:IsAdmin) {
    $updRoot.FindName("BtnUpdDefault").IsEnabled = $false
    $updRoot.FindName("BtnUpdSecurity").IsEnabled = $false
    $updRoot.FindName("BtnUpdPause2050").IsEnabled = $false
    $updRoot.FindName("BtnUpdCleanCache").IsEnabled = $false
}

Ler-EstadoUpdates
