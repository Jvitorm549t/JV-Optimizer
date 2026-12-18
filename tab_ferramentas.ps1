# ==============================================================================
# MODULO: tab_ferramentas.ps1 (ABA FERRAMENTAS - REPARO, DIAGNOSTICO E UTILS)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$ferrXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <TextBlock Text="CENTRAL DE ATALHOS RAPIDOS DO WINDOWS &amp; HARDWARE (1 CLIQUE)" Foreground="#4ADE80" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,16">
        <Button Name="BtnSetDisplay" Content="Tela &amp; Hz (Resolucao)" Background="#00008B" BorderBrush="#60A5FA" Margin="0,0,8,8"/>
        <Button Name="BtnSetGpu" Content="GPU &amp; Elementos Graficos" Background="#00008B" BorderBrush="#60A5FA" Margin="0,0,8,8"/>
        <Button Name="BtnSetSound" Content="Som &amp; Microfone" Margin="0,0,8,8"/>
        <Button Name="BtnSetNet" Content="Adaptadores de Rede" Margin="0,0,8,8"/>
        <Button Name="BtnSetStartup" Content="Apps de Inicializacao" Margin="0,0,8,8"/>
        <Button Name="BtnSetGameMode" Content="Modo de Jogo Windows" Margin="0,0,8,8"/>
        <Button Name="BtnSetStorage" Content="Armazenamento &amp; Disco" Margin="0,0,8,8"/>
        <Button Name="BtnSetPower" Content="Opcoes de Energia (Painel)" Margin="0,0,8,8"/>
    </WrapPanel>

    <TextBlock Text="REPARO PROFUNDO DO WINDOWS &amp; REDE (ADMIN)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,16">
        <Button Name="BtnToolSfc" Content="Reparar Arquivos do Sistema (SFC /SCANNOW)" Margin="0,0,8,8"/>
        <Button Name="BtnToolDism" Content="Reparar Imagem do Windows (DISM /RestoreHealth)" Margin="0,0,8,8"/>
        <Button Name="BtnToolChkdsk" Content="Verificar Saude do Disco (CHKDSK /SCAN)" Margin="0,0,8,8"/>
        <Button Name="BtnToolNetReset" Content="Reset Completo de Rede (Winsock + IP + DNS)" Foreground="#FACC15" Margin="0,0,8,8"/>
    </WrapPanel>

    <TextBlock Text="UTILITARIOS PROFISSIONAIS EXTERNOS (FONTES OFICIAIS)" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,16">
        <Button Name="BtnToolShutup" Content="O&amp;O ShutUp10++ (Privacidade Portatil)" Background="#1C2B99" Margin="0,0,8,8"/>
        <Button Name="BtnToolDdu" Content="DDU (Display Driver Uninstaller)" Margin="0,0,8,8"/>
        <Button Name="BtnToolAutoruns" Content="Autoruns (Sysinternals / Microsoft)" Margin="0,0,8,8"/>
        <Button Name="BtnToolCrystal" Content="CrystalDiskInfo (Saude &amp; Temp do SSD)" Margin="0,0,8,8"/>
    </WrapPanel>

    <TextBlock Text="CONSOLES AVANCADOS &amp; DIAGNOSTICO DO SISTEMA" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,10">
        <Button Name="BtnToolCleanmgr" Content="Limpeza de Disco Windows (cleanmgr)" Background="#1E2538" Margin="0,0,8,8"/>
        <Button Name="BtnToolResmon" Content="Monitor de Recursos (resmon)" Background="#1E2538" Margin="0,0,8,8"/>
        <Button Name="BtnToolDxdiag" Content="Diagnostico DirectX (dxdiag)" Background="#1E2538" Margin="0,0,8,8"/>
        <Button Name="BtnToolDevmgmt" Content="Gerenciador de Dispositivos" Background="#1E2538" Margin="0,0,8,8"/>
        <Button Name="BtnToolMdsched" Content="Testar Memoria RAM (mdsched)" Background="#1E2538" Margin="0,0,8,8"/>
        <Button Name="BtnToolMsinfo" Content="Info Avancada do Sistema (msinfo32)" Background="#1E2538" Margin="0,0,8,8"/>
    </WrapPanel>
</StackPanel>
"@
$ferrReader = New-Object System.Xml.XmlNodeReader $ferrXaml
$ferrRoot = [Windows.Markup.XamlReader]::Load($ferrReader)
$gridAlvo.Children.Add($ferrRoot) | Out-Null

# Atalhos Rapidos do Windows & Hardware (funcionam com ou sem Admin)
$ferrRoot.FindName("BtnSetDisplay").Add_Click({  Start-Process "ms-settings:display" })
$ferrRoot.FindName("BtnSetGpu").Add_Click({      Start-Process "ms-settings:display-advancedgraphics" })
$ferrRoot.FindName("BtnSetSound").Add_Click({    Start-Process "ms-settings:sound" })
$ferrRoot.FindName("BtnSetNet").Add_Click({      Start-Process "ncpa.cpl" })
$ferrRoot.FindName("BtnSetStartup").Add_Click({  Start-Process "ms-settings:startupapps" })
$ferrRoot.FindName("BtnSetGameMode").Add_Click({ Start-Process "ms-settings:gaming-gamemode" })
$ferrRoot.FindName("BtnSetStorage").Add_Click({  Start-Process "ms-settings:storagesense" })
$ferrRoot.FindName("BtnSetPower").Add_Click({    Start-Process "powercfg.cpl" })

