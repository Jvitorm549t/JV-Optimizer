# ==============================================================================
# JV OPTIMIZER [DEV4] - ARQUIVO PRINCIPAL MODULAR (run.ps1)
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Clear-Host

$versaoAtual = "DEV4"
$repoBaseUrl = "https://raw.githubusercontent.com/Jvitorm549t/JV-Optimizer/refs/heads/main"

# 1. LOGO ASCII "JV" NO TERMINAL
$asciiLogo = @"
       ____.____   ____   ________          __  .__        .__                     
      |    |\   \ /   /   \_____  \ _______/  |_|__| _____ |__|_______ ___________ 
      |    | \   Y   /     /   |   \\____ \   __\  |/     \|  \___   // __ \_  __ \
  /\__|    |  \     /     /    |    \  |_> >  | |  |  Y Y  \  |/    /\  ___/|  | \/
  \________|   \___/      \_______  /   __/|__| |__|__|_|  /__/_____ \\___  >__|   
                                  \/|__|                 \/         \/    \/       
                        ==== JV Optimizer [$versaoAtual] ====
                        ==== Windows Toolbox         ====
"@

Write-Host $asciiLogo -ForegroundColor Cyan
Write-Host ""

function Write-LogTerminal($mensagem, $cor = "Gray") {
    $hora = Get-Date -Format "HH:mm:ss"
    Write-Host "[$hora] $mensagem" -ForegroundColor $cor
}

$caminhosPossiveis = @(
    "$env:USERPROFILE\Downloads\jv_auth.key",
    "$env:USERPROFILE\Desktop\jv_auth.key",
    "$env:USERPROFILE\OneDrive\Desktop\jv_auth.key",
    "$env:USERPROFILE\Documents\jv_auth.key",
    "C:\jv_auth.key",
    "C:\Windows\jv_auth.key"
)

    "$env:USERPROFILE\Desktop\jv_auth.key",
    'C:\Users\Jvitorm549\Downloads\$planos de energia\jv_auth.key',
    "C:\Windows\jv_auth.key"
)

Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Name -ne 'C' } | ForEach-Object {
    $caminhosPossiveis += "$($_.Root)jv_auth.key"
}

$chaveEncontrada = $null
foreach ($caminho in $caminhosPossiveis) {
    if (Test-Path -LiteralPath $caminho) {
        $hashAtual = (Get-FileHash -LiteralPath $caminho -Algorithm SHA256).Hash
        if ($hashAtual -eq $hashAutorizado) {
            $chaveEncontrada = $caminho
            break
        }
    }
}

if (-not $chaveEncontrada) {
    Write-LogTerminal "[ACESSO NEGADO] Chave jv_auth.key nao encontrada ou assinatura SHA-256 invalida!" "Red"
    Start-Sleep -Seconds 4
    exit
}

Write-LogTerminal "[ACESSO LIBERADO] Chave validada em: $chaveEncontrada" "Green"
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# 3. SPLASH SCREEN DE 2 SEGUNDOS (COM BRINCADEIRA NO 99%)
[xml]$splashXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Width="440" Height="230" WindowStartupLocation="CenterScreen" Topmost="True">
    <Border Background="#121621" BorderBrush="#2A3580" BorderThickness="1.5" CornerRadius="10" Padding="24">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <StackPanel Grid.Row="0" Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,4,0,0">
                <Border Background="#00005e" BorderBrush="#4C6EF5" BorderThickness="1" CornerRadius="6" Width="38" Height="38" Margin="0,0,10,0">
                    <TextBlock Text="JV" Foreground="White" FontWeight="Bold" FontSize="17" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Border>
                <StackPanel VerticalAlignment="Center">
                    <StackPanel Orientation="Horizontal">
                        <TextBlock Text="JV OPTIMIZER" Foreground="White" FontWeight="Bold" FontSize="18"/>
                        <Border Background="#1C2B99" CornerRadius="3" Padding="5,1" Margin="8,0,0,0" VerticalAlignment="Center">
                            <TextBlock Text="DEV" Foreground="#A5B4FC" FontWeight="Bold" FontSize="10"/>
                        </Border>
                    </StackPanel>
                    <TextBlock Text="Windows System Utility" Foreground="#94A3B8" FontSize="11"/>
                </StackPanel>
            </StackPanel>

            <TextBlock Grid.Row="1" Name="TxtSplashMsg" Text="Acordando os hamsters do processador..."
                       Foreground="#E2E8F0" FontSize="13" HorizontalAlignment="Center" VerticalAlignment="Center" TextWrapping="Wrap"/>

            <Grid Grid.Row="2" Margin="0,0,0,8">
                <Border Background="#1B2132" Height="10" CornerRadius="5"/>
                <Border Name="BarProgress" Background="#3B82F6" Height="10" CornerRadius="5" HorizontalAlignment="Left" Width="0"/>
            </Grid>

            <TextBlock Grid.Row="3" Name="TxtSplashPct" Text="0%" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" HorizontalAlignment="Center"/>
        </Grid>
    </Border>
</Window>
'@

$splashReader = New-Object System.Xml.XmlNodeReader $splashXaml
$splashWin = [Windows.Markup.XamlReader]::Load($splashReader)
$txtSplashMsg = $splashWin.FindName("TxtSplashMsg")
$txtSplashPct = $splashWin.FindName("TxtSplashPct")
$barProgress  = $splashWin.FindName("BarProgress")

