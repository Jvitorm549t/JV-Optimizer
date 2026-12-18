# ==============================================================================
# MODULO: tab_auto.ps1 (ABA AUTO - PRESETS INTELIGENTES DE 1 CLIQUE)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$autoXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <Border Name="BannerTipoMaquina" Background="#171D2B" BorderBrush="#2A3580" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,14">
        <StackPanel Orientation="Horizontal">
            <TextBlock Text="HARDWARE DETECTADO: " Foreground="#94A3B8" FontWeight="Bold" FontSize="12"/>
            <TextBlock Name="TxtTipoMaquina" Text="Analisando..." Foreground="#4ADE80" FontWeight="Bold" FontSize="12"/>
        </StackPanel>
    </Border>

    <TextBlock Text="ESCOLHA UM PRESET AUTOMATICO (MARCA AS OPCOES IDEAIS NAS ABAS)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,10"/>

    <Border Background="#171D2B" BorderBrush="#232C42" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,8">
        <Grid>
            <StackPanel Margin="0,0,140,0">
                <TextBlock Text="1. Seguro / Escritorio (100% Branco)" Foreground="#F8FAFC" FontWeight="Bold" FontSize="13"/>
                <TextBlock Text="Limpeza de temporarios, cache DNS, otimizacao NTFS/SSD e teclas de aderencia. Zero risco." Foreground="#94A3B8" FontSize="11.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
            </StackPanel>
            <Button Name="BtnPresetSafe" Content="Aplicar Preset" Width="125" HorizontalAlignment="Right" VerticalAlignment="Center"/>
        </Grid>
    </Border>

    <Border Background="#171D2B" BorderBrush="#232C42" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,8">
        <Grid>
            <StackPanel Margin="0,0,140,0">
                <TextBlock Text="2. Equilibrado — Recomendado (Branco + Amarelo)" Foreground="#FACC15" FontWeight="Bold" FontSize="13"/>
                <TextBlock Text="Tudo do Seguro + corte de telemetria, Copilot/Recall, apps em 2o plano, Edge StartupBoost, WPBT e servicos." Foreground="#94A3B8" FontSize="11.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
            </StackPanel>
            <Button Name="BtnPresetBalanced" Content="Aplicar Preset" Width="125" HorizontalAlignment="Right" VerticalAlignment="Center"/>
        </Grid>
    </Border>

    <Border Background="#171D2B" BorderBrush="#232C42" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,8">
        <Grid>
            <StackPanel Margin="0,0,140,0">
                <TextBlock Text="3. Gamer / Competitivo — FPS &amp; Ping Maximo" Foreground="#F87171" FontWeight="Bold" FontSize="13"/>
                <TextBlock Text="Tudo do Equilibrado + Game DVR off, HAGS, MPO off, Nagle (TCPNoDelay), SvcHost agrupado e Emuladores." Foreground="#94A3B8" FontSize="11.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
            </StackPanel>
            <Button Name="BtnPresetGamer" Content="Aplicar Preset" Background="#00008B" BorderBrush="#60A5FA" Width="125" HorizontalAlignment="Right" VerticalAlignment="Center"/>
        </Grid>
    </Border>

    <Border Background="#171D2B" BorderBrush="#232C42" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,8">
        <Grid>
            <StackPanel Margin="0,0,140,0">
                <TextBlock Text="4. Notebook / Bateria (Safeguard Termico Ativo)" Foreground="#FB923C" FontWeight="Bold" FontSize="13"/>
                <TextBlock Text="Otimizacao completa preservando hibernacao, economia de energia Wi-Fi e temperaturas baixas." Foreground="#94A3B8" FontSize="11.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
            </StackPanel>
            <Button Name="BtnPresetLaptop" Content="Aplicar Preset" Width="125" HorizontalAlignment="Right" VerticalAlignment="Center"/>
        </Grid>
    </Border>
</StackPanel>
"@
$autoReader = New-Object System.Xml.XmlNodeReader $autoXaml
$autoRoot = [Windows.Markup.XamlReader]::Load($autoReader)
$gridAlvo.Children.Add($autoRoot) | Out-Null

$txtTipoMaquina = $autoRoot.FindName("TxtTipoMaquina")
$temBateria = [bool](Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)

if ($temBateria) {
    $txtTipoMaquina.Text = "NOTEBOOK DETECTADO (Safeguard Termico e de Bateria Ativo)"
    $txtTipoMaquina.Foreground = "#FB923C"
} else {
    $txtTipoMaquina.Text = "PC DESKTOP DETECTADO (Sem restricoes de bateria)"
    $txtTipoMaquina.Foreground = "#4ADE80"
}

function Aplicar-ListaPreset([string[]]$nomesControles, [string]$nomePreset) {
    if (-not $otimRoot) {
        $txtStatus.Text = "Erro: Aba Otimizar nao carregada."
        return
    }

    # Desmarca todas as caixas de Otimizar primeiro
    foreach ($item in $global:AcoesOtimizar) {
        $item.CheckBox.IsChecked = $false
    }

    # Marca apenas as opcoes do Preset escolhido
    $marcados = 0
    foreach ($ctrl in $nomesControles) {
        $cb = $otimRoot.FindName($ctrl)
        if ($cb) {
            $cb.IsChecked = $true
            $marcados++
        }
    }

    $txtStatus.Text = "Preset '$nomePreset' aplicado ($marcados opcoes marcadas)! Clique em OTIMIZAR AGORA."
    $global:Window.FindName("TabOtimizar").IsSelected = $true
}
$listaSafe = @("OptTempClean", "OptDnsFlush", "OptNtfsSsd", "OptStickyKeys", "OptPreferIpv4")

$listaBalanced = $listaSafe + @(
    "OptWpbt", "OptConsumerFeat", "OptTelemetry", "OptActivityHist",
    "OptCopilotRecall", "OptLocation", "OptWer", "OptStorageSense",
    "OptBgApps", "OptDeliveryP2P", "OptRemoteAssist", "OptNotifTips", "OptServices"
)

$listaLaptop = $listaBalanced + @("OptGameDvr", "OptHags", "OptDisableMpo", "OptSvcHost")

$listaGamerDesktop = $listaBalanced + @(
    "OptHibernate", "OptReservedStor", "OptSearchIdx", "OptNetPower",
    "OptGameDvr", "OptBitlocker", "OptHags", "OptDisableMpo",
    "OptNagle", "OptSvcHost", "OptEmulators"
)

$autoRoot.FindName("BtnPresetSafe").Add_Click({
    Aplicar-ListaPreset $listaSafe "1. Seguro / Escritorio"
})

$autoRoot.FindName("BtnPresetBalanced").Add_Click({
    Aplicar-ListaPreset $listaBalanced "2. Equilibrado (Recomendado)"
})

$autoRoot.FindName("BtnPresetGamer").Add_Click({
    # Safeguard Automatico: se detectar Notebook, bloqueia opcoes perigosas de bateria/calor
    if ($temBateria) {
        Aplicar-ListaPreset $listaLaptop "3. Gamer (Adaptado com Safeguard para Notebook)"
    } else {
        Aplicar-ListaPreset $listaGamerDesktop "3. Gamer / Competitivo (FPS Maximo)"
    }
})

$autoRoot.FindName("BtnPresetLaptop").Add_Click({
    Aplicar-ListaPreset $listaLaptop "4. Notebook / Bateria"
})
