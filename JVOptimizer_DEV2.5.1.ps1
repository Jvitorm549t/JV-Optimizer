# ==============================================================================
# JV OPTIMIZER [DEV2.5.1]
# CADEADO SHA-256 + SPLASH SCREEN 2s (99% JOKE) + UI ARDÓSIA ABISSAL RESPONSIVA
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Clear-Host

# 1. LOGO ASCII "JV" NO TERMINAL
$asciiLogo = @"
       ____.____   ____   ________          __  .__        .__                     
      |    |\   \ /   /   \_____  \ _______/  |_|__| _____ |__|_______ ___________ 
      |    | \   Y   /     /   |   \\____ \   __\  |/     \|  \___   // __ \_  __ \
  /\__|    |  \     /     /    |    \  |_> >  | |  |  Y Y  \  |/    /\  ___/|  | \/
  \________|   \___/      \_______  /   __/|__| |__|__|_|  /__/_____ \\___  >__|   
                                  \/|__|                 \/         \/    \/       
                     ==== JV Optimizer [DEV2.5.1] ====
                     ==== Windows Toolbox         ====
"@

Write-Host $asciiLogo -ForegroundColor Cyan
Write-Host ""

function Write-LogTerminal($mensagem, $cor = "Gray") {
    $hora = Get-Date -Format "HH:mm:ss"
    Write-Host "[$hora] $mensagem" -ForegroundColor $cor
}

# 2. SISTEMA DE CADEADO POR ARQUIVO-CHAVE (SHA-256)
$hashAutorizado = "1EA5E93EE387C870371BA10A390397D387B6C0791EF12D478DCFE9311AEA256A"
Write-LogTerminal "[SEGURANCA] Verificando chave de autorizacao..." "Yellow"

$caminhosPossiveis = @(
    "C:\jv_auth.key",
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
    Write-LogTerminal "[ACESSO NEGADO] Chave de autorizacao nao encontrada ou assinatura SHA-256 invalida!" "Red"
    Start-Sleep -Seconds 4
    exit
}

Write-LogTerminal "[ACESSO LIBERADO] Chave validada com sucesso." "Green"
Write-LogTerminal "[INFO] Iniciando interface grafica [DEV2.5.1]..." "Cyan"

# 3. CARREGAMENTO DAS BIBLIOTECAS VISUAIS DO WINDOWS (WPF)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# 4. SPLASH SCREEN DE 2 SEGUNDOS (COM PISCAR NO 99%)
[xml]$splashXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Width="440" Height="230" WindowStartupLocation="CenterScreen" Topmost="True" ShowInTaskbar="False">
    <Border Background="#121621" BorderBrush="#2A3580" BorderThickness="1.5" CornerRadius="10" Padding="24">
        <Border.Effect>
            <DropShadowEffect Color="Black" BlurRadius="20" ShadowDepth="0" Opacity="0.75"/>
        </Border.Effect>
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <!-- Logo Vetorial JV + Tag DEV -->
            <StackPanel Grid.Row="0" Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,4,0,10">
                <Border Width="38" Height="38" CornerRadius="8" Background="#00005e" BorderBrush="#4C6EF5" BorderThickness="1" Margin="0,0,12,0">
                    <Path Data="M 10,9 L 15,9 L 15,22 C 15,26 11,28 7,26 L 8,23 C 10,24 12,23 12,21 Z M 18,9 L 21.5,9 L 25,21 L 28.5,9 L 32,9 L 26.8,26 L 23.2,26 Z"
                          Fill="White" Stretch="Uniform" Margin="6"/>
                </Border>
                <StackPanel VerticalAlignment="Center">
                    <StackPanel Orientation="Horizontal">
                        <TextBlock Text="JV OPTIMIZER" FontSize="20" FontWeight="Bold" Foreground="#F8FAFC"/>
                        <Border Background="#00005e" BorderBrush="#4C6EF5" BorderThickness="1" CornerRadius="4" Padding="6,1" Margin="8,0,0,0" VerticalAlignment="Center">
                            <TextBlock Text="DEV" FontSize="10" FontWeight="Bold" Foreground="#93C5FD"/>
                        </Border>
                    </StackPanel>
                    <TextBlock Text="Windows Performance &amp; System Toolbox" FontSize="11" Foreground="#94A3B8"/>
                </StackPanel>
            </StackPanel>

            <!-- Mensagem de Carregamento + Porcentagem -->
            <Grid Grid.Row="2" Margin="0,0,0,6">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <TextBlock Name="TxtSplashMsg" Grid.Column="0" Text="Acordando os hamsters do processador..." FontSize="12" Foreground="#CBD5E1"/>
                <TextBlock Name="TxtSplashPct" Grid.Column="1" Text="0%" FontSize="12" FontWeight="Bold" Foreground="#60A5FA"/>
            </Grid>

            <!-- Barra de Progresso -->
            <Border Grid.Row="3" Background="#1B2132" CornerRadius="4" Height="8" BorderBrush="#262F47" BorderThickness="1">
                <Border Name="BarSplashFill" HorizontalAlignment="Left" Width="0" CornerRadius="3">
                    <Border.Background>
                        <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                            <GradientStop Color="#00005e" Offset="0.0"/>
                            <GradientStop Color="#3B82F6" Offset="1.0"/>
                        </LinearGradientBrush>
                    </Border.Background>
                </Border>
            </Border>
        </Grid>
    </Border>
