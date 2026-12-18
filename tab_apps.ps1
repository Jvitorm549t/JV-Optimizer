# ==============================================================================
# MODULO: tab_apps.ps1 (ABA APPS - INSTALADOR WINGET & CHOCOLATEY)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$appsXaml = @"
<Grid xmlns="$u1" xmlns:x="$u2" Margin="4">
    <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="260"/>
    </Grid.ColumnDefinitions>

    <ScrollViewer Grid.Column="0" VerticalScrollBarVisibility="Auto" Margin="0,0,14,0">
        <StackPanel Name="PanelCategoriasApps"/>
    </ScrollViewer>

    <Border Grid.Column="1" Background="#171D2B" BorderBrush="#232C42" BorderThickness="1" CornerRadius="6" Padding="14" VerticalAlignment="Top">
        <StackPanel>
            <TextBlock Text="ACOES (ACTIONS)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,8"/>
            <Button Name="BtnAppInstall" Content="Instalar / Atualizar Selecionados" Background="#00008B" BorderBrush="#60A5FA" Margin="0,0,0,6"/>
            <Button Name="BtnAppUninstall" Content="Desinstalar Selecionados" Margin="0,0,0,6"/>
            <Button Name="BtnAppUpgradeAll" Content="Atualizar TODOS os Apps" Margin="0,0,0,14"/>

            <TextBlock Text="GERENCIADOR (PACKAGE MANAGER)" Foreground="#74C0FC" FontWeight="Bold" FontSize="11.5" Margin="0,0,0,6"/>
            <RadioButton Name="RbWinGet" Content="WinGet (Padrao Microsoft)" Foreground="#F1F5F9" IsChecked="True" Margin="0,0,0,5" Cursor="Hand"/>
            <RadioButton Name="RbChoco" Content="Chocolatey (Open-Source)" Foreground="#F1F5F9" Margin="0,0,0,14" Cursor="Hand"/>

            <TextBlock Text="SELECAO E FILTROS" Foreground="#74C0FC" FontWeight="Bold" FontSize="11.5" Margin="0,0,0,8"/>
            <Border Background="#121621" BorderBrush="#232C42" BorderThickness="1" CornerRadius="4" Padding="8,6" Margin="0,0,0,8">
                <TextBlock Name="TxtAppsCount" Text="Apps Selecionados: 0" Foreground="#4ADE80" FontWeight="Bold" FontSize="12" HorizontalAlignment="Center"/>
            </Border>
            <Button Name="BtnAppClear" Content="Limpar Selecao" Margin="0,0,0,6"/>
            <Button Name="BtnAppCollapse" Content="Recolher Categorias" Margin="0,0,0,6"/>
            <Button Name="BtnAppExpand" Content="Expandir Categorias" Margin="0,0,0,6"/>
            <CheckBox Name="ChkOnlyInstalled" Content="Mostrar Apenas Instalados" Foreground="#FACC15" Margin="0,6,0,0"/>
        </StackPanel>
    </Border>
</Grid>
"@
$appsReader = New-Object System.Xml.XmlNodeReader $appsXaml
$appsRoot = [Windows.Markup.XamlReader]::Load($appsReader)
$gridAlvo.Children.Add($appsRoot) | Out-Null

$panelCats      = $appsRoot.FindName("PanelCategoriasApps")
$txtAppsCount   = $appsRoot.FindName("TxtAppsCount")
$rbWinGet       = $appsRoot.FindName("RbWinGet")
$rbChoco        = $appsRoot.FindName("RbChoco")
$chkOnlyInst    = $appsRoot.FindName("ChkOnlyInstalled")