$splashWin.Show()
[System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

$etapasSplash = @(
    @{ Pct = 15; Msg = "Acordando os hamsters do processador..."; Cor = "#E2E8F0"; Delay = 360 },
    @{ Pct = 38; Msg = "Organizando os registros baguncados do Windows..."; Cor = "#E2E8F0"; Delay = 380 },
    @{ Pct = 62; Msg = "Dando um cafe expresso para a memoria RAM..."; Cor = "#E2E8F0"; Delay = 380 },
    @{ Pct = 85; Msg = "Carregando modulos open-source e scripts de turbo..."; Cor = "#E2E8F0"; Delay = 360 },
    @{ Pct = 99; Msg = "Hackeando seu computador... Brincadeira!"; Cor = "#F87171"; Delay = 220 },
    @{ Pct = 100; Msg = "Tudo pronto! Abrindo o JV Optimizer..."; Cor = "#4ADE80"; Delay = 250 }
)

foreach ($passo in $etapasSplash) {
    $txtSplashPct.Text = "$($passo.Pct)%"
    $txtSplashMsg.Text = $passo.Msg
    $txtSplashMsg.Foreground = $passo.Cor
    $barProgress.Width = [math]::Round(388 * ($passo.Pct / 100))
    $splashWin.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Start-Sleep -Milliseconds $passo.Delay
}
$splashWin.Close()

# 4. DICIONARIO DE TRADUCAO GLOBAL (PT-BR / EN-US)
$global:IdiomaAtual = "PT"
$global:Traducoes = @{
    "PT" = @{
        SearchPlaceholder = "Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)"
        LegNormal         = "Normal: Seguro"
        LegAmarelo        = "Amarelo: Se necessario"
        LegLaranja        = "Laranja: Bom em PC / Ruim em Notebook"
        LegVermelho       = "Vermelho: Alto Impacto / Risco"
        TabAuto           = "Auto"
        TabOtimizar       = "Otimizar"
        TabEnergia        = "Energia"
        TabPersonalizar   = "Personalizar"
        TabApps           = "Apps"
        TabBloat          = "Bloat"
        TabUpdates        = "Atualizacoes"
        TabFerramentas    = "Ferramentas"
        TabInfo           = "Info"
        ChkRestore        = "Criar Ponto de Restauracao antes (Recomendado)"
        ChkDelKey         = "Remover chave jv_auth.key deste PC ao fechar"
        BtnSaveProf       = "Salvar Perfil"
        BtnLoadProf       = "Carregar Perfil"
        BtnOptimize       = "OTIMIZAR AGORA"
        StatusPronto      = "Sistema ativo e pronto."
        SettingsTitle     = "Configuracoes do JV Optimizer"
        SettingsEmpty     = "Nenhuma configuracao adicional disponivel nesta versao DEV. Use o botao abaixo ou pressione ESC para voltar."
        BtnBack           = "Voltar (ESC)"
        ErroModulo        = "ERRO: MODULO {0} NAO DETECTADO"
    }
    "EN" = @{
        SearchPlaceholder = "Search tweaks, apps or tools... (Ctrl+F)"
        LegNormal         = "Normal: Safe"
        LegAmarelo        = "Yellow: If needed"
        LegLaranja        = "Orange: Good on Desktop / Bad on Laptop"
        LegVermelho       = "Red: High Impact / Risk"
        TabAuto           = "Auto"
        TabOtimizar       = "Optimize"
        TabEnergia        = "Power"
        TabPersonalizar   = "Customize"
        TabApps           = "Apps"
        TabBloat          = "Bloat"
        TabUpdates        = "Updates"
        TabFerramentas    = "Tools"
        TabInfo           = "Info"
        ChkRestore        = "Create Restore Point first (Recommended)"
        ChkDelKey         = "Remove jv_auth.key from this PC on exit"
        BtnSaveProf       = "Save Profile"
        BtnLoadProf       = "Load Profile"
        BtnOptimize       = "OPTIMIZE NOW"
        StatusPronto      = "System active and ready."
        SettingsTitle     = "JV Optimizer Settings"
        SettingsEmpty     = "No additional settings available in this DEV build. Click below or press ESC to return."
        BtnBack           = "Back (ESC)"
        ErroModulo        = "ERROR: MODULE {0} NOT DETECTED"
    }
}

# 5. CALCULO RESPONSIVO DA JANELA PRINCIPAL
$workArea = [System.Windows.SystemParameters]::WorkArea
$winWidth  = [math]::Min(1160, [math]::Max(920, [math]::Round($workArea.Width * 0.86)))
$winHeight = [math]::Min(740,  [math]::Max(580, [math]::Round($workArea.Height * 0.86)))

[xml]$mainXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="JV Optimizer" Width="$winWidth" Height="$winHeight"
        WindowStyle="None" ResizeMode="CanResizeWithGrip"
        WindowStartupLocation="CenterScreen" Background="#121621" Foreground="#F1F5F9"
        FontFamily="Segoe UI" Opacity="0">

    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Background" Value="#00005e"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="BorderBrush" Value="#2A3580"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="12,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#00008B"/>
                                <Setter Property="BorderBrush" Value="#5C7CFA"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TabItem">
            <Setter Property="Background" Value="#161B29"/>
            <Setter Property="Foreground" Value="#94A3B8"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="13,7"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="Border" Background="{TemplateBinding Background}" BorderBrush="#232B3E"
                                BorderThickness="1,1,1,0" CornerRadius="5,5,0,0" Margin="0,0,3,0" Padding="{TemplateBinding Padding}">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#00005e"/>
                                <Setter TargetName="Border" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#1D2438"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Border BorderBrush="#2A3580" BorderThickness="1">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <!-- BARRA SUPERIOR PERSONALIZADA (SEM BARRA BRANCA DO WINDOWS) -->
            <Border Grid.Row="0" Name="TitleBar" Background="#00005e" Padding="14,9" BorderBrush="#2A3580" BorderThickness="0,0,0,1">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <!-- LOGO VETORIAL JV + TAG DEV -->
                    <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                        <Border Background="#111A7A" BorderBrush="#5C7CFA" BorderThickness="1" CornerRadius="5" Width="30" Height="30" Margin="0,0,9,0">
                            <TextBlock Text="JV" Foreground="White" FontWeight="Bold" FontSize="13" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <TextBlock Text="JV OPTIMIZER" Foreground="White" FontWeight="Bold" FontSize="16" VerticalAlignment="Center"/>
                        <Border Background="#1C2B99" CornerRadius="3" Padding="5,1" Margin="8,0,14,0" VerticalAlignment="Center">
                            <TextBlock Text="DEV" Foreground="#A5B4FC" FontWeight="Bold" FontSize="10"/>
                        </Border>
                    </StackPanel>

                    <!-- BARRA DE PESQUISA COM BOTAO LIMPAR -->
                    <Border Grid.Column="1" Background="#0D1247" BorderBrush="#3B4CCA" BorderThickness="1" CornerRadius="5" Height="30" MaxWidth="380" HorizontalAlignment="Stretch" Margin="6,0">
                        <Grid>
                            <TextBlock Name="TxtSearchHint" Text="Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)" Foreground="#7986CB" FontSize="12" VerticalAlignment="Center" Margin="10,0,28,0" IsHitTestVisible="False"/>
                            <TextBox Name="TxtSearch" Background="Transparent" Foreground="White" BorderThickness="0" CaretBrush="White" FontSize="12" VerticalContentAlignment="Center" Padding="10,0,28,0"/>
                            <Button Name="BtnClearSearch" Content="✕" Width="24" Height="24" Padding="0" HorizontalAlignment="Right" Margin="0,0,3,0" Background="Transparent" BorderThickness="0" Visibility="Collapsed"/>
                        </Grid>
                    </Border>

                    <!-- IDIOMA, ENGRENAGEM E CONTROLES DA JANELA -->
                    <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnPT" Content="PT-BR" Padding="8,4" FontSize="11" Margin="6,0,4,0"/>
                        <Button Name="BtnEN" Content="EN-US" Padding="8,4" FontSize="11" Margin="0,0,8,0"/>

                        <Button Name="BtnSettings" Width="30" Height="30" Padding="0" Margin="0,0,10,0" ToolTip="Settings">
                            <Path Data="M12,15.5A3.5,3.5 0 0,1 8.5,12A3.5,3.5 0 0,1 12,8.5A3.5,3.5 0 0,1 15.5,12A3.5,3.5 0 0,1 12,15.5M19.43,12.97C19.47,12.65 19.5,12.33 19.5,12C19.5,11.67 19.47,11.34 19.43,11L21.54,9.37C21.73,9.22 21.78,8.95 21.66,8.73L19.66,5.27C19.54,5.05 19.27,4.96 19.05,5.05L16.56,6.05C16.04,5.66 15.5,5.32 14.87,5.07L14.5,2.42C14.46,2.18 14.25,2 14,2H10C9.75,2 9.54,2.18 9.5,2.42L9.13,5.07C8.5,5.32 7.96,5.66 7.44,6.05L4.95,5.05C4.73,4.96 4.46,5.05 4.34,5.27L2.34,8.73C2.21,8.95 2.27,9.22 2.46,9.37L4.57,11C4.53,11.34 4.5,11.67 4.5,12C4.5,12.33 4.53,12.65 4.57,12.97L2.46,14.63C2.27,14.78 2.21,15.05 2.34,15.27L4.34,18.73C4.46,18.95 4.73,19.03 4.95,18.95L7.44,17.94C7.96,18.34 8.5,18.68 9.13,18.93L9.5,21.58C9.54,21.82 9.75,22 10,22H14C14.25,22 14.46,21.82 14.5,21.58L14.87,18.93C15.5,18.67 16.04,18.34 16.56,17.94L19.05,18.95C19.27,19.03 19.54,18.95 19.66,18.73L21.66,15.27C21.78,15.05 21.73,14.78 21.54,14.63L19.43,12.97Z"
                                  Fill="White" Stretch="Uniform" Width="15" Height="15"/>
                        </Button>

                        <Button Name="BtnMin" Content="—" Width="28" Height="28" Padding="0" Background="Transparent" BorderThickness="0"/>
                        <Button Name="BtnMax" Content="□" Width="28" Height="28" Padding="0" Background="Transparent" BorderThickness="0"/>
                        <Button Name="BtnClose" Content="✕" Width="28" Height="28" Padding="0" Background="#7F1D1D" BorderThickness="0" Margin="2,0,0,0"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LEGENDA DO SEMAFORO DE 4 CORES -->
            <Border Grid.Row="1" Background="#161B29" Padding="12,6" BorderBrush="#232B3E" BorderThickness="0,0,0,1">
                <WrapPanel HorizontalAlignment="Center">
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="9" Height="9" Fill="#F8FAFC" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegNormal" Text="Normal: Seguro" Foreground="#F8FAFC" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="9" Height="9" Fill="#FACC15" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegAmarelo" Text="Amarelo: Se necessario" Foreground="#FACC15" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="9" Height="9" Fill="#FB923C" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegLaranja" Text="Laranja: Bom em PC / Ruim em Notebook" Foreground="#FB923C" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="9" Height="9" Fill="#F87171" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegVermelho" Text="Vermelho: Alto Impacto / Risco" Foreground="#F87171" FontSize="11.5"/>
                    </StackPanel>
                </WrapPanel>
            </Border>

            <!-- AREA CENTRAL COM AS 9 ABAS + SCROLLVIEWER -->
            <TabControl Grid.Row="2" Name="MainTabs" Background="#121621" BorderBrush="#232B3E" BorderThickness="1" Margin="12,10,12,8">
                <TabItem Name="TabAuto" Header="Auto">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridAuto"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabOtimizar" Header="Otimizar">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridOtimizar"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabEnergia" Header="Energia">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridEnergia"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabPersonalizar" Header="Personalizar">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridPersonalizar"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabApps" Header="Apps">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridApps"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabBloat" Header="Bloat">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridBloat"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabUpdates" Header="Atualizacoes">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridUpdates"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabFerramentas" Header="Ferramentas">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridFerramentas"/>
                    </ScrollViewer>
                </TabItem>
                <TabItem Name="TabInfo" Header="Info">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="14">
                        <Grid Name="GridInfo"/>
                    </ScrollViewer>
                </TabItem>
            </TabControl>

            <!-- OVERLAY DE CONFIGURACOES (ENGRENAGEM) -->
            <Border Grid.Row="2" Name="OverlaySettings" Background="#E60E121B" Visibility="Collapsed" Margin="12,10,12,8">
                <Border Background="#161B29" BorderBrush="#3B4CCA" BorderThickness="1" CornerRadius="8" Width="460" Padding="24" HorizontalAlignment="Center" VerticalAlignment="Center">
                    <StackPanel>
                        <TextBlock Name="TxtSettingsTitle" Text="Configuracoes do JV Optimizer" Foreground="White" FontSize="17" FontWeight="Bold" Margin="0,0,0,10"/>
                        <Border Background="#232C42" Height="1" Margin="0,0,0,14"/>
                        <TextBlock Name="TxtSettingsEmpty" Text="Nenhuma configuracao adicional disponivel nesta versao DEV. Use o botao abaixo ou pressione ESC para voltar."
                                   Foreground="#CBD5E1" FontSize="13" TextWrapping="Wrap" Margin="0,0,0,20"/>
                        <Button Name="BtnCloseSettings" Content="Voltar (ESC)" HorizontalAlignment="Right" Padding="16,7"/>
                    </StackPanel>
                </Border>
            </Border>

            <!-- BARRA INFERIOR FIXA -->
            <Border Grid.Row="3" Background="#161B29" Padding="14,10" BorderBrush="#232B3E" BorderThickness="0,1,0,0">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <CheckBox Name="ChkRestore" Content="Criar Ponto de Restauracao antes (Recomendado)" IsChecked="True" Foreground="#F1F5F9" FontSize="12" Margin="0,0,0,3"/>
                        <CheckBox Name="ChkDelKey" Content="Remover chave jv_auth.key deste PC ao fechar" IsChecked="False" Foreground="#FACC15" FontSize="12" Margin="0,0,0,5"/>
                        <StackPanel Orientation="Horizontal">
                            <Ellipse Width="8" Height="8" Fill="#4ADE80" Margin="0,0,6,0" VerticalAlignment="Center"/>
                            <TextBlock Name="TxtStatus" Text="Sistema ativo e pronto." Foreground="#94A3B8" FontSize="11"/>
                        </StackPanel>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnSaveProf" Content="Salvar Perfil" Margin="0,0,8,0"/>
                        <Button Name="BtnLoadProf" Content="Carregar Perfil" Margin="0,0,10,0"/>
                        <Button Name="BtnOptimize" Content="OTIMIZAR AGORA" Background="#00008B" BorderBrush="#60A5FA" Padding="18,9" FontSize="13"/>
                    </StackPanel>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $mainXaml
$global:Window = [Windows.Markup.XamlReader]::Load($reader)

$titleBar        = $global:Window.FindName("TitleBar")
$txtSearch       = $global:Window.FindName("TxtSearch")
$txtSearchHint   = $global:Window.FindName("TxtSearchHint")
$btnClearSearch  = $global:Window.FindName("BtnClearSearch")
$btnPT           = $global:Window.FindName("BtnPT")
$btnEN           = $global:Window.FindName("BtnEN")
$btnSettings     = $global:Window.FindName("BtnSettings")
$overlaySettings = $global:Window.FindName("OverlaySettings")
$btnCloseSettings= $global:Window.FindName("BtnCloseSettings")

$titleBar.Add_MouseLeftButtonDown({ $global:Window.DragMove() })
$global:Window.FindName("BtnMin").Add_Click({ $global:Window.WindowState = "Minimized" })
$global:Window.FindName("BtnMax").Add_Click({
    $global:Window.WindowState = if ($global:Window.WindowState -eq "Maximized") { "Normal" } else { "Maximized" }
})
$global:Window.FindName("BtnClose").Add_Click({ $global:Window.Close() })

$txtSearch.Add_TextChanged({
    $temTexto = -not [string]::IsNullOrEmpty($txtSearch.Text)
    $txtSearchHint.Visibility  = if ($temTexto) { "Collapsed" } else { "Visible" }
    $btnClearSearch.Visibility = if ($temTexto) { "Visible" } else { "Collapsed" }
})
$btnClearSearch.Add_Click({ $txtSearch.Clear(); $txtSearch.Focus() })

$btnSettings.Add_Click({ $overlaySettings.Visibility = "Visible" })
$btnCloseSettings.Add_Click({ $overlaySettings.Visibility = "Collapsed" })

$global:Window.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq "F" -and [System.Windows.Input.Keyboard]::Modifiers -eq "Control") {
        $overlaySettings.Visibility = "Collapsed"
        $txtSearch.Focus()
    } elseif ($e.Key -eq "Escape") {
        if ($overlaySettings.Visibility -eq "Visible") { $overlaySettings.Visibility = "Collapsed" }
        elseif (-not [string]::IsNullOrEmpty($txtSearch.Text)) { $txtSearch.Clear() }
    }
})