</Window>
'@

$splashReader = New-Object System.Xml.XmlNodeReader $splashXaml
$splashWin = [Windows.Markup.XamlReader]::Load($splashReader)
$txtSplashMsg = $splashWin.FindName("TxtSplashMsg")
$txtSplashPct = $splashWin.FindName("TxtSplashPct")
$barSplashFill = $splashWin.FindName("BarSplashFill")

$splashWin.Opacity = 0
$splashWin.Show()
for ($op = 0.0; $op -le 1.0; $op += 0.25) {
    $splashWin.Opacity = $op
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
    Start-Sleep -Milliseconds 25
}

$etapasSplash = @(
    @{ Pct = 15; Msg = "Acordando os hamsters do processador..."; Cor = "#CBD5E1"; Delay = 360 },
    @{ Pct = 38; Msg = "Organizando os registros baguncados do Windows..."; Cor = "#CBD5E1"; Delay = 420 },
    @{ Pct = 65; Msg = "Dando um cafe expresso para a memoria RAM..."; Cor = "#CBD5E1"; Delay = 420 },
    @{ Pct = 88; Msg = "Carregando ferramentas open-source e modulos..."; Cor = "#CBD5E1"; Delay = 380 },
    @{ Pct = 99; Msg = "Hackeando seu computador... Brincadeira!"; Cor = "#F87171"; Delay = 220 },
    @{ Pct = 100; Msg = "Tudo pronto! Abrindo o JV Optimizer..."; Cor = "#4ADE80"; Delay = 180 }
)

$larguraMaxBarra = 390
foreach ($etapa in $etapasSplash) {
    $txtSplashPct.Text = "$($etapa.Pct)%"
    $txtSplashMsg.Text = $etapa.Msg
    $txtSplashMsg.Foreground = $etapa.Cor
    $barSplashFill.Width = [math]::Round(($larguraMaxBarra * $etapa.Pct) / 100)
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
    Start-Sleep -Milliseconds $etapa.Delay
}

$splashWin.Close()