$catalogoApps = @(
    @{ Cat = "NAVEGADORES"; Apps = @(
        @{ Nome = "Brave Browser";         WinGet = "Brave.Brave";                     Choco = "brave";             Exe = "brave.exe" },
        @{ Nome = "Google Chrome";         WinGet = "Google.Chrome";                   Choco = "googlechrome";      Exe = "chrome.exe" },
        @{ Nome = "Mozilla Firefox";       WinGet = "Mozilla.Firefox";                 Choco = "firefox";           Exe = "firefox.exe" },
        @{ Nome = "Opera GX";              WinGet = "Opera.OperaGX";                   Choco = "opera-gx";          Exe = "opera.exe" }
    )},
    @{ Cat = "JOGOS, EMULADORES & COMUNICACAO"; Apps = @(
        @{ Nome = "Steam";                 WinGet = "Valve.Steam";                     Choco = "steam";             Exe = "steam.exe" },
        @{ Nome = "Epic Games Launcher";   WinGet = "EpicGames.EpicGamesLauncher";     Choco = "epicgameslauncher"; Exe = "EpicGamesLauncher.exe" },
        @{ Nome = "Discord";               WinGet = "Discord.Discord";                 Choco = "discord";           Exe = "Discord.exe" },
        @{ Nome = "BlueStacks 5";          WinGet = "BlueStack.BlueStacks";            Choco = "bluestacks";        Exe = "HD-Player.exe" }
    )},
    @{ Cat = "UTILITARIOS ESSENCIAIS"; Apps = @(
        @{ Nome = "7-Zip";                 WinGet = "7zip.7zip";                       Choco = "7zip";              Exe = "7zFM.exe" },
        @{ Nome = "WinRAR";                WinGet = "RARLab.WinRAR";                   Choco = "winrar";            Exe = "WinRAR.exe" },
        @{ Nome = "Notepad++";             WinGet = "Notepad++.Notepad++";             Choco = "notepadplusplus";   Exe = "notepad++.exe" },
        @{ Nome = "Everything (Busca)";    WinGet = "voidtools.Everything";            Choco = "everything";        Exe = "Everything.exe" },
        @{ Nome = "Revo Uninstaller";      WinGet = "RevoUninstaller.RevoUninstaller"; Choco = "revo-uninstaller";  Exe = "RevoUnin.exe" },
        @{ Nome = "WizTree (Espaco SSD)";  WinGet = "AntibodySoftware.WizTree";        Choco = "wiztree";           Exe = "WizTree64.exe" }
    )},
    @{ Cat = "MONITORAMENTO, HARDWARE & RUNTIMES"; Apps = @(
        @{ Nome = "MSI Afterburner";       WinGet = "Guru3D.Afterburner";              Choco = "msiafterburner";    Exe = "MSIAfterburner.exe" },
        @{ Nome = "HWiNFO64";              WinGet = "REALiX.HWiNFO";                   Choco = "hwinfo";            Exe = "HWiNFO64.exe" },
        @{ Nome = "CPU-Z";                 WinGet = "CPUID.CPU-Z";                     Choco = "cpu-z";             Exe = "cpuz.exe" },
        @{ Nome = "GPU-Z";                 WinGet = "TechPowerUp.GPU-Z";               Choco = "gpu-z";             Exe = "GPU-Z.exe" },
        @{ Nome = "Visual C++ All-in-One"; WinGet = "abbodi1406.vcredist";             Choco = "vcredist-all";      Exe = "" },
        @{ Nome = ".NET Desktop Runtime 8";WinGet = "Microsoft.DotNet.DesktopRuntime.8";Choco = "dotnet-desktopruntime"; Exe = "" }
    )},
    @{ Cat = "MIDIA & GRAVACAO"; Apps = @(
        @{ Nome = "VLC Media Player";      WinGet = "VideoLAN.VLC";                    Choco = "vlc";               Exe = "vlc.exe" },
        @{ Nome = "OBS Studio";            WinGet = "OBSProject.OBSStudio";            Choco = "obs-studio";        Exe = "obs64.exe" },
        @{ Nome = "Spotify";               WinGet = "Spotify.Spotify";                 Choco = "spotify";           Exe = "Spotify.exe" },
        @{ Nome = "qBittorrent";           WinGet = "qBittorrent.qBittorrent";         Choco = "qbittorrent";       Exe = "qbittorrent.exe" }
    )}
)

$global:ListaCheckApps = @()
$global:ListaExpandersApps = @()

foreach ($grupo in $catalogoApps) {
    $exp = New-Object System.Windows.Controls.Expander
    $exp.Header = $grupo.Cat
    $exp.IsExpanded = $true
    $exp.Foreground = "#74C0FC"
    $exp.FontWeight = "Bold"
    $exp.FontSize = 12
    $exp.Margin = "0,0,0,10"

    $stackItens = New-Object System.Windows.Controls.StackPanel
    $stackItens.Margin = "14,6,0,4"

    foreach ($app in $grupo.Apps) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $app.Nome
        $cb.Foreground = "#F1F5F9"
        $cb.FontWeight = "Normal"
        $cb.FontSize = 12.5
        $cb.Margin = "0,4"
        $cb.Add_Click({
            $qtd = ($global:ListaCheckApps | Where-Object { $_.CheckBox.IsChecked }).Count
            $txtAppsCount.Text = "Apps Selecionados: $qtd"
        })
        $stackItens.Children.Add($cb) | Out-Null
        $global:ListaCheckApps += [PSCustomObject]@{
            Nome = $app.Nome; WinGet = $app.WinGet; Choco = $app.Choco; Exe = $app.Exe; CheckBox = $cb
        }
    }

    $exp.Content = $stackItens
    $panelCats.Children.Add($exp) | Out-Null
    $global:ListaExpandersApps += $exp
}
function Garantir-Gerenciador([string]$tipo) {
    if ($tipo -eq "WinGet") {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            $txtStatus.Text = "Reparando/Registrando WinGet no Windows..."
            $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
            Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction SilentlyContinue
        }
        return [bool](Get-Command winget -ErrorAction SilentlyContinue)
    } else {
        if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
            $txtStatus.Text = "Instalando Chocolatey automaticamente..."
            $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
            Set-ExecutionPolicy Bypass -Scope Process -Force
            [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
            Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org'))
        }
        return [bool](Get-Command choco -ErrorAction SilentlyContinue)
    }
}