# 6. CARREGADOR DINAMICO DOS 9 MODULOS DO GITHUB
$modulosMapa = @(
    @{ NomeArquivo = "tab_auto.ps1";         GridName = "GridAuto" },
    @{ NomeArquivo = "tab_otimizar.ps1";     GridName = "GridOtimizar" },
    @{ NomeArquivo = "tab_energia.ps1";      GridName = "GridEnergia" },
    @{ NomeArquivo = "tab_personalizar.ps1"; GridName = "GridPersonalizar" },
    @{ NomeArquivo = "tab_apps.ps1";         GridName = "GridApps" },
    @{ NomeArquivo = "tab_bloat.ps1";        GridName = "GridBloat" },
    @{ NomeArquivo = "tab_updates.ps1";      GridName = "GridUpdates" },
    @{ NomeArquivo = "tab_ferramentas.ps1";  GridName = "GridFerramentas" },
    @{ NomeArquivo = "tab_info.ps1";         GridName = "GridInfo" }
)

$global:CallbacksIdiomaModulos = @()

foreach ($mod in $modulosMapa) {
    $gridAlvo = $global:Window.FindName($mod.GridName)
    $urlModulo = "$repoBaseUrl/$($mod.NomeArquivo)"
    try {
        $codigoModulo = Invoke-RestMethod -Uri $urlModulo -ErrorAction Stop
        Write-LogTerminal "[MODULO OK] $($mod.NomeArquivo) carregado." "Green"
        Invoke-Expression $codigoModulo
    } catch {
        Write-LogTerminal "[AVISO] $($mod.NomeArquivo) nao encontrado no repositorio." "DarkGray"
        $tbErro = New-Object System.Windows.Controls.TextBlock
        $tbErro.Tag = $mod.NomeArquivo.ToUpper()
        $tbErro.Text = "ERRO: MODULO $($mod.NomeArquivo.ToUpper()) NAO DETECTADO"
        $tbErro.Foreground = "#F87171"
        $tbErro.FontWeight = "Bold"
        $tbErro.FontSize = 14
        $tbErro.HorizontalAlignment = "Center"
        $tbErro.VerticalAlignment = "Center"
        $tbErro.Margin = "0,60,0,0"
        $gridAlvo.Children.Add($tbErro) | Out-Null
    }
}