# 5. DICIONARIO DE TRADUCAO (PT-BR / EN-US)
$traducoes = @{
    "PT" = @{
        SearchHint     = "Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)"
        LegNormal      = "Normal: Seguro"
        LegAmarelo     = "Amarelo: Se necessario"
        LegLaranja     = "Laranja: Bom em PC / Ruim em Notebook"
        LegVermelho    = "Vermelho: Alto Impacto / Risco"
        TabAuto        = "Auto"
        TabOtimizar    = "Otimizar"
        TabEnergia     = "Energia"
        TabPersonalizar= "Personalizar"
        TabApps        = "Apps"
        TabBloat       = "Bloat"
        TabUpdates     = "Atualizacoes"
        TabFerramentas = "Ferramentas"
        TabInfo        = "Info"
        ChkRestore     = "Criar Ponto de Restauracao antes (Recomendado)"
        ChkDelKey      = "Remover arquivo-chave deste PC ao fechar"
        BtnSaveProf    = "Salvar Perfil"
        BtnLoadProf    = "Carregar Perfil"
        BtnOptimize    = "OTIMIZAR AGORA"
        StatusPronto   = "Pronto. Interface DEV2.5.1 carregada."
        SelCount       = "0 opcoes selecionadas"
        SetTitle       = "Configuracoes do JV Optimizer"
        SetBack        = "Voltar (Esc)"
        SetGridLabel   = "Alinhamento em Grade Tecnica (Modo de Teste)"
        SetGridDesc    = "Exibe linhas divisórias sutis e espacamento estruturado nas abas para comparacao visual."
        SetEmptyNote   = "Mais configuracoes do aplicativo serao adicionadas nas proximas etapas."
        SecAuto        = "Auto Helper - Diagnostico Inteligente"
        DescAuto       = "Na etapa da aba Auto, o Auto Helper fara a leitura automatica do seu PC, detectara jogos instalados e recomendara o melhor Plano de Energia e Preset (Para Jogar vs. Recomendado)."
        SecOtim        = "Otimizacoes do Sistema & Semaforo"
        DescOtim       = "Aqui ficarao todas as opcoes individuais separadas pelas 4 cores (Normal, Amarelo, Laranja, Vermelho e cores metade-a-metade) + os 5 Presets no final."
        SecEnerg       = "Gerenciamento Avancado de Energia"
        DescEnerg      = "Aqui ficarao os 4 planos nativos do Windows (incluindo Desempenho Maximo), planos OEM detectados no PC, planos customizados seguros e importador de arquivos .pow."
        SecPers        = "Personalizacao & Aparencia do Windows"
        DescPers       = "Aqui ficarao os 3 niveis de Efeitos Visuais, Dark Mode, Menu Classico Win 11, BSoD/Logon Verbose, Aceleracao do Mouse e ajustes da Barra de Tarefas."
        SecApps        = "Instalador Rapido via WinGet"
        DescApps       = "Aqui ficarao as categorias expansiveis (+ Navegadores, + Comunicacao, + Jogos & Emuladores, + Multimidia, + Utilitarios) para instalacao silenciosa."
        SecBloat       = "Gerenciador de Aplicativos Nativos (Bloatware)"
        DescBloat      = "Aqui voce podera Remover ou Instalar de volta aplicativos nativos do Windows, Xbox, OneDrive e Edge."
        SecUpd         = "Politicas do Windows Update"
        DescUpd        = "Aqui ficarao os 3 cartoes de perfil: Recomendado, Padrao do Windows e Desativar Atualizacoes."
        SecFerr        = "Ferramentas Rapidas & Reparos"
        DescFerr       = "Aqui ficarao atalhos para Configuracoes (ms-settings:), Painel de Controle Classico, Startup Manager, SFC/DISM, O&O ShutUp10++ e DDU."
        SecInfo        = "Hardware, Drivers & Saude do Sistema"
        DescInfo       = "Na proxima etapa (DEV3), esta aba mostrara todas as pecas do PC, versao/data dos drivers, alertas em vermelho e saude de SSD/Bateria."
    }
    "EN" = @{
        SearchHint     = "Search tweaks, apps or tools... (Ctrl+F)"
        LegNormal      = "Normal: Safe"
        LegAmarelo     = "Yellow: If needed"
        LegLaranja     = "Orange: Good on Desktop / Bad on Laptop"
        LegVermelho    = "Red: High Impact / Risk"
        TabAuto        = "Auto"
        TabOtimizar    = "Optimize"
        TabEnergia     = "Power"
        TabPersonalizar= "Customize"
        TabApps        = "Apps"
        TabBloat       = "Bloat"
        TabUpdates     = "Updates"
        TabFerramentas = "Tools"
        TabInfo        = "Info"
        ChkRestore     = "Create Restore Point first (Recommended)"
        ChkDelKey      = "Remove key file from this PC on exit"
        BtnSaveProf    = "Save Profile"
        BtnLoadProf    = "Load Profile"
        BtnOptimize    = "OPTIMIZE NOW"
        StatusPronto   = "Ready. DEV2.5.1 interface loaded."
        SelCount       = "0 options selected"
        SetTitle       = "JV Optimizer Settings"
        SetBack        = "Back (Esc)"
        SetGridLabel   = "Technical Grid Alignment (Test Mode)"
        SetGridDesc    = "Displays subtle divider lines and structured spacing inside tabs for visual comparison."
        SetEmptyNote   = "More application settings will be added in upcoming stages."
        SecAuto        = "Auto Helper - Smart Diagnostics"
        DescAuto       = "In the Auto tab stage, Auto Helper will automatically scan your PC, detect installed games, and recommend the best Power Plan and Preset (Gaming vs. Recommended)."
        SecOtim        = "System Optimizations & Traffic Light"
        DescOtim       = "Here will be all individual options separated by the 4 colors (Normal, Yellow, Orange, Red and split half-and-half colors) + the 5 Presets at the end."
        SecEnerg       = "Advanced Power Management"
        DescEnerg      = "Here will be the 4 native Windows plans (including Ultimate Performance), detected OEM plans, safe custom plans and .pow file importer."
        SecPers        = "Windows Customization & Appearance"
        DescPers       = "Here will be the 3 Visual Effects levels, Dark Mode, Win 11 Classic Menu, BSoD/Logon Verbose, Mouse Acceleration and Taskbar tweaks."
        SecApps        = "Quick Installer via WinGet"
        DescApps       = "Here will be expandable categories (+ Browsers, + Communication, + Games & Emulators, + Media, + Utilities) for silent installation."
        SecBloat       = "Built-in Apps Manager (Bloatware)"
        DescBloat      = "Here you will be able to Remove or Reinstall built-in Windows apps, Xbox, OneDrive and Edge."
        SecUpd         = "Windows Update Policies"
        DescUpd        = "Here will be the 3 profile cards: Recommended, Windows Default and Disable Updates."
        SecFerr        = "Quick Tools & Repairs"
        DescFerr       = "Here will be shortcuts to Settings (ms-settings:), Classic Control Panel, Startup Manager, SFC/DISM, O&O ShutUp10++ and DDU."
        SecInfo        = "Hardware, Drivers & System Health"
        DescInfo       = "In the next stage (DEV3), this tab will display all PC specs, driver versions/dates, red alerts and SSD/Battery health."
    }
}

# 6. CALCULO DE TAMANHO RESPONSIVO PARA QUALQUER MONITOR
$workArea = [System.Windows.SystemParameters]::WorkArea
$winWidth  = [math]::Min(1120, [math]::Max(860, [math]::Round($workArea.Width * 0.85)))
$winHeight = [math]::Min(700,  [math]::Max(560, [math]::Round($workArea.Height * 0.85)))

