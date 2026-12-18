# ==============================================================================
# MODULO: tab_bloat.ps1 (ABA BLOAT - REMOVEDOR DE APPS NATIVOS, EDGE & ONEDRIVE)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$bloatXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <TextBlock Text="COMPONENTES PESADOS DO SISTEMA (EDGE, ONEDRIVE &amp; XBOX)" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="BloatEdgeDebloat" Foreground="#FACC15" Content="Debloat do Microsoft Edge (Desativa barra lateral, compras e telemetria sem apagar o navegador)" Margin="0,4"/>
        <CheckBox Name="BloatOneDrive" Foreground="#FACC15" Content="Desinstalar Microsoft OneDrive Completo (Remove processo, pasta e icone lateral)" Margin="0,6"/>
        <CheckBox Name="BloatXbox" Foreground="#FACC15" Content="Remover Xbox App &amp; Game Bar (Aviso: desativa login/jogos do Xbox Game Pass)" Margin="0,6"/>
        <CheckBox Name="BloatWidgets" Foreground="#FACC15" Content="Remover Windows Web Experience Pack (Widgets e Noticias da Barra)" Margin="0,6"/>
        <CheckBox Name="BloatEdgeFull" Foreground="#F87171" Content="DESINSTALAR Microsoft Edge Completo (Forca remocao total e bloqueia reinstalacao)" Margin="0,6"/>
    </StackPanel>

    <Grid Margin="0,0,0,4">
        <TextBlock Text="APPS PRE-INSTALADOS DO WINDOWS (SAFEGUARD ATIVO: STORE &amp; CODECS PROTEGIDOS)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" VerticalAlignment="Center"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
            <Button Name="BtnBloatMarkSafe" Content="Marcar Todos os Seguros" Padding="8,3" FontSize="11" Margin="0,0,6,0"/>
            <Button Name="BtnBloatClear" Content="Desmarcar Tudo" Padding="8,3" FontSize="11"/>
        </StackPanel>
    </Grid>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>

    <WrapPanel Name="PanelBloatApps" Margin="0,0,0,14"/>

    <Border Background="#232C42" Height="1" Margin="0,4,0,10"/>
    <StackPanel Orientation="Horizontal">
        <Button Name="BtnBloatRemove" Content="REMOVER BLOATWARE SELECIONADO" Background="#8B0000" BorderBrush="#F87171" Padding="14,7" FontSize="12.5" Margin="0,0,10,0"/>
        <Button Name="BtnBloatRestore" Content="Restaurar Apps Padrao da Store" Background="#1E2538" Padding="12,7" FontSize="12"/>
    </StackPanel>
</StackPanel>
"@
$bloatReader = New-Object System.Xml.XmlNodeReader $bloatXaml
$bloatRoot = [Windows.Markup.XamlReader]::Load($bloatReader)
$gridAlvo.Children.Add($bloatRoot) | Out-Null

$panelBloatApps = $bloatRoot.FindName("PanelBloatApps")

# Safeguard Essencial: Nunca permitir remocao de pacotes criticos do sistema
$pacotesProtegidos = @("WindowsStore", "DesktopAppInstaller", "WindowsTerminal", "HEVCVideoExtension", "WebpImageExtension", "WindowsCalculator", "VCLibs", "UI.Xaml")

$listaUwpBloat = @(
    @{ Nome = "Cortana";                  Pkg = "Microsoft.549981C3F5F10";              Safe = $true },
    @{ Nome = "Clima (MSN Weather)";      Pkg = "Microsoft.BingWeather";                Safe = $true },
    @{ Nome = "Noticias (MSN News)";      Pkg = "Microsoft.BingNews";                   Safe = $true },
    @{ Nome = "Bing Search";              Pkg = "Microsoft.BingSearch";                 Safe = $true },
    @{ Nome = "Mapas (Windows Maps)";     Pkg = "Microsoft.WindowsMaps";                Safe = $true },
    @{ Nome = "Gravador de Voz";          Pkg = "Microsoft.WindowsSoundRecorder";       Safe = $true },
    @{ Nome = "Filmes e TV";              Pkg = "Microsoft.ZuneVideo";                  Safe = $true },
    @{ Nome = "Groove / Media Player";    Pkg = "Microsoft.ZuneMusic";                  Safe = $true },
    @{ Nome = "Dicas (Get Started)";      Pkg = "Microsoft.Getstarted";                 Safe = $true },
    @{ Nome = "Obter Ajuda (Get Help)";   Pkg = "Microsoft.GetHelp";                    Safe = $true },
    @{ Nome = "Solitaire Collection";     Pkg = "Microsoft.MicrosoftSolitaireCollection"; Safe = $true },
    @{ Nome = "Skype";                    Pkg = "Microsoft.SkypeApp";                   Safe = $true },
    @{ Nome = "Microsoft Teams Pessoal";  Pkg = "MicrosoftTeams";                       Safe = $true },
    @{ Nome = "Office Hub (My Office)";   Pkg = "Microsoft.MicrosoftOfficeHub";         Safe = $true },
    @{ Nome = "Paint 3D";                 Pkg = "Microsoft.MSPaint";                    Safe = $true },
    @{ Nome = "Vincular ao Celular";      Pkg = "Microsoft.YourPhone";                  Safe = $true },
    @{ Nome = "Pessoas (People)";         Pkg = "Microsoft.People";                     Safe = $true },
    @{ Nome = "Feedback Hub";             Pkg = "Microsoft.WindowsFeedbackHub";         Safe = $true },
    @{ Nome = "Clipchamp (Editor Video)"; Pkg = "Clipchamp.Clipchamp";                  Safe = $true },
    @{ Nome = "Sticky Notes (Notas)";     Pkg = "Microsoft.MicrosoftStickyNotes";       Safe = $false }
)