# 7. APLICAR IDIOMA GLOBAL
function Atualizar-IdiomaGlobal([string]$lang) {
    $global:IdiomaAtual = $lang
    $t = $global:Traducoes[$lang]
    $txtSearchHint.Text = $t.SearchPlaceholder
    $global:Window.FindName("TxtLegNormal").Text   = $t.LegNormal
    $global:Window.FindName("TxtLegAmarelo").Text  = $t.LegAmarelo
    $global:Window.FindName("TxtLegLaranja").Text  = $t.LegLaranja
    $global:Window.FindName("TxtLegVermelho").Text = $t.LegVermelho
    $global:Window.FindName("TabAuto").Header      = $t.TabAuto
    $global:Window.FindName("TabOtimizar").Header  = $t.TabOtimizar
    $global:Window.FindName("TabEnergia").Header   = $t.TabEnergia
    $global:Window.FindName("TabPersonalizar").Header = $t.TabPersonalizar
    $global:Window.FindName("TabApps").Header      = $t.TabApps
    $global:Window.FindName("TabBloat").Header     = $t.TabBloat
    $global:Window.FindName("TabUpdates").Header   = $t.TabUpdates
    $global:Window.FindName("TabFerramentas").Header = $t.TabFerramentas
    $global:Window.FindName("TabInfo").Header      = $t.TabInfo
    $global:Window.FindName("ChkRestore").Content  = $t.ChkRestore
    $global:Window.FindName("ChkDelKey").Content   = $t.ChkDelKey
    $global:Window.FindName("BtnSaveProf").Content = $t.BtnSaveProf
    $global:Window.FindName("BtnLoadProf").Content = $t.BtnLoadProf
    $global:Window.FindName("BtnOptimize").Content = $t.BtnOptimize
    $global:Window.FindName("TxtStatus").Text      = $t.StatusPronto
    $global:Window.FindName("TxtSettingsTitle").Text = $t.SettingsTitle
    $global:Window.FindName("TxtSettingsEmpty").Text = $t.SettingsEmpty
    $btnCloseSettings.Content = $t.BtnBack

    foreach ($mod in $modulosMapa) {
        $g = $global:Window.FindName($mod.GridName)
        if ($g.Children.Count -eq 1 -and $g.Children[0] -is [System.Windows.Controls.TextBlock] -and $g.Children[0].Tag) {
            $g.Children[0].Text = ($t.ErroModulo -f $g.Children[0].Tag)
        }
    }

    foreach ($cb in $global:CallbacksIdiomaModulos) { & $cb $lang }

    $btnPT.Background = if ($lang -eq "PT") { "#1C2B99" } else { "#0A0E3F" }
    $btnEN.Background = if ($lang -eq "EN") { "#1C2B99" } else { "#0A0E3F" }
}

$btnPT.Add_Click({ Atualizar-IdiomaGlobal "PT" })
$btnEN.Add_Click({ Atualizar-IdiomaGlobal "EN" })

$global:Window.Add_Loaded({
    $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 1, [TimeSpan]::FromMilliseconds(180))
    $global:Window.BeginAnimation([System.Windows.Window]::OpacityProperty, $anim)
})

$global:Window.Add_Closed({
    if ($global:Window.FindName("ChkDelKey").IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Chave jv_auth.key removida deste PC." "Yellow"
    }
})