# 7. JANELA PRINCIPAL XAML (ARDOSIA ABISSAL UNIFORME + BARRA SUPERIOR COMPLETA)
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="JV Optimizer" Width="$winWidth" Height="$winHeight"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen" FontFamily="Segoe UI">

    <Window.Resources>
        <!-- Botao Padrao -->
        <Style TargetType="Button">
            <Setter Property="Background" Value="#1B2234"/>
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="BorderBrush" Value="#2D3752"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="11,5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#00005e"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#4C6EF5"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Toggle Switch Estilo Windows 11 -->
        <Style x:Key="Win11Toggle" TargetType="CheckBox">
            <Setter Property="Foreground" Value="#E2E8F0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Border Name="Track" Width="38" Height="20" CornerRadius="10" Background="#252D42" BorderBrush="#3B4664" BorderThickness="1" Margin="0,0,10,0">
                                <Ellipse Name="Thumb" Width="14" Height="14" Fill="#CBD5E1" HorizontalAlignment="Left" Margin="2,0,0,0"/>
                            </Border>
                            <ContentPresenter VerticalAlignment="Center"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Track" Property="Background" Value="#00005e"/>
                                <Setter TargetName="Track" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter TargetName="Thumb" Property="Fill" Value="White"/>
                                <Setter TargetName="Thumb" Property="HorizontalAlignment" Value="Right"/>
                                <Setter TargetName="Thumb" Property="Margin" Value="0,0,2,0"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Tooltip Discreto e Nativo -->
        <Style TargetType="ToolTip">
            <Setter Property="Background" Value="#1E2433"/>
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="BorderBrush" Value="#3B486B"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="10,6"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>

        <!-- Estilo das Abas com Indicador Inferior -->
        <Style TargetType="TabItem">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="#94A3B8"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="12,8"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="TabBd" Background="{TemplateBinding Background}" BorderBrush="Transparent"
                                BorderThickness="0,0,0,2.5" Padding="{TemplateBinding Padding}" Margin="1,0">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="TabBd" Property="Background" Value="#192033"/>
                                <Setter TargetName="TabBd" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="TabBd" Property="Background" Value="#161C2C"/>
                                <Setter Property="Foreground" Value="#E2E8F0"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Cores Metade-a-Metade Preparadas para o Semaforo -->
        <LinearGradientBrush x:Key="SplitLaranjaVermelho" StartPoint="0,0" EndPoint="1,0">
            <GradientStop Color="#FB923C" Offset="0.49"/>
            <GradientStop Color="#F87171" Offset="0.51"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="SplitLaranjaAmarelo" StartPoint="0,0" EndPoint="1,0">
            <GradientStop Color="#FB923C" Offset="0.49"/>
            <GradientStop Color="#FACC15" Offset="0.51"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="SplitAmareloVermelho" StartPoint="0,0" EndPoint="1,0">
            <GradientStop Color="#FACC15" Offset="0.49"/>
            <GradientStop Color="#F87171" Offset="0.51"/>
        </LinearGradientBrush>
    </Window.Resources>

    <!-- MOLDURA PRINCIPAL ARDOSIA ABISSAL (#121621) -->
    <Border Background="#121621" BorderBrush="#262F47" BorderThickness="1" CornerRadius="8">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="46"/>   <!-- Linha 0: Barra Superior (Logo + Pesquisa + Idioma + Engrenagem + Controles Janela) -->
                <RowDefinition Height="Auto"/> <!-- Linha 1: Barra de Abas Exclusiva -->
                <RowDefinition Height="Auto"/> <!-- Linha 2: Legenda do Semaforo -->
                <RowDefinition Height="*"/>    <!-- Linha 3: Conteudo Central / Settings Overlay -->
                <RowDefinition Height="Auto"/> <!-- Linha 4: Rodape Fixo -->
            </Grid.RowDefinitions>

            <!-- LINHA 0: CABECALHO SUPERIOR ARRASTAVEL -->
            <Border Name="TopDragBar" Grid.Row="0" Background="#0F131D" CornerRadius="8,8,0,0" BorderBrush="#20273B" BorderThickness="0,0,0,1" Padding="14,0">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <!-- Logo Vetorial JV + Titulo + Tag DEV -->
                    <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                        <Border Width="26" Height="26" CornerRadius="6" Background="#00005e" BorderBrush="#3B5BDB" BorderThickness="1" Margin="0,0,9,0">
                            <Path Data="M 10,9 L 15,9 L 15,22 C 15,26 11,28 7,26 L 8,23 C 10,24 12,23 12,21 Z M 18,9 L 21.5,9 L 25,21 L 28.5,9 L 32,9 L 26.8,26 L 23.2,26 Z"
                                  Fill="White" Stretch="Uniform" Margin="4"/>
                        </Border>
                        <TextBlock Text="JV Optimizer" FontSize="15" FontWeight="Bold" Foreground="#F8FAFC" VerticalAlignment="Center"/>
                        <Border Background="#00005e" BorderBrush="#3B5BDB" BorderThickness="1" CornerRadius="4" Padding="6,1" Margin="8,0,0,0" VerticalAlignment="Center">
                            <TextBlock Text="DEV" FontSize="10" FontWeight="Bold" Foreground="#93C5FD"/>
                        </Border>
                    </StackPanel>

                    <!-- BARRA DE PESQUISA COM BOTAO X VISIVEL -->
                    <Border Grid.Column="2" Background="#171C2B" BorderBrush="#2A344D" BorderThickness="1" CornerRadius="5" Width="270" Height="30" Margin="0,0,10,0" VerticalAlignment="Center">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="26"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="26"/>
                            </Grid.ColumnDefinitions>
                            <!-- Lupa Vetorial -->
                            <Path Grid.Column="0" Data="M 11,2 A 9,9 0 1,0 17.3,17.3 L 22,22 L 23.4,20.6 L 18.7,15.9 A 9,9 0 0,0 11,2 Z M 11,4 A 7,7 0 1,1 4,11 A 7,7 0 0,1 11,4 Z"
                                  Fill="#64748B" Stretch="Uniform" Width="13" Height="13" HorizontalAlignment="Center" VerticalAlignment="Center"/>

                            <!-- Placeholder + TextBox -->
                            <TextBlock Name="TxtSearchPlaceholder" Grid.Column="1" Text="Pesquisar... (Ctrl+F)" Foreground="#64748B" FontSize="12" VerticalAlignment="Center" IsHitTestVisible="False"/>
                            <TextBox Name="TxtSearch" Grid.Column="1" Background="Transparent" BorderThickness="0" Foreground="#F8FAFC" CaretBrush="White" FontSize="12" VerticalContentAlignment="Center"/>

                            <!-- Botao X para limpar busca -->
                            <Button Name="BtnClearSearch" Grid.Column="2" Content="✕" FontSize="11" Padding="0" Background="Transparent" BorderThickness="0" Foreground="#94A3B8" ToolTip="Limpar pesquisa"/>
                        </Grid>
                    </Border>

                    <!-- CONTROLES DA DIREITA: IDIOMA + ENGRENAGEM + MIN/MAX/CLOSE -->
                    <StackPanel Grid.Column="3" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnPT" Content="PT-BR" FontSize="11" Padding="8,4" Margin="0,0,4,0"/>
                        <Button Name="BtnEN" Content="EN-US" FontSize="11" Padding="8,4" Margin="0,0,10,0"/>

                        <!-- BOTAO DE ENGRENAGEM (SETTINGS) COM ICONE VETORIAL -->
                        <Button Name="BtnSettings" Width="32" Height="30" Padding="0" Margin="0,0,10,0" ToolTip="Configuracoes (Settings)">
                            <Path Data="M 12,15.5 A 3.5,3.5 0 0,1 8.5,12 A 3.5,3.5 0 0,1 12,8.5 A 3.5,3.5 0 0,1 15.5,12 A 3.5,3.5 0 0,1 12,15.5 M 19.43,12.97 C 19.47,12.65 19.5,12.33 19.5,12 C 19.5,11.67 19.47,11.34 19.43,11 L 21.54,9.37 C 21.73,9.22 21.78,8.95 21.66,8.73 L 19.66,5.27 C 19.54,5.05 19.27,4.96 19.05,5.05 L 16.56,6.05 C 16.04,5.66 15.5,5.32 14.87,5.07 L 14.5,2.42 C 14.46,2.18 14.25,2 14,2 L 10,2 C 9.75,2 9.54,2.18 9.5,2.42 L 9.13,5.07 C 8.5,5.32 7.96,5.66 7.44,6.05 L 4.95,5.05 C 4.73,4.96 4.46,5.05 4.34,5.27 L 2.34,8.73 C 2.21,8.95 2.27,9.22 2.46,9.37 L 4.57,11 C 4.53,11.34 4.5,11.67 4.5,12 C 4.5,12.33 4.53,12.65 4.57,12.97 L 2.46,14.63 C 2.27,14.78 2.21,15.05 2.34,15.27 L 4.34,18.73 C 4.46,18.95 4.73,19.03 4.95,18.95 L 7.44,17.94 C 7.96,18.34 8.5,18.68 9.13,18.93 L 9.5,21.58 C 9.54,21.82 9.75,22 10,22 L 14,22 C 14.25,22 14.46,21.82 14.5,21.58 L 14.87,18.93 C 15.5,18.67 16.04,18.34 16.56,17.94 L 19.05,18.95 C 19.27,19.03 19.54,18.95 19.66,18.73 L 21.66,15.27 C 21.78,15.05 21.73,14.78 21.54,14.63 L 19.43,12.97 Z"
                                  Fill="#E2E8F0" Stretch="Uniform" Width="16" Height="16"/>
                        </Button>

                        <!-- Botoes Nativos Personalizados da Janela -->
                        <Button Name="BtnMin" Content="—" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Foreground="#94A3B8"/>
                        <Button Name="BtnMax" Content="□" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Foreground="#94A3B8"/>
                        <Button Name="BtnClose" Content="✕" Width="32" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Foreground="#F87171"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LINHA 1: BARRA EXCLUSIVA DAS 9 ABAS -->
            <Border Grid.Row="1" Background="#151A28" BorderBrush="#20273B" BorderThickness="0,0,0,1" Padding="12,0">
                <TabControl Name="MainTabs" Background="Transparent" BorderThickness="0" Padding="0">
                    <TabItem Name="TabAuto" Header="Auto"/>
                    <TabItem Name="TabOtimizar" Header="Otimizar" IsSelected="True"/>
                    <TabItem Name="TabEnergia" Header="Energia"/>
                    <TabItem Name="TabPersonalizar" Header="Personalizar"/>
                    <TabItem Name="TabApps" Header="Apps"/>
                    <TabItem Name="TabBloat" Header="Bloat"/>
                    <TabItem Name="TabUpdates" Header="Atualizacoes"/>
                    <TabItem Name="TabFerramentas" Header="Ferramentas"/>
                    <TabItem Name="TabInfo" Header="Info"/>
                </TabControl>
            </Border>

            <!-- LINHA 2: LEGENDA DO SEMAFORO -->
            <Border Grid.Row="2" Background="#10141F" BorderBrush="#20273B" BorderThickness="0,0,0,1" Padding="12,6">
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

            <!-- LINHA 3: AREA DE CONTEUDO DAS ABAS + PAINEL OVERLAY DE SETTINGS -->
            <Grid Grid.Row="3" Margin="16,14">
                <!-- Conteudo Principal das Abas -->
                <Border Name="ContentContainer" Background="#161B29" BorderBrush="#232B40" BorderThickness="1" CornerRadius="6" Padding="18">
                    <StackPanel>
                        <TextBlock Name="TxtSectionTitle" Text="Titulo da Secao" FontSize="16" FontWeight="Bold" Foreground="#F8FAFC" Margin="0,0,0,6"/>
                        <Border Name="GridDividerLine" Height="1" Background="#26304A" Margin="0,0,0,12" Visibility="Collapsed"/>
                        <TextBlock Name="TxtSectionDesc" Text="Descricao da aba." FontSize="13.5" Foreground="#CBD5E1" TextWrapping="Wrap" LineHeight="20"/>

                        <!-- Exemplo Visual Discreto do Alinhamento em Grade quando ativado -->
                        <Border Name="GridSampleBox" Visibility="Collapsed" Margin="0,16,0,0" BorderBrush="#26304A" BorderThickness="1" CornerRadius="4" Padding="12" Background="#131825">
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="1"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Grid.Column="0" Text="Coluna Tecnica A (Alinhamento Ativo)" Foreground="#94A3B8" FontSize="12"/>
                                <Border Grid.Column="1" Background="#26304A"/>
                                <TextBlock Grid.Column="2" Text="Coluna Tecnica B (Alinhamento Ativo)" Foreground="#94A3B8" FontSize="12" Margin="12,0,0,0"/>
                            </Grid>
                        </Border>
                    </StackPanel>
                </Border>

                <!-- PAINEL DE SETTINGS (OCULTO POR PADRAO, ABRE NA ENGRENAGEM) -->
                <Border Name="SettingsOverlay" Visibility="Collapsed" Background="#141926" BorderBrush="#3B5BDB" BorderThickness="1" CornerRadius="6" Padding="20">
                    <Grid>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <!-- Topo das Settings com Botao Voltar -->
                        <Grid Grid.Row="0" Margin="0,0,0,14">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Name="TxtSetTitle" Grid.Column="0" Text="Configuracoes do JV Optimizer" FontSize="17" FontWeight="Bold" Foreground="#F8FAFC" VerticalAlignment="Center"/>
                            <Button Name="BtnCloseSettings" Grid.Column="1" Content="Voltar (Esc)" Background="#00005e" BorderBrush="#4C6EF5" Padding="14,6"/>
                        </Grid>

                        <!-- Unica Opcao Temporaria de Teste (Alinhamento em Grade) -->
                        <StackPanel Grid.Row="1">
                            <Border Background="#192030" BorderBrush="#26304A" BorderThickness="1" CornerRadius="6" Padding="14">
                                <StackPanel>
                                    <CheckBox Name="ChkGridAlign" Style="{StaticResource Win11Toggle}" Content="Alinhamento em Grade Tecnica (Modo de Teste)" IsChecked="False"/>
                                    <TextBlock Name="TxtSetGridDesc" Text="Exibe linhas divisorias sutis e espacamento estruturado nas abas para comparacao visual."
                                               FontSize="12" Foreground="#94A3B8" Margin="48,4,0,0" TextWrapping="Wrap"/>
                                </StackPanel>
                            </Border>

                            <TextBlock Name="TxtSetEmptyNote" Text="Mais configuracoes do aplicativo serao adicionadas nas proximas etapas."
                                       FontSize="12" Foreground="#64748B" Margin="4,14,0,0" FontStyle="Italic"/>
                        </StackPanel>
                    </Grid>
                </Border>
            </Grid>

            <!-- LINHA 4: RODAPE FIXO COM TOGGLE SWITCHES, LED DE STATUS E PROGRESSBAR -->
            <Border Grid.Row="4" Background="#0F131D" BorderBrush="#20273B" BorderThickness="0,1,0,0" CornerRadius="0,0,8,8" Padding="16,10">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,6">
                            <CheckBox Name="ChkRestore" Style="{StaticResource Win11Toggle}" Content="Criar Ponto de Restauracao antes (Recomendado)" IsChecked="True" Margin="0,0,18,0"/>
                            <CheckBox Name="ChkDelKey" Style="{StaticResource Win11Toggle}" Content="Remover arquivo-chave deste PC ao fechar" IsChecked="False" Foreground="#FACC15"/>
                        </StackPanel>

                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Ellipse Width="8" Height="8" Fill="#4ADE80" Margin="0,0,7,0"/>
                            <TextBlock Name="TxtStatus" Text="Pronto." FontSize="11.5" Foreground="#94A3B8"/>
                            <TextBlock Text="  •  " FontSize="11.5" Foreground="#475569"/>
                            <TextBlock Name="TxtSelCount" Text="0 opcoes selecionadas" FontSize="11.5" Foreground="#60A5FA"/>
                        </StackPanel>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnSaveProf" Content="Salvar Perfil" Margin="0,0,8,0"/>
                        <Button Name="BtnLoadProf" Content="Carregar Perfil" Margin="0,0,12,0"/>
                        <Button Name="BtnOptimize" Content="OTIMIZAR AGORA" Background="#00005e" BorderBrush="#4C6EF5" Padding="18,9" FontSize="13"/>
                    </StackPanel>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
"@

# 8. CARREGAMENTO E EVENTOS DA INTERFACE
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$idiomaAtual = "PT"

$ui = @{
    TopDragBar          = $window.FindName("TopDragBar")
    BtnMin              = $window.FindName("BtnMin")
    BtnMax              = $window.FindName("BtnMax")
    BtnClose            = $window.FindName("BtnClose")
    BtnPT               = $window.FindName("BtnPT")
    BtnEN               = $window.FindName("BtnEN")
    BtnSettings         = $window.FindName("BtnSettings")
    BtnCloseSettings    = $window.FindName("BtnCloseSettings")
    SettingsOverlay     = $window.FindName("SettingsOverlay")
    ContentContainer    = $window.FindName("ContentContainer")
    ChkGridAlign        = $window.FindName("ChkGridAlign")
    GridDividerLine     = $window.FindName("GridDividerLine")
    GridSampleBox       = $window.FindName("GridSampleBox")
    TxtSearch           = $window.FindName("TxtSearch")
    TxtSearchPlaceholder= $window.FindName("TxtSearchPlaceholder")
    BtnClearSearch      = $window.FindName("BtnClearSearch")
    MainTabs            = $window.FindName("MainTabs")
    TabAuto             = $window.FindName("TabAuto")
    TabOtimizar         = $window.FindName("TabOtimizar")
    TabEnergia          = $window.FindName("TabEnergia")
    TabPersonalizar     = $window.FindName("TabPersonalizar")
    TabApps             = $window.FindName("TabApps")
    TabBloat            = $window.FindName("TabBloat")
    TabUpdates          = $window.FindName("TabUpdates")
    TabFerramentas      = $window.FindName("TabFerramentas")
    TabInfo             = $window.FindName("TabInfo")
    TxtLegNormal        = $window.FindName("TxtLegNormal")
    TxtLegAmarelo       = $window.FindName("TxtLegAmarelo")
    TxtLegLaranja       = $window.FindName("TxtLegLaranja")
    TxtLegVermelho      = $window.FindName("TxtLegVermelho")
    TxtSectionTitle     = $window.FindName("TxtSectionTitle")
    TxtSectionDesc      = $window.FindName("TxtSectionDesc")
    TxtSetTitle         = $window.FindName("TxtSetTitle")
    TxtSetGridDesc      = $window.FindName("TxtSetGridDesc")
    TxtSetEmptyNote     = $window.FindName("TxtSetEmptyNote")
    ChkRestore          = $window.FindName("ChkRestore")
    ChkDelKey           = $window.FindName("ChkDelKey")
    BtnSaveProf         = $window.FindName("BtnSaveProf")
    BtnLoadProf         = $window.FindName("BtnLoadProf")
    BtnOptimize         = $window.FindName("BtnOptimize")
    TxtStatus           = $window.FindName("TxtStatus")
    TxtSelCount         = $window.FindName("TxtSelCount")
}

# Arrastar janela e botoes Min / Max / Close
$ui.TopDragBar.Add_MouseLeftButtonDown({
    if ($_.ChangedButton -eq 'Left') { $window.DragMove() }
})
$ui.BtnMin.Add_Click({ $window.WindowState = 'Minimized' })
$ui.BtnMax.Add_Click({
    if ($window.WindowState -eq 'Maximized') { $window.WindowState = 'Normal' }
    else { $window.WindowState = 'Maximized' }
})
$ui.BtnClose.Add_Click({ $window.Close() })

# Barra de Pesquisa + Botao Limpar (X)
$ui.TxtSearch.Add_TextChanged({
    if ([string]::IsNullOrEmpty($ui.TxtSearch.Text)) {
        $ui.TxtSearchPlaceholder.Visibility = "Visible"
    } else {
        $ui.TxtSearchPlaceholder.Visibility = "Collapsed"
    }
})
$ui.BtnClearSearch.Add_Click({
    $ui.TxtSearch.Text = ""
    $ui.TxtSearch.Focus()
})

# Abrir e Fechar Settings (Engrenagem)
$ui.BtnSettings.Add_Click({
    if ($ui.SettingsOverlay.Visibility -eq "Visible") {
        $ui.SettingsOverlay.Visibility = "Collapsed"
        $ui.ContentContainer.Visibility = "Visible"
    } else {
        $ui.ContentContainer.Visibility = "Collapsed"
        $ui.SettingsOverlay.Visibility = "Visible"
    }
})
$ui.BtnCloseSettings.Add_Click({
    $ui.SettingsOverlay.Visibility = "Collapsed"
    $ui.ContentContainer.Visibility = "Visible"
})

# Interruptor Temporario do Alinhamento em Grade Tecnica
$ui.ChkGridAlign.Add_Checked({
    $ui.GridDividerLine.Visibility = "Visible"
    $ui.GridSampleBox.Visibility = "Visible"
})
$ui.ChkGridAlign.Add_Unchecked({
    $ui.GridDividerLine.Visibility = "Collapsed"
    $ui.GridSampleBox.Visibility = "Collapsed"
})

# Atalhos de Teclado: Ctrl+F (Pesquisa) e Esc (Fechar Settings / Limpar Pesquisa)
$window.Add_KeyDown({
    param($sender, $e)
    if ($e.Key -eq 'F' -and ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control)) {
        $ui.TxtSearch.Focus()
        $e.Handled = $true
    }
    elseif ($e.Key -eq 'Escape') {
        if ($ui.SettingsOverlay.Visibility -eq "Visible") {
            $ui.SettingsOverlay.Visibility = "Collapsed"
            $ui.ContentContainer.Visibility = "Visible"
            $e.Handled = $true
        } elseif (-not [string]::IsNullOrEmpty($ui.TxtSearch.Text)) {
            $ui.TxtSearch.Text = ""
            $e.Handled = $true
        }
    }
})