function Executar-OperacaoApps([string]$acao) {
    $usarWinGet = [bool]$rbWinGet.IsChecked
    $mgrNome = if ($usarWinGet) { "WinGet" } else { "Chocolatey" }

    if (-not (Garantir-Gerenciador $mgrNome)) {
        $txtStatus.Text = "Erro: Nao foi possivel iniciar o $mgrNome neste PC."
        return
    }

    if ($acao -eq "UpgradeAll") {
        $txtStatus.Text = "Atualizando TODOS os programas via $mgrNome (aguarde)..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        if ($usarWinGet) {
            Start-Process "winget" -ArgumentList "upgrade --all --silent --accept-package-agreements --accept-source-agreements" -Wait -WindowStyle Hidden
        } else {
            Start-Process "choco" -ArgumentList "upgrade all -y" -Wait -WindowStyle Hidden
        }
        $txtStatus.Text = "Todos os aplicativos foram atualizados via $mgrNome!"
        return
    }

    $selecionados = $global:ListaCheckApps | Where-Object { $_.CheckBox.IsChecked }
    if (-not $selecionados) {
        $txtStatus.Text = "Nenhum aplicativo selecionado na lista."
        return
    }

    $total = $selecionados.Count
    $atual = 0
    foreach ($item in $selecionados) {
        $atual++
        $txtStatus.Text = "[$atual/$total] $(if($acao -eq 'Install'){'Instalando'}else{'Desinstalando'}) $($item.Nome) via $mgrNome..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)

        if ($usarWinGet) {
            $cmd = if ($acao -eq "Install") { "install" } else { "uninstall" }
            Start-Process "winget" -ArgumentList "$cmd --id $($item.WinGet) -e --silent --accept-package-agreements --accept-source-agreements" -Wait -WindowStyle Hidden
        } else {
            $cmd = if ($acao -eq "Install") { "install" } else { "uninstall" }
            Start-Process "choco" -ArgumentList "$cmd $($item.Choco) -y" -Wait -WindowStyle Hidden
        }
    }

    $txtStatus.Text = "Operacao concluida ($total apps processados via $mgrNome)!"
}
$appsRoot.FindName("BtnAppInstall").Add_Click({ Executar-OperacaoApps "Install" })
$appsRoot.FindName("BtnAppUninstall").Add_Click({ Executar-OperacaoApps "Uninstall" })
$appsRoot.FindName("BtnAppUpgradeAll").Add_Click({ Executar-OperacaoApps "UpgradeAll" })

$appsRoot.FindName("BtnAppClear").Add_Click({
    foreach ($item in $global:ListaCheckApps) { $item.CheckBox.IsChecked = $false }
    $txtAppsCount.Text = "Apps Selecionados: 0"
})

$appsRoot.FindName("BtnAppCollapse").Add_Click({
    foreach ($exp in $global:ListaExpandersApps) { $exp.IsExpanded = $false }
})

$appsRoot.FindName("BtnAppExpand").Add_Click({
    foreach ($exp in $global:ListaExpandersApps) { $exp.IsExpanded = $true }
})

function Filtrar-AppsInstalados([bool]$apenasInstalados) {
    if (-not $apenasInstalados) {
        foreach ($item in $global:ListaCheckApps) { $item.CheckBox.Visibility = "Visible" }
        return
    }
    $txtStatus.Text = "Verificando aplicativos instalados neste PC..."
    $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)

    $regPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    $nomesInstalados = (Get-ItemProperty $regPaths -ErrorAction SilentlyContinue | Select-Object -ExpandProperty DisplayName) -join "`n"

    foreach ($item in $global:ListaCheckApps) {
        $palavraChave = ($item.Nome -split " ")[0]
        $estaInstalado = ($nomesInstalados -match [regex]::Escape($palavraChave))
        $item.CheckBox.Visibility = if ($estaInstalado) { "Visible" } else { "Collapsed" }
    }
    $txtStatus.Text = "Filtro 'Mostrar Apenas Instalados' aplicado."
}

$chkOnlyInst.Add_Checked({ Filtrar-AppsInstalados $true })
$chkOnlyInst.Add_Unchecked({ Filtrar-AppsInstalados $false })

if (-not $global:IsAdmin) {
    $appsRoot.FindName("BtnAppInstall").IsEnabled = $false
    $appsRoot.FindName("BtnAppUninstall").IsEnabled = $false
    $appsRoot.FindName("BtnAppUpgradeAll").IsEnabled = $false
}