Atualizar-IdiomaGlobal "PT"
[void]$global:Window.ShowDialog()
$global:IdiomaAtual = "PT"
$global:AcoesOtimizar = @()
$global:AcoesDesempenho = @()

$global:Traducoes = @{
    "PT" = @{
        SearchPlaceholder = "Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)"
        LegNormal         = "Normal: Seguro"
        LegAmarelo        = "Amarelo: Se necessario"
        LegLaranja        = "Laranja: Bom em PC / Ruim em Notebook"
        LegVermelho       = "Vermelho: Alto Impacto / Risco"
        TabAuto           = "Auto"
        TabOtimizar       = "Otimizar"
        TabDesempenho     = "Desempenho"
        TabEnergia        = "Energia"
        TabPersonalizar   = "Personalizar"
        TabApps           = "Apps"
        TabBloat          = "Bloat"
        TabUpdates        = "Atualizacoes"
        TabFerramentas    = "Ferramentas"
        TabInfo           = "Info"
        ChkRestore        = "Criar Ponto de Restauracao antes (Recomendado)"
        ChkDelKey         = "Remover chave jv_auth.key deste PC ao fechar"
        BtnSaveProf       = "Salvar Perfil"
        BtnLoadProf       = "Carregar Perfil"
        BtnUndo           = "Reverter Selecionados"
        BtnOptimize       = "OTIMIZAR AGORA"
        StatusPronto      = "Sistema ativo e pronto (Modo Administrador)."
        StatusNoAdmin     = "AVISO: Sem permissao de Admin (Modo Somente Leitura ativado)."
        SettingsTitle     = "Configuracoes do JV Optimizer"
        SettingsEmpty     = "Nenhuma configuracao adicional disponivel nesta versao DEV. Use o botao abaixo ou pressione ESC para voltar."
        BtnBack           = "Voltar (ESC)"
        ErroModulo        = "ERRO: MODULO {0} NAO DETECTADO"
    }
    "EN" = @{
        SearchPlaceholder = "Search tweaks, apps or tools... (Ctrl+F)"
        LegNormal         = "Normal: Safe"
        LegAmarelo        = "Yellow: If needed"
        LegLaranja        = "Orange: Good on Desktop / Bad on Laptop"
        LegVermelho       = "Red: High Impact / Risk"
        TabAuto           = "Auto"
        TabOtimizar       = "Optimize"
        TabDesempenho     = "Performance"
        TabEnergia        = "Power"
        TabPersonalizar   = "Customize"
        TabApps           = "Apps"
        TabBloat          = "Bloat"
        TabUpdates        = "Updates"
        TabFerramentas    = "Tools"
        TabInfo           = "Info"
        ChkRestore        = "Create Restore Point first (Recommended)"
        ChkDelKey         = "Remove jv_auth.key from this PC on exit"
        BtnSaveProf       = "Save Profile"
        BtnLoadProf       = "Load Profile"
        BtnUndo           = "Undo Selected"
        BtnOptimize       = "OPTIMIZE NOW"
        StatusPronto      = "System active and ready (Administrator Mode)."
        StatusNoAdmin     = "WARNING: Running without Admin rights (Read-Only Mode active)."
        SettingsTitle     = "JV Optimizer Settings"
        SettingsEmpty     = "No additional settings available in this DEV build. Click below or press ESC to return."
        BtnBack           = "Back (ESC)"
        ErroModulo        = "ERROR: MODULE {0} NOT DETECTED"
    }
}

$workArea = [System.Windows.SystemParameters]::WorkArea
$winWidth  = [math]::Min(1180, [math]::Max(940, [math]::Round($workArea.Width * 0.88)))
$winHeight = [math]::Min(750,  [math]::Max(580, [math]::Round($workArea.Height * 0.86)))