# Atualiza texto central conforme a aba clicada
function Atualizar-ConteudoAba {
    $t = $traducoes[$script:idiomaAtual]
    $abaSelecionada = $ui.MainTabs.SelectedItem.Name
    switch ($abaSelecionada) {
        "TabAuto"         { $ui.TxtSectionTitle.Text = $t.SecAuto;  $ui.TxtSectionDesc.Text = $t.DescAuto }
        "TabOtimizar"     { $ui.TxtSectionTitle.Text = $t.SecOtim;  $ui.TxtSectionDesc.Text = $t.DescOtim }
        "TabEnergia"      { $ui.TxtSectionTitle.Text = $t.SecEnerg; $ui.TxtSectionDesc.Text = $t.DescEnerg }
        "TabPersonalizar" { $ui.TxtSectionTitle.Text = $t.SecPers;  $ui.TxtSectionDesc.Text = $t.DescPers }
        "TabApps"         { $ui.TxtSectionTitle.Text = $t.SecApps;  $ui.TxtSectionDesc.Text = $t.DescApps }
        "TabBloat"        { $ui.TxtSectionTitle.Text = $t.SecBloat; $ui.TxtSectionDesc.Text = $t.DescBloat }
        "TabUpdates"      { $ui.TxtSectionTitle.Text = $t.SecUpd;   $ui.TxtSectionDesc.Text = $t.DescUpd }
        "TabFerramentas"  { $ui.TxtSectionTitle.Text = $t.SecFerr;  $ui.TxtSectionDesc.Text = $t.DescFerr }
        "TabInfo"         { $ui.TxtSectionTitle.Text = $t.SecInfo;  $ui.TxtSectionDesc.Text = $t.DescInfo }
    }
}