$global:ChecksBloatUwp = @()

foreach ($item in $listaUwpBloat) {
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Content = $item.Nome
    $cb.Foreground = if ($item.Safe) { "#F1F5F9" } else { "#FACC15" }
    $cb.Width = 245
    $cb.Margin = "0,5,10,5"
    $panelBloatApps.Children.Add($cb) | Out-Null
    $global:ChecksBloatUwp += [PSCustomObject]@{ Nome = $item.Nome; Pkg = $item.Pkg; Safe = $item.Safe; CheckBox = $cb }
}

$bloatRoot.FindName("BtnBloatMarkSafe").Add_Click({
    foreach ($u in $global:ChecksBloatUwp) { if ($u.Safe) { $u.CheckBox.IsChecked = $true } }
})

$bloatRoot.FindName("BtnBloatClear").Add_Click({
    foreach ($u in $global:ChecksBloatUwp) { $u.CheckBox.IsChecked = $false }
    $bloatRoot.FindName("BloatEdgeDebloat").IsChecked = $false
    $bloatRoot.FindName("BloatOneDrive").IsChecked = $false
    $bloatRoot.FindName("BloatXbox").IsChecked = $false
    $bloatRoot.FindName("BloatWidgets").IsChecked = $false
    $bloatRoot.FindName("BloatEdgeFull").IsChecked = $false
})
$bloatRoot.FindName("BtnBloatRemove").Add_Click({
    if ($global:Window.FindName("ChkRestore").IsChecked) {
        $txtStatus.Text = "Criando Ponto de Restauracao antes de remover bloatware..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        Checkpoint-Computer -Description "JV Optimizer Bloat Backup" -RestorePointType "MODIFY_SETTINGS" -ErrorAction SilentlyContinue
    }

    if ($bloatRoot.FindName("BloatEdgeDebloat").IsChecked) {
        $txtStatus.Text = "Aplicando Debloat no Microsoft Edge..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        if (-not (Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge")) { New-Item "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force | Out-Null }
        Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "HubsSidebarEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "EdgeShoppingAssistantEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "ShowRecommendationsEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "BackgroundModeEnabled" -Value 0 -Type DWord -Force
    }

    if ($bloatRoot.FindName("BloatOneDrive").IsChecked) {
        $txtStatus.Text = "Desinstalando Microsoft OneDrive..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        Stop-Process -Name "OneDrive" -Force -ErrorAction SilentlyContinue
        $odSetup64 = "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
        $odSetup32 = "$env:SystemRoot\System32\OneDriveSetup.exe"
        if (Test-Path $odSetup64) { Start-Process $odSetup64 "/uninstall" -Wait -WindowStyle Hidden }
        elseif (Test-Path $odSetup32) { Start-Process $odSetup32 "/uninstall" -Wait -WindowStyle Hidden }
        Set-ItemProperty "HKCU:\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" -Name "System.IsPinnedToNameSpaceTree" -Value 0 -ErrorAction SilentlyContinue
    }

    if ($bloatRoot.FindName("BloatXbox").IsChecked) {
        $txtStatus.Text = "Removendo Xbox App & Game Bar..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        Get-AppxPackage -AllUsers *Xbox* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
        Get-AppxProvisionedPackage -Online | Where-Object { $_.PackageName -like "*Xbox*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
    }

    if ($bloatRoot.FindName("BloatWidgets").IsChecked) {
        $txtStatus.Text = "Removendo Widgets (Web Experience Pack)..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        Get-AppxPackage -AllUsers *WebExperience* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
    }

    if ($bloatRoot.FindName("BloatEdgeFull").IsChecked) {
        $txtStatus.Text = "Desinstalando Microsoft Edge completo..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        Stop-Process -Name "msedge" -Force -ErrorAction SilentlyContinue
        $edgeSetup = Get-ChildItem "C:\Program Files (x86)\Microsoft\Edge\Application\*\Installer\setup.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($edgeSetup) {
            Start-Process $edgeSetup.FullName -ArgumentList "--uninstall --system-level --verbose-logging --force-uninstall" -Wait -WindowStyle Hidden
        }
        if (-not (Test-Path "HKLM:\SOFTWARE\Microsoft\EdgeUpdate")) { New-Item "HKLM:\SOFTWARE\Microsoft\EdgeUpdate" -Force | Out-Null }
        Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\EdgeUpdate" -Name "DoNotUpdateToEdgeWithChromium" -Value 1 -Type DWord -Force
    }

    foreach ($app in ($global:ChecksBloatUwp | Where-Object { $_.CheckBox.IsChecked })) {
        $protegido = $false
        foreach ($p in $pacotesProtegidos) { if ($app.Pkg -like "*$p*") { $protegido = $true } }
        if (-not $protegido) {
            $txtStatus.Text = "Removendo $($app.Nome)..."
            $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
            Get-AppxPackage -AllUsers "*$($app.Pkg)*" | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
            Get-AppxProvisionedPackage -Online | Where-Object { $_.PackageName -like "*$($app.Pkg)*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
        }
    }

    $txtStatus.Text = "Limpeza de Bloatware concluida com sucesso!"
})

$bloatRoot.FindName("BtnBloatRestore").Add_Click({
    $txtStatus.Text = "Reinstalando pacotes padrao da Microsoft Store (aguarde)..."
    $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Get-AppxPackage -AllUsers Microsoft.WindowsStore | ForEach-Object {
        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
    }
    $txtStatus.Text = "Microsoft Store e registro de pacotes padrao restaurados!"
})

if (-not $global:IsAdmin) {
    $bloatRoot.FindName("BtnBloatRemove").IsEnabled = $false
    $bloatRoot.FindName("BtnBloatRestore").IsEnabled = $false
}