[xml]$mainXaml = @"
<Window xmlns="$u1" xmlns:x="$u2"
        Title="JV Optimizer" Width="$winWidth" Height="$winHeight"
        WindowStyle="None" ResizeMode="CanResizeWithGrip"
        WindowStartupLocation="CenterScreen" Background="#121621" Foreground="#F1F5F9"
        FontFamily="Segoe UI" Opacity="0">

    <Window.Resources>
        <Style TargetType="ScrollBar">
            <Setter Property="Background" Value="#121621"/>
            <Setter Property="Width" Value="8"/>
        </Style>

        <Style TargetType="Button">
            <Setter Property="Background" Value="#00005e"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="BorderBrush" Value="#2A3580"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="11,5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="4" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#00008B"/>
                                <Setter Property="BorderBrush" Value="#4C6EF5"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Border Name="Track" Width="36" Height="18" CornerRadius="9" Background="#252D40" BorderBrush="#3B4663" BorderThickness="1" Margin="0,0,8,0">
                                <Ellipse Name="Thumb" Width="12" Height="12" Fill="#CBD5E1" HorizontalAlignment="Left" Margin="2,0,0,0"/>
                            </Border>
                            <ContentPresenter VerticalAlignment="Center"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Track" Property="Background" Value="#00008B"/>
                                <Setter TargetName="Track" Property="BorderBrush" Value="#60A5FA"/>
                                <Setter TargetName="Thumb" Property="Fill" Value="White"/>
                                <Setter TargetName="Thumb" Property="HorizontalAlignment="Right"/>
                                <Setter TargetName="Thumb" Property="Margin" Value="0,0,2,0"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TabItem">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="#94A3B8"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="10,8"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="TabBorder" Background="{TemplateBinding Background}" BorderBrush="Transparent"
                                BorderThickness="0,0,0,2" Padding="{TemplateBinding Padding}" Margin="0,0,2,0">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="TabBorder" Property="Background" Value="#192033"/>
                                <Setter TargetName="TabBorder" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="TabBorder" Property="Background" Value="#161C2C"/>
                                <Setter Property="Foreground" Value="#E2E8F0"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Border BorderBrush="#232C42" BorderThickness="1" Background="#121621">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <Border Grid.Row="0" Name="TitleBar" Background="#121621" Padding="14,8" BorderBrush="#20283B" BorderThickness="0,0,0,1">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                        <Border Background="#00005e" BorderBrush="#3B5BDB" BorderThickness="1" CornerRadius="4" Width="28" Height="28" Margin="0,0,9,0">
                            <Path Data="M 8,7 L 8,17 Q 8,21 4,21 M 13,7 L 17,21 L 21,7" Stroke="White" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                        </Border>
                        <TextBlock Text="JV OPTIMIZER" FontSize="16" FontWeight="Bold" Foreground="White" VerticalAlignment="Center"/>
                        <Border Background="#1C2B99" CornerRadius="3" Padding="5,1" Margin="8,0,0,0" VerticalAlignment="Center">
                            <TextBlock Text="DEV" FontSize="10" FontWeight="Bold" Foreground="#A5B4FC"/>
                        </Border>
                    </StackPanel>

                    <Border Grid.Column="1" Background="#171D2B" BorderBrush="#2A344D" BorderThickness="1" CornerRadius="4" MaxWidth="360" Height="28" Margin="16,0">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBox Name="TxtSearch" Grid.Column="0" Background="Transparent" BorderThickness="0" Foreground="White"
                                     CaretBrush="White" VerticalContentAlignment="Center" Padding="8,0" FontSize="12"/>
                            <TextBlock Name="TxtSearchHint" Grid.Column="0" Text="Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)"
                                       Foreground="#64748B" FontSize="11" VerticalAlignment="Center" Margin="9,0,0,0" IsHitTestVisible="False"/>
                            <Button Name="BtnClearSearch" Grid.Column="1" Content="✕" Background="Transparent" BorderThickness="0"
                                    Foreground="#94A3B8" Padding="7,0" FontSize="11" Visibility="Collapsed"/>
                        </Grid>
                    </Border>

                    <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnPT" Content="PT-BR" Padding="8,3" FontSize="11" Margin="0,0,4,0"/>
                        <Button Name="BtnEN" Content="EN-US" Padding="8,3" FontSize="11" Margin="0,0,8,0"/>

                        <Button Name="BtnSettings" Width="30" Height="26" Padding="0" Margin="0,0,10,0" ToolTip="Configuracoes">
                            <Path Data="M12,15.5A3.5,3.5 0 0,1 8.5,12A3.5,3.5 0 0,1 12,8.5A3.5,3.5 0 0,1 15.5,12A3.5,3.5 0 0,1 12,15.5M19.43,12.97C19.47,12.65 19.5,12.33 19.5,12C19.5,11.67 19.47,11.34 19.43,11L21.54,9.37C21.73,9.22 21.78,8.95 21.66,8.73L19.66,5.27C19.54,5.05 19.27,4.96 19.05,5.05L16.56,6.05C16.04,5.66 15.5,5.32 14.87,5.07L14.5,2.42C14.46,2.18 14.25,2 14,2H10C9.75,2 9.54,2.18 9.5,2.42L9.13,5.07C8.5,5.32 7.96,5.66 7.44,6.05L4.95,5.05C4.73,4.96 4.46,5.05 4.34,5.27L2.34,8.73C2.21,8.95 2.27,9.22 2.46,9.37L4.57,11C4.53,11.34 4.5,11.67 4.5,12C4.5,12.33 4.53,12.65 4.57,12.97L2.46,14.63C2.27,14.78 2.21,15.05 2.34,15.27L4.34,18.73C4.46,18.95 4.73,19.03 4.95,18.95L7.44,17.94C7.96,18.34 8.5,18.68 9.13,18.93L9.5,21.58C9.54,21.82 9.75,22 10,22H14C14.25,22 14.46,21.82 14.5,21.58L14.87,18.93C15.5,18.67 16.04,18.34 16.56,17.94L19.05,18.95C19.27,19.03 19.54,18.95 19.66,18.73L21.66,15.27C21.78,15.05 21.73,14.78 21.54,14.63L19.43,12.97Z"
                                  Fill="White" Stretch="Uniform" Width="14" Height="14"/>
                        </Button>

                        <Button Name="BtnMin" Content="—" Background="Transparent" BorderThickness="0" Width="28" Height="26" Padding="0"/>
                        <Button Name="BtnMax" Content="□" Background="Transparent" BorderThickness="0" Width="28" Height="26" Padding="0"/>
                        <Button Name="BtnClose" Content="✕" Background="Transparent" BorderThickness="0" Width="28" Height="26" Padding="0"/>
                    </StackPanel>
                </Grid>
            </Border>

            <Border Grid.Row="1" Background="#121621" Padding="12,6" BorderBrush="#20283B" BorderThickness="0,0,0,1">
                <WrapPanel HorizontalAlignment="Center">
                    <StackPanel Orientation="Horizontal" Margin="10,2">
                        <Ellipse Width="9" Height="9" Fill="#F8FAFC" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegNormal" Text="Normal: Seguro" Foreground="#F8FAFC" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,2">
                        <Ellipse Width="9" Height="9" Fill="#FACC15" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegAmarelo" Text="Amarelo: Se necessario" Foreground="#FACC15" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,2">
                        <Ellipse Width="9" Height="9" Fill="#FB923C" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegLaranja" Text="Laranja: Bom em PC / Ruim em Notebook" Foreground="#FB923C" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,2">
                        <Ellipse Width="9" Height="9" Fill="#F87171" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegVermelho" Text="Vermelho: Alto Impacto / Risco" Foreground="#F87171" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,2">
                        <Ellipse Width="9" Height="9" Margin="0,0,6,0">
                            <Ellipse.Fill>
                                <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                                    <GradientStop Color="#FB923C" Offset="0.49"/>
                                    <GradientStop Color="#F87171" Offset="0.51"/>
                                </LinearGradientBrush>
                            </Ellipse.Fill>
                        </Ellipse>
                        <TextBlock Text="Hibrido: Duplo Aviso" Foreground="#CBD5E1" FontSize="11.5"/>
                    </StackPanel>
                </WrapPanel>
            </Border>

            <TabControl Grid.Row="2" Name="MainTabs" Background="#121621" BorderThickness="0" Padding="14,10">
                <TabItem Name="TabAuto" Header="Auto"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridAuto"/></ScrollViewer></TabItem>
                <TabItem Name="TabOtimizar" Header="Otimizar" IsSelected="True"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridOtimizar"/></ScrollViewer></TabItem>
                <TabItem Name="TabDesempenho" Header="Desempenho"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridDesempenho"/></ScrollViewer></TabItem>
                <TabItem Name="TabEnergia" Header="Energia"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridEnergia"/></ScrollViewer></TabItem>
                <TabItem Name="TabPersonalizar" Header="Personalizar"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridPersonalizar"/></ScrollViewer></TabItem>
                <TabItem Name="TabApps" Header="Apps"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridApps"/></ScrollViewer></TabItem>
                <TabItem Name="TabBloat" Header="Bloat"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridBloat"/></ScrollViewer></TabItem>
                <TabItem Name="TabUpdates" Header="Atualizacoes"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridUpdates"/></ScrollViewer></TabItem>
                <TabItem Name="TabFerramentas" Header="Ferramentas"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridFerramentas"/></ScrollViewer></TabItem>
                <TabItem Name="TabInfo" Header="Info"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridInfo"/></ScrollViewer></TabItem>
            </TabControl>

            <Border Grid.Row="1" Grid.RowSpan="2" Name="OverlaySettings" Background="#121621" Visibility="Collapsed" Padding="24">
                <StackPanel MaxWidth="560" VerticalAlignment="Center" HorizontalAlignment="Center">
                    <TextBlock Name="TxtSettingsTitle" Text="Configuracoes do JV Optimizer" FontSize="20" FontWeight="Bold" Foreground="White" Margin="0,0,0,8"/>
                    <Border Background="#20283B" Height="1" Margin="0,0,0,14"/>
                    <TextBlock Name="TxtSettingsEmpty" Text="Nenhuma configuracao adicional disponivel nesta versao DEV." Foreground="#94A3B8" FontSize="13" TextWrapping="Wrap" Margin="0,0,0,20"/>
                    <Button Name="BtnCloseSettings" Content="Voltar (ESC)" Width="140" HorizontalAlignment="Left"/>
                </StackPanel>
            </Border>

            <Border Grid.Row="3" Background="#121621" BorderBrush="#20283B" BorderThickness="0,1,0,0" Padding="14,10">
                <Grid>
                                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,6">
                            <CheckBox Name="ChkRestore" Content="Criar Ponto de Restauracao antes (Recomendado)" IsChecked="True" Margin="0,0,18,0"/>
                            <CheckBox Name="ChkDelKey" Content="Remover chave jv_auth.key deste PC ao fechar" IsChecked="False" Foreground="#FACC15"/>
                        </StackPanel>
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Ellipse Name="DotStatus" Width="8" Height="8" Fill="#4ADE80" Margin="0,0,7,0"/>
                            <TextBlock Name="TxtStatus" Text="Sistema ativo e pronto." FontSize="11.5" Foreground="#94A3B8"/>
                        </StackPanel>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnSaveProf" Content="Salvar Perfil" Margin="0,0,6,0"/>
                        <Button Name="BtnLoadProf" Content="Carregar Perfil" Margin="0,0,6,0"/>
                        <Button Name="BtnUndo" Content="Reverter Selecionados" Background="#1E2538" Margin="0,0,8,0"/>
                        <Button Name="BtnOptimize" Content="OTIMIZAR AGORA" Background="#00008B" BorderBrush="#60A5FA" Padding="16,8" FontSize="13"/>
                    </StackPanel>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