$ui.MainTabs.Add_SelectionChanged({
    if ($ui.SettingsOverlay.Visibility -eq "Visible") {
        $ui.SettingsOverlay.Visibility = "Collapsed"
        $ui.ContentContainer.Visibility = "Visible"
    }
    Atualizar-ConteudoAba
})

function Aplicar-Idioma([string]$lang) {
    $script:idiomaAtual = $lang
    $t = $traducoes[$lang]

    $ui.TxtSearchPlaceholder.Text = $t.SearchHint
    $ui.TxtLegNormal.Text         = $t.LegNormal
    $ui.TxtLegAmarelo.Text        = $t.LegAmarelo
    $ui.TxtLegLaranja.Text        = $t.LegLaranja
    $ui.TxtLegVermelho.Text       = $t.LegVermelho
    $ui.TabAuto.Header            = $t.TabAuto
    $ui.TabOtimizar.Header        = $t.TabOtimizar
    $ui.TabEnergia.Header         = $t.TabEnergia
    $ui.TabPersonalizar.Header    = $t.TabPersonalizar
    $ui.TabApps.Header            = $t.TabApps
    $ui.TabBloat.Header           = $t.TabBloat
    $ui.TabUpdates.Header         = $t.TabUpdates
    $ui.TabFerramentas.Header     = $t.TabFerramentas
    $ui.TabInfo.Header            = $t.TabInfo
    $ui.ChkRestore.Content        = $t.ChkRestore
    $ui.ChkDelKey.Content         = $t.ChkDelKey
    $ui.BtnSaveProf.Content       = $t.BtnSaveProf
    $ui.BtnLoadProf.Content       = $t.BtnLoadProf
    $ui.BtnOptimize.Content       = $t.BtnOptimize
    $ui.TxtStatus.Text            = $t.StatusPronto
    $ui.TxtSelCount.Text          = $t.SelCount
    $ui.TxtSetTitle.Text          = $t.SetTitle
    $ui.BtnCloseSettings.Content  = $t.SetBack
    $ui.ChkGridAlign.Content      = $t.SetGridLabel
    $ui.TxtSetGridDesc.Text       = $t.SetGridDesc
    $ui.TxtSetEmptyNote.Text      = $t.SetEmptyNote

    if ($lang -eq "PT") {
        $ui.BtnPT.Background = "#00005e"
        $ui.BtnPT.BorderBrush = "#4C6EF5"
        $ui.BtnEN.Background = "#1B2234"
        $ui.BtnEN.BorderBrush = "#2D3752"
    } else {
        $ui.BtnEN.Background = "#00005e"
        $ui.BtnEN.BorderBrush = "#4C6EF5"
        $ui.BtnPT.Background = "#1B2234"
        $ui.BtnPT.BorderBrush = "#2D3752"
    }

    Atualizar-ConteudoAba
}

$ui.BtnPT.Add_Click({ Aplicar-Idioma "PT" })
$ui.BtnEN.Add_Click({ Aplicar-Idioma "EN" })

# Fade-In suave ao abrir a janela principal
$window.Opacity = 0
$window.Add_Loaded({
    for ($op = 0.0; $op -le 1.0; $op += 0.25) {
        $window.Opacity = $op
        [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        Start-Sleep -Milliseconds 20
    }
})

$window.Add_Closed({
    if ($ui.ChkDelKey.IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Arquivo-chave removido deste computador conforme solicitado." "Yellow"
    }
    Write-LogTerminal "[INFO] JV Optimizer [DEV2.5.1] encerrado." "Cyan"
})

Aplicar-Idioma "PT"
[void]$window.ShowDialog()