function Executar-ComandoTerminal([string]$titulo, [string]$comandoCmd) {
    $txtStatus.Text = "Executando: $titulo (acompanhe na janela aberta)..."
    Start-Process "cmd.exe" -ArgumentList "/k title $titulo && $comandoCmd && echo. && echo === CONCLUIDO! Pode fechar esta janela. ==="
}

$ferrRoot.FindName("BtnToolSfc").Add_Click({
    Executar-ComandoTerminal "JV Optimizer - SFC /SCANNOW" "sfc /scannow"
})

$ferrRoot.FindName("BtnToolDism").Add_Click({
    Executar-ComandoTerminal "JV Optimizer - DISM RestoreHealth" "DISM /Online /Cleanup-Image /RestoreHealth"
})

$ferrRoot.FindName("BtnToolChkdsk").Add_Click({
    Executar-ComandoTerminal "JV Optimizer - CHKDSK /SCAN" "chkdsk C: /scan"
})

$ferrRoot.FindName("BtnToolNetReset").Add_Click({
    Executar-ComandoTerminal "JV Optimizer - Reset de Rede" "netsh winsock reset && netsh int ip reset && ipconfig /release && ipconfig /renew && ipconfig /flushdns"
})
function Abrir-OuInstalarWinget([string]$nomeTool, [string]$wingetId, [string]$exeBusca) {
    $wingetPkgDir = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages"
    $encontrado = $null
    if (Test-Path $wingetPkgDir) {
        $encontrado = Get-ChildItem -Path "$wingetPkgDir\$wingetId*" -Filter $exeBusca -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    }
    if ($encontrado) {
        $txtStatus.Text = "Abrindo $nomeTool..."
        Start-Process $encontrado.FullName
        return
    }
    $txtStatus.Text = "Baixando e instalando $nomeTool via WinGet oficial..."
    $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Start-Process "winget" -ArgumentList "install --id $wingetId -e --silent --accept-package-agreements --accept-source-agreements" -Wait -WindowStyle Hidden
    if (Test-Path $wingetPkgDir) {
        $encontrado = Get-ChildItem -Path "$wingetPkgDir\$wingetId*" -Filter $exeBusca -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    }
    if ($encontrado) {
        Start-Process $encontrado.FullName
        $txtStatus.Text = "$nomeTool aberto com sucesso!"
    } else {
        $txtStatus.Text = "$nomeTool instalado! Procure no Menu Iniciar."
    }
}

$ferrRoot.FindName("BtnToolShutup").Add_Click({
    $shutupPath = "$env:TEMP\OOSU10.exe"
    if (-not (Test-Path $shutupPath)) {
        $txtStatus.Text = "Baixando O&O ShutUp10++ oficial em %TEMP%..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        try {
            Invoke-WebRequest -Uri "https://oo-software.com" -OutFile $shutupPath -UseBasicParsing -ErrorAction Stop
        } catch {
            $txtStatus.Text = "Erro ao baixar O&O ShutUp10++. Verifique sua conexao."
            return
        }
    }
    $txtStatus.Text = "Abrindo O&O ShutUp10++..."
    Start-Process $shutupPath
})

$ferrRoot.FindName("BtnToolDdu").Add_Click({
    Abrir-OuInstalarWinget "DDU (Display Driver Uninstaller)" "Wagnardsoft.DisplayDriverUninstaller" "Display Driver Uninstaller.exe"
})

$ferrRoot.FindName("BtnToolAutoruns").Add_Click({
    Abrir-OuInstalarWinget "Autoruns (Sysinternals)" "Microsoft.Sysinternals.Autoruns" "Autoruns64.exe"
})

$ferrRoot.FindName("BtnToolCrystal").Add_Click({
    Abrir-OuInstalarWinget "CrystalDiskInfo" "CrystalDewWorld.CrystalDiskInfo" "DiskInfo64.exe"
})

$ferrRoot.FindName("BtnToolCleanmgr").Add_Click({ Start-Process "cleanmgr.exe" })
$ferrRoot.FindName("BtnToolResmon").Add_Click({   Start-Process "resmon.exe" })
$ferrRoot.FindName("BtnToolDxdiag").Add_Click({   Start-Process "dxdiag.exe" })
$ferrRoot.FindName("BtnToolDevmgmt").Add_Click({  Start-Process "devmgmt.msc" })
$ferrRoot.FindName("BtnToolMdsched").Add_Click({  Start-Process "mdsched.exe" })
$ferrRoot.FindName("BtnToolMsinfo").Add_Click({   Start-Process "msinfo32.exe" })

if (-not $global:IsAdmin) {
    $ferrRoot.FindName("BtnToolSfc").IsEnabled = $false
    $ferrRoot.FindName("BtnToolDism").IsEnabled = $false
    $ferrRoot.FindName("BtnToolChkdsk").IsEnabled = $false
    $ferrRoot.FindName("BtnToolNetReset").IsEnabled = $false
}