"@
$reader = New-Object System.Xml.XmlNodeReader $mainXaml
$global:Window = [Windows.Markup.XamlReader]::Load($reader)

$titleBar        = $global:Window.FindName("TitleBar")
$txtSearch       = $global:Window.FindName("TxtSearch")
$txtSearchHint   = $global:Window.FindName("TxtSearchHint")
$btnClearSearch  = $global:Window.FindName("BtnClearSearch")
$btnPT           = $global:Window.FindName("BtnPT")
$btnEN           = $global:Window.FindName("BtnEN")
$btnSettings     = $global:Window.FindName("BtnSettings")
$overlaySettings = $global:Window.FindName("OverlaySettings")
$btnCloseSettings= $global:Window.FindName("BtnCloseSettings")
$txtStatus       = $global:Window.FindName("TxtStatus")
$dotStatus       = $global:Window.FindName("DotStatus")

if (-not $global:IsAdmin) {
    $dotStatus.Fill = "#FACC15"
    $global:Window.FindName("BtnOptimize").IsEnabled = $false
    $global:Window.FindName("BtnUndo").IsEnabled = $false
}

$titleBar.Add_MouseLeftButtonDown({ $global:Window.DragMove() })
$global:Window.FindName("BtnMin").Add_Click({ $global:Window.WindowState = "Minimized" })
$global:Window.FindName("BtnMax").Add_Click({
    $global:Window.WindowState = if ($global:Window.WindowState -eq "Maximized") { "Normal" } else { "Maximized" }
})
$global:Window.FindName("BtnClose").Add_Click({ $global:Window.Close() })

$txtSearch.Add_TextChanged({
    $temTexto = -not [string]::IsNullOrEmpty($txtSearch.Text)
    $txtSearchHint.Visibility  = if ($temTexto) { "Collapsed" } else { "Visible" }
    $btnClearSearch.Visibility = if ($temTexto) { "Visible" } else { "Collapsed" }
})
$btnClearSearch.Add_Click({ $txtSearch.Clear(); $txtSearch.Focus() })

$btnSettings.Add_Click({ $overlaySettings.Visibility = "Visible" })
$btnCloseSettings.Add_Click({ $overlaySettings.Visibility = "Collapsed" })

$global:Window.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq "F" -and [System.Windows.Input.Keyboard]::Modifiers -eq "Control") {
        $overlaySettings.Visibility = "Collapsed"
        $txtSearch.Focus()
    } elseif ($e.Key -eq "Escape") {
        if ($overlaySettings.Visibility -eq "Visible") { $overlaySettings.Visibility = "Collapsed" }
        elseif (-not [string]::IsNullOrEmpty($txtSearch.Text)) { $txtSearch.Clear() }
    }
})

$modulosMapa = @(
    @{ NomeArquivo = "tab_auto.ps1";         GridName = "GridAuto" },
    @{ NomeArquivo = "tab_otimizar.ps1";     GridName = "GridOtimizar" },
    @{ NomeArquivo = "tab_desempenho.ps1";   GridName = "GridDesempenho" },
    @{ NomeArquivo = "tab_energia.ps1";      GridName = "GridEnergia" },
    @{ NomeArquivo = "tab_personalizar.ps1"; GridName = "GridPersonalizar" },
    @{ NomeArquivo = "tab_apps.ps1";         GridName = "GridApps" },
    @{ NomeArquivo = "tab_bloat.ps1";        GridName = "GridBloat" },
    @{ NomeArquivo = "tab_updates.ps1";      GridName = "GridUpdates" },
    @{ NomeArquivo = "tab_ferramentas.ps1";  GridName = "GridFerramentas" },
    @{ NomeArquivo = "tab_info.ps1";         GridName = "GridInfo" }
)

$global:CallbacksIdiomaModulos = @()

foreach ($mod in $modulosMapa) {
    $gridAlvo = $global:Window.FindName($mod.GridName)
    $urlModulo = "$repoBaseUrl/$($mod.NomeArquivo)?t=$(Get-Random)"
    try {
        $codigoModulo = Invoke-RestMethod -Uri $urlModulo -ErrorAction Stop
        Write-LogTerminal "[MODULO OK] $($mod.NomeArquivo) carregado." "Green"
        & ([scriptblock]::Create($codigoModulo))
    } catch {
        Write-LogTerminal "[AVISO] $($mod.NomeArquivo): $($_.Exception.Message)" "DarkGray"
        $tbErro = New-Object System.Windows.Controls.TextBlock
        $tbErro.Tag = $mod.NomeArquivo.ToUpper()
        $tbErro.Text = "ERRO: MODULO $($mod.NomeArquivo.ToUpper()) NAO DETECTADO"
        $tbErro.Foreground = "#F87171"
        $tbErro.FontWeight = "Bold"
        $tbErro.FontSize = 14
        $tbErro.HorizontalAlignment = "Center"
        $tbErro.VerticalAlignment = "Center"
        $tbErro.Margin = "0,60,0,0"
        $gridAlvo.Children.Add($tbErro) | Out-Null
    }
}
function Executar-LoteAcoes([bool]$modoUndo) {
    $todasAcoes = @($global:AcoesOtimizar) + @($global:AcoesDesempenho)
    $selecionadas = $todasAcoes | Where-Object { $_.CheckBox.IsChecked }
    if (-not $selecionadas) {
        $txtStatus.Text = if ($global:IdiomaAtual -eq "PT") { "Nenhuma opcao marcada para executar." } else { "No options selected to run." }
        return
    }

    $livreAntes = (Get-Volume -DriveLetter C -ErrorAction SilentlyContinue).SizeRemaining
    $logLinhas = @("=== JV Optimizer [$versaoAtual] Log - $(Get-Date) ===")

    if (-not $modoUndo -and $global:Window.FindName("ChkRestore").IsChecked) {
        $txtStatus.Text = if ($global:IdiomaAtual -eq "PT") { "Criando Ponto de Restauracao do Windows..." } else { "Creating Windows Restore Point..." }
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        try {
            Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
            Checkpoint-Computer -Description "JV Optimizer Backup" -RestorePointType "MODIFY_SETTINGS" -ErrorAction SilentlyContinue
            $logLinhas += "[OK] Ponto de Restauracao criado."
        } catch { $logLinhas += "[AVISO] Ponto de Restauracao ignorado (limite diario)." }
    }

    foreach ($item in $selecionadas) {
        $txtStatus.Text = "$(if ($modoUndo){'Revertendo'}else{'Aplicando'}): $($item.Nome)..."
        $global:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        try {
            if ($modoUndo -and $item.UndoScript) {
                & $item.UndoScript
                $logLinhas += "[UNDO OK] $($item.Nome)"
            } elseif (-not $modoUndo -and $item.ApplyScript) {
                & $item.ApplyScript
                $logLinhas += "[APLICADO] $($item.Nome)"
            }
        } catch {
            $logLinhas += "[ERRO] $($item.Nome): $($_.Exception.Message)"
        }
    }

    $livreDepois = (Get-Volume -DriveLetter C -ErrorAction SilentlyContinue).SizeRemaining
    $ganhoMB = [math]::Max(0, [math]::Round(($livreDepois - $livreAntes) / 1MB, 1))

    if (-not $modoUndo) {
        if (-not (Test-Path "HKLM:\SOFTWARE\JVOptimizer")) { New-Item "HKLM:\SOFTWARE\JVOptimizer" -Force | Out-Null }
        Set-ItemProperty "HKLM:\SOFTWARE\JVOptimizer" -Name "LastRun" -Value (Get-Date -Format "dd/MM/yyyy HH:mm") -Force
        Set-ItemProperty "HKLM:\SOFTWARE\JVOptimizer" -Name "Preset" -Value "Personalizado" -Force
    }

    $logPath = "$env:TEMP\JVOptimizer_LastLog.txt"
    $logLinhas | Out-File -FilePath $logPath -Encoding UTF8 -Force

    $txtStatus.Text = if ($global:IdiomaAtual -eq "PT") {
        "Concluido! ($($selecionadas.Count) ajustes | $ganhoMB MB liberados no disco)"
    } else {
        "Completed! ($($selecionadas.Count) tweaks | $ganhoMB MB freed on disk)"
    }

    $msgReiniciar = if ($global:IdiomaAtual -eq "PT") {
        "Otimizacao concluida! ($ganhoMB MB liberados)`nDeseja reiniciar o computador agora para aplicar tudo?"
    } else {
        "Optimization complete! ($ganhoMB MB freed)`nDo you want to restart your PC now to apply all changes?"
    }
    $resp = [System.Windows.MessageBox]::Show($msgReiniciar, "JV Optimizer", "YesNo", "Question")
    if ($resp -eq "Yes") { shutdown /r /t 15 }
}

$global:Window.FindName("BtnOptimize").Add_Click({ Executar-LoteAcoes $false })
$global:Window.FindName("BtnUndo").Add_Click({ Executar-LoteAcoes $true })

function Atualizar-IdiomaGlobal([string]$lang) {
    $global:IdiomaAtual = $lang
    $t = $global:Traducoes[$lang]
    $txtSearchHint.Text = $t.SearchPlaceholder
    $global:Window.FindName("TxtLegNormal").Text   = $t.LegNormal
    $global:Window.FindName("TxtLegAmarelo").Text  = $t.LegAmarelo
    $global:Window.FindName("TxtLegLaranja").Text  = $t.LegLaranja
    $global:Window.FindName("TxtLegVermelho").Text = $t.LegVermelho
    $global:Window.FindName("TabAuto").Header      = $t.TabAuto
    $global:Window.FindName("TabOtimizar").Header  = $t.TabOtimizar
    $global:Window.FindName("TabDesempenho").Header = $t.TabDesempenho
    $global:Window.FindName("TabEnergia").Header   = $t.TabEnergia
    $global:Window.FindName("TabPersonalizar").Header = $t.TabPersonalizar
    $global:Window.FindName("TabApps").Header      = $t.TabApps
    $global:Window.FindName("TabBloat").Header     = $t.TabBloat
    $global:Window.FindName("TabUpdates").Header   = $t.TabUpdates
    $global:Window.FindName("TabFerramentas").Header = $t.TabFerramentas
    $global:Window.FindName("TabInfo").Header      = $t.TabInfo
    $global:Window.FindName("ChkRestore").Content  = $t.ChkRestore
    $global:Window.FindName("ChkDelKey").Content   = $t.ChkDelKey
    $global:Window.FindName("BtnSaveProf").Content = $t.BtnSaveProf
    $global:Window.FindName("BtnLoadProf").Content = $t.BtnLoadProf
    $global:Window.FindName("BtnUndo").Content     = $t.BtnUndo
    $global:Window.FindName("BtnOptimize").Content = $t.BtnOptimize
    $txtStatus.Text = if ($global:IsAdmin) { $t.StatusPronto } else { $t.StatusNoAdmin }
    $global:Window.FindName("TxtSettingsTitle").Text = $t.SettingsTitle
    $global:Window.FindName("TxtSettingsEmpty").Text = $t.SettingsEmpty
    $btnCloseSettings.Content = $t.BtnBack

    foreach ($mod in $modulosMapa) {
        $g = $global:Window.FindName($mod.GridName)
        if ($g.Children.Count -eq 1 -and $g.Children[0] -is [System.Windows.Controls.TextBlock] -and $g.Children[0].Tag) {
            $g.Children[0].Text = ($t.ErroModulo -f $g.Children[0].Tag)
        }
    }

    foreach ($cb in $global:CallbacksIdiomaModulos) { & $cb $lang }

    $btnPT.Background = if ($lang -eq "PT") { "#1C2B99" } else { "#0A0E3F" }
    $btnEN.Background = if ($lang -eq "EN") { "#1C2B99" } else { "#0A0E3F" }
}

$btnPT.Add_Click({ Atualizar-IdiomaGlobal "PT" })
$btnEN.Add_Click({ Atualizar-IdiomaGlobal "EN" })

$global:Window.Add_Loaded({
    $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 1, [TimeSpan]::FromMilliseconds(180))
    $global:Window.BeginAnimation([System.Windows.Window]::OpacityProperty, $anim)
})

$global:Window.Add_Closed({
    if ($global:Window.FindName("ChkDelKey").IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Chave jv_auth.key removida deste PC." "Yellow"
    }
})

Atualizar-IdiomaGlobal "PT"
[void]$global:Window.ShowDialog()
