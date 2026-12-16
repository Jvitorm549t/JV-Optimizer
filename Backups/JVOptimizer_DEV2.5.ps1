# ==============================================================================
# JV OPTIMIZER [DEV2.5] - SPLASH SCREEN 2S + VISUAL LIMPO + SETTINGS
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Clear-Host

# 1. LOGO ASCII "JV" NO TERMINAL COM VERSAO DEV ATUAL
$asciiLogo = @"
       ____.____   ____   ________          __  .__        .__                     
      |    |\   \ /   /   \_____  \ _______/  |_|__| _____ |__|_______ ___________ 
      |    | \   Y   /     /   |   \\____ \   __\  |/     \|  \___   // __ \_  __ \
  /\__|    |  \     /     /    |    \  |_> >  | |  |  Y Y  \  |/    /\  ___/|  | \/
  \________|   \___/      \_______  /   __/|__| |__|__|_|  /__/_____ \\___  >__|   
                                  \/|__|                 \/         \/    \/       
                        ==== JV Optimizer [DEV2.5] ====
                        ==== Windows Toolbox       ====
"@

Write-Host $asciiLogo -ForegroundColor Cyan
Write-Host ""

function Write-LogTerminal($mensagem, $cor = "Gray") {
    $hora = Get-Date -Format "HH:mm:ss"
    Write-Host "[$hora] $mensagem" -ForegroundColor $cor
}

# 2. SISTEMA DE CADEADO POR ARQUIVO-CHAVE (SHA-256)
$hashAutorizado = "1EA5E93EE387C870371BA10A390397D387B6C0791EF12D478DCFE9311AEA256A"
Write-LogTerminal "[SEGURANCA] Verificando chave de autorizacao jv_auth.key..." "Yellow"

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
    Write-LogTerminal "[ACESSO NEGADO] Chave jv_auth.key nao encontrada ou assinatura SHA-256 invalida!" "Red"
    Write-LogTerminal "Coloque o arquivo jv_auth.key valido em C:\, Desktop ou na raiz de um pendrive." "DarkGray"
    Start-Sleep -Seconds 4
    exit
}

Write-LogTerminal "[ACESSO LIBERADO] Chave validada com sucesso em: $chaveEncontrada" "Green"
Write-LogTerminal "[INFO] Iniciando interface grafica WPF..." "Cyan"

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# 3. SPLASH SCREEN ANIMADA DE 2 SEGUNDOS (COM PIADA NO 99%)
[xml]$splashXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Width="440" Height="220" WindowStartupLocation="CenterScreen" Topmost="True">
    <Border Background="#121621" BorderBrush="#26314D" BorderThickness="1" CornerRadius="10" Padding="24">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <!-- Cabecalho com Logo Vetorial JV + Tag DEV -->
            <StackPanel Grid.Row="0" Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,4,0,12">
                <Grid Width="34" Height="34" Margin="0,0,10,0">
                    <Polygon Points="17,1 32,9 32,25 17,33 2,25 2,9" Fill="#00005e" Stroke="#4C6EF5" StrokeThickness="1.5"/>
                    <TextBlock Text="JV" Foreground="White" FontWeight="Bold" FontSize="13" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Grid>
                <TextBlock Text="JV OPTIMIZER" Foreground="#F1F5F9" FontSize="20" FontWeight="Bold" VerticalAlignment="Center"/>
                <Border Background="#1B254B" BorderBrush="#3B5BDB" BorderThickness="1" CornerRadius="4" Padding="6,2" Margin="8,0,0,0" VerticalAlignment="Center">
                    <TextBlock Text="DEV" Foreground="#93C5FD" FontSize="10" FontWeight="Bold"/>
                </Border>
            </StackPanel>

            <!-- Mensagem de Carregamento -->
            <TextBlock Grid.Row="1" Name="TxtSplashMsg" Text="Acordando os hamsters do processador..."
                       Foreground="#CBD5E1" FontSize="13" HorizontalAlignment="Center" VerticalAlignment="Center" TextWrapping="Wrap"/>

            <!-- Barra de Progresso -->
            <Grid Grid.Row="2" Margin="0,12,0,6">
                <ProgressBar Name="PbSplash" Height="8" Minimum="0" Maximum="100" Value="0"
                             Background="#1B2132" Foreground="#3B5BDB" BorderBrush="#2A3550" BorderThickness="1"/>
            </Grid>

            <!-- Porcentagem -->
            <TextBlock Grid.Row="3" Name="TxtSplashPct" Text="0%" Foreground="#64748B" FontSize="11" FontWeight="SemiBold" HorizontalAlignment="Right"/>
        </Grid>
    </Border>
</Window>
'@

$splashReader = New-Object System.Xml.XmlNodeReader $splashXaml
$splashWin = [Windows.Markup.XamlReader]::Load($splashReader)
$txtSplashMsg = $splashWin.FindName("TxtSplashMsg")
$pbSplash     = $splashWin.FindName("PbSplash")
$txtSplashPct = $splashWin.FindName("TxtSplashPct")

$splashWin.Show()

function Atualizar-Splash([int]$pct, [string]$msg, [string]$cor = "#CBD5E1", [int]$esperaMs = 350) {
    $pbSplash.Value = $pct
    $txtSplashPct.Text = "$pct%"
    $txtSplashMsg.Text = $msg
    $txtSplashMsg.Foreground = $cor
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
    Start-Sleep -Milliseconds $esperaMs
}

Atualizar-Splash 15 "Acordando os hamsters do processador..." "#CBD5E1" 360
Atualizar-Splash 38 "Organizando os registros baguncados do Windows..." "#CBD5E1" 380
Atualizar-Splash 64 "Dando um cafe expresso para a memoria RAM..." "#CBD5E1" 380
Atualizar-Splash 88 "Carregando ferramentas open-source e scripts de turbo..." "#CBD5E1" 380
Atualizar-Splash 99 "Hackeando seu computador... Brincadeira!" "#F87171" 220
Atualizar-Splash 100 "Tudo pronto! Abrindo o JV Optimizer..." "#93C5FD" 280

$splashWin.Close()

# 4. DICIONARIO DE TRADUCAO (PT-BR / EN-US)
$traducoes = @{
    "PT" = @{
        SearchPlaceholder = "Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)"
        LegendaNormal     = "Normal: Seguro"
        LegendaAmarelo    = "Amarelo: Se necessario"
        LegendaLaranja    = "Laranja: Bom em PC / Ruim em Notebook"
        LegendaVermelho   = "Vermelho: Alto Impacto / Risco"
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
        StatusPronto      = "Pronto. DEV2.5 carregado."
        ContadorSel       = "0 opcoes selecionadas"
        SettingsTitulo    = "Configuracoes do JV Optimizer"
        SettingsSub       = "Ajustes visuais e comportamento da interface (Pressione Esc para voltar)"
        ChkGridAlign      = "Ativar Alinhamento em Grade Tecnica (Modo de Teste Visual)"
        ChkGridDesc       = "Organiza as secoes com linhas divisorias sutis de 1px e colunas alinhadas no estilo utilitario nativo."
        BtnVoltarSettings = "Voltar ao Aplicativo"
        SecExemplo1       = "DIAGNOSTICO E HARDWARE (PREVIA VISUAL)"
        SecExemplo2       = "SEMAFORO E CORES METADE-A-METADE (PREVIA VISUAL)"
        BadgeLaranjaVerm  = "Laranja / Vermelho: Ruim em Notebook + Alto Risco"
        BadgeLaranjaAmar  = "Laranja / Amarelo: Ruim em Notebook + Se Necessario"
        BadgeAmareloVerm  = "Amarelo / Vermelho: Se Necessario + Alto Impacto"
        ConteudoAuto      = "Aba Auto (Auto Helper): Sera implementada na etapa final (DEV11) apos todas as abas estarem prontas."
        ConteudoOtim      = "Aba Otimizar: Sera implementada na etapa DEV6 com todas as opcoes separadas por cor."
        ConteudoEnerg     = "Aba Energia: Sera implementada na etapa DEV4 com planos nativos, OEM, customizados e .pow."
        ConteudoPers      = "Aba Personalizar: Sera implementada na etapa DEV5 com Efeitos Visuais, Dark Mode e ajustes do Windows."
        ConteudoApps      = "Aba Apps: Sera implementada na etapa DEV7 com instalador silencioso via winget."
        ConteudoBloat     = "Aba Bloat: Sera implementada na etapa DEV8 para remover ou restaurar apps nativos."
        ConteudoUpd       = "Aba Atualizacoes: Sera implementada na etapa DEV9 com os 3 cartoes de perfil do Windows Update."
        ConteudoFerr      = "Aba Ferramentas: Sera implementada na etapa DEV10 com atalhos, SFC/DISM, O&O ShutUp10++ e DDU."
        ConteudoInfo      = "Aba Info: Sera a primeira aba funcional na proxima etapa (DEV3) com leitura de pecas e drivers!"
    }
    "EN" = @{
        SearchPlaceholder = "Search tweaks, apps or tools... (Ctrl+F)"
        LegendaNormal     = "Normal: Safe"
        LegendaAmarelo    = "Yellow: If needed"
        LegendaLaranja    = "Orange: Good on Desktop / Bad on Laptop"
        LegendaVermelho   = "Red: High Impact / Risk"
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
        StatusPronto      = "Ready. DEV2.5 loaded."
        ContadorSel       = "0 options selected"
        SettingsTitulo    = "JV Optimizer Settings"
        SettingsSub       = "Interface visual layout and behavior (Press Esc to return)"
        ChkGridAlign      = "Enable Technical Grid Alignment (Visual Test Mode)"
        ChkGridDesc       = "Organizes sections with subtle 1px divider lines and aligned columns in native utility style."
        BtnVoltarSettings = "Back to App"
        SecExemplo1       = "DIAGNOSTICS & HARDWARE (VISUAL PREVIEW)"
        SecExemplo2       = "TRAFFIC LIGHT & SPLIT-COLOR BADGES (VISUAL PREVIEW)"
        BadgeLaranjaVerm  = "Orange / Red: Bad on Laptop + High Risk"
        BadgeLaranjaAmar  = "Orange / Yellow: Bad on Laptop + If Needed"
        BadgeAmareloVerm  = "Yellow / Red: If Needed + High Impact"
        ConteudoAuto      = "Auto Tab (Auto Helper): Will be implemented in the final stage (DEV11) after all tabs are ready."
        ConteudoOtim      = "Optimize Tab: Will be implemented in stage DEV6 with all options separated by color."
        ConteudoEnerg     = "Power Tab: Will be implemented in stage DEV4 with native, OEM, custom plans and .pow importer."
        ConteudoPers      = "Customize Tab: Will be implemented in stage DEV5 with Visual Effects, Dark Mode and Windows tweaks."
        ConteudoApps      = "Apps Tab: Will be implemented in stage DEV7 with silent installer via winget."
        ConteudoBloat     = "Bloat Tab: Will be implemented in stage DEV8 to remove or restore built-in apps."
        ConteudoUpd       = "Updates Tab: Will be implemented in stage DEV9 with the 3 Windows Update profile cards."
        ConteudoFerr      = "Tools Tab: Will be implemented in stage DEV10 with shortcuts, SFC/DISM, O&O ShutUp10++ and DDU."
        ConteudoInfo      = "Info Tab: Will be the first functional tab in the next stage (DEV3) with hardware & driver scan!"
    }
}

# 5. JANELA PRINCIPAL XAML (SEM BARRA BRANCA DO WINDOWS + ARDOSIA ABISSAL)
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="JV Optimizer" Height="700" Width="1120"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen" FontFamily="Segoe UI">

    <Window.Resources>
        <!-- Tooltip Discreto e Nativo -->
        <Style TargetType="ToolTip">
            <Setter Property="Background" Value="#1E2332"/>
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="BorderBrush" Value="#334155"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="10,6"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>

        <!-- Toggle Switch Estilo Windows 11 -->
        <Style x:Key="Win11Toggle" TargetType="CheckBox">
            <Setter Property="Foreground" Value="#E2E8F0"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Border Name="Track" Width="38" Height="20" CornerRadius="10" Background="#252D42" BorderBrush="#3B4664" BorderThickness="1" Margin="0,0,10,0">
                                <Ellipse Name="Thumb" Width="12" Height="12" Fill="#CBD5E1" HorizontalAlignment="Left" Margin="3,0,0,0"/>
                            </Border>
                            <ContentPresenter VerticalAlignment="Center"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Track" Property="Background" Value="#00005e"/>
                                <Setter TargetName="Track" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter TargetName="Thumb" Property="Fill" Value="White"/>
                                <Setter TargetName="Thumb" Property="HorizontalAlignment" Value="Right"/>
                                <Setter TargetName="Thumb" Property="Margin" Value="0,0,3,0"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Track" Property="BorderBrush" Value="#60A5FA"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Botao Padrao Limpo -->
        <Style TargetType="Button">
            <Setter Property="Background" Value="#1B2234"/>
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="BorderBrush" Value="#2D3753"/>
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
                                <Setter Property="Background" Value="#252F48"/>
                                <Setter Property="BorderBrush" Value="#4C6EF5"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Abas Superiores -->
        <Style TargetType="TabItem">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="#94A3B8"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="13,9"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="Border" Background="{TemplateBinding Background}" BorderBrush="Transparent"
                                BorderThickness="0,0,0,2" Margin="2,0" Padding="{TemplateBinding Padding}">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#1A2136"/>
                                <Setter TargetName="Border" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#161C2E"/>
                                <Setter Property="Foreground" Value="#E2E8F0"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <!-- MOLDURA PRINCIPAL ARDOSIA ABISSAL -->
    <Border Background="#121621" BorderBrush="#26314D" BorderThickness="1" CornerRadius="8">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <!-- BARRA SUPERIOR INTEGRADA (ARRASTAVEL) -->
            <Border Grid.Row="0" Name="TopDragBar" Background="#0E121B" BorderBrush="#1F273D" BorderThickness="0,0,0,1" CornerRadius="8,8,0,0" Padding="14,10">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <!-- Logo Vetorial JV + Tag DEV -->
                    <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                        <Grid Width="28" Height="28" Margin="0,0,9,0">
                            <Polygon Points="14,1 26,7 26,21 14,27 2,21 2,7" Fill="#00005e" Stroke="#4C6EF5" StrokeThickness="1.5"/>
                            <TextBlock Text="JV" Foreground="White" FontWeight="Bold" FontSize="11" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Grid>
                        <TextBlock Text="JV OPTIMIZER" Foreground="White" FontSize="16" FontWeight="Bold" VerticalAlignment="Center"/>
                        <Border Background="#192347" BorderBrush="#3B5BDB" BorderThickness="1" CornerRadius="4" Padding="5,1" Margin="8,0,0,0" VerticalAlignment="Center">
                            <TextBlock Text="DEV" Foreground="#93C5FD" FontSize="10" FontWeight="Bold"/>
                        </Border>
                    </StackPanel>

                    <!-- Barra de Pesquisa com Botao Limpar (X) -->
                    <Border Grid.Column="1" Background="#171C2B" BorderBrush="#2A344E" BorderThickness="1" CornerRadius="5" MaxWidth="360" Height="30" Margin="20,0">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBox Name="TxtSearch" Grid.Column="0" Background="Transparent" BorderThickness="0" Foreground="#F1F5F9"
                                     CaretBrush="White" VerticalContentAlignment="Center" Padding="10,0" FontSize="12"/>
                            <TextBlock Name="TxtSearchHint" Grid.Column="0" Text="Pesquisar ajustes, apps ou ferramentas... (Ctrl+F)"
                                       Foreground="#64748B" FontSize="12" VerticalAlignment="Center" Margin="11,0,0,0" IsHitTestVisible="False"/>
                            <Button Name="BtnClearSearch" Grid.Column="1" Content="✕" Visibility="Collapsed" Background="Transparent"
                                    BorderThickness="0" Foreground="#94A3B8" Padding="8,0" FontSize="11"/>
                        </Grid>
                    </Border>

                    <!-- Idioma + Engrenagem (Settings) + Controles da Janela -->
                    <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnPT" Content="PT-BR" Padding="8,4" FontSize="11" Margin="0,0,4,0"/>
                        <Button Name="BtnEN" Content="EN-US" Padding="8,4" FontSize="11" Margin="0,0,10,0"/>

                        <!-- Botao Engrenagem (Settings) -->
                        <Button Name="BtnSettings" Width="32" Height="28" Padding="0" Margin="0,0,12,0" ToolTip="Configuracoes (Settings)">
                            <Path Data="M12,15.5A3.5,3.5 0 0,1 8.5,12A3.5,3.5 0 0,1 12,8.5A3.5,3.5 0 0,1 15.5,12A3.5,3.5 0 0,1 12,15.5M19.43,12.97C19.47,12.65 19.5,12.33 19.5,12C19.5,11.67 19.47,11.34 19.43,11L21.54,9.37C21.73,9.22 21.78,8.95 21.66,8.73L19.66,5.27C19.54,5.05 19.27,4.96 19.05,5.05L16.56,6.05C16.04,5.66 15.5,5.32 14.87,5.07L14.5,2.42C14.46,2.18 14.25,2 14,2H10C9.75,2 9.54,2.18 9.5,2.42L9.13,5.07C8.5,5.32 7.96,5.66 7.44,6.05L4.95,5.05C4.73,4.96 4.46,5.05 4.34,5.27L2.34,8.73C2.21,8.95 2.27,9.22 2.46,9.37L4.57,11C4.53,11.34 4.5,11.67 4.5,12C4.5,12.33 4.53,12.65 4.57,12.97L2.46,14.63C2.27,14.78 2.21,15.05 2.34,15.27L4.34,18.73C4.46,18.95 4.73,19.03 4.95,18.95L7.44,17.94C7.96,18.34 8.5,18.68 9.13,18.93L9.5,21.58C9.54,21.82 9.75,22 10,22H14C14.25,22 14.46,21.82 14.5,21.58L14.87,18.93C15.5,18.67 16.04,18.34 16.56,17.94L19.05,18.95C19.27,19.03 19.54,18.95 19.66,18.73L21.66,15.27C21.78,15.05 21.73,14.78 21.54,14.63L19.43,12.97Z"
                                  Fill="#CBD5E1" Stretch="Uniform" Width="15" Height="15"/>
                        </Button>

                        <!-- Minimizar / Maximizar / Fechar -->
                        <Button Name="BtnMin" Content="—" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Margin="0,0,2,0"/>
                        <Button Name="BtnMax" Content="□" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Margin="0,0,2,0"/>
                        <Button Name="BtnClose" Content="✕" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Foreground="#F87171"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LEGENDA DO SEMAFORO -->
            <Border Grid.Row="1" Background="#151A28" BorderBrush="#1F273D" BorderThickness="0,0,0,1" Padding="14,6">
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="8" Height="8" Fill="#F1F5F9" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegNormal" Text="Normal: Seguro" Foreground="#F1F5F9" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="8" Height="8" Fill="#FACC15" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegAmarelo" Text="Amarelo: Se necessario" Foreground="#FACC15" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="8" Height="8" Fill="#FB923C" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegLaranja" Text="Laranja: Bom em PC / Ruim em Notebook" Foreground="#FB923C" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="10,0">
                        <Ellipse Width="8" Height="8" Fill="#F87171" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegVermelho" Text="Vermelho: Alto Impacto / Risco" Foreground="#F87171" FontSize="11.5"/>
                    </StackPanel>
                </StackPanel>
            </Border>

            <!-- CONTEUDO CENTRAL (ABAS PRINCIPAIS OU TELA DE SETTINGS) -->
            <Grid Grid.Row="2">
                <!-- 1. TELA DAS 9 ABAS -->
                <TabControl Name="MainTabs" Background="Transparent" BorderThickness="0" Padding="16,12">
                    <TabItem Name="TabAuto" Header="Auto">
                        <ScrollViewer VerticalScrollBarVisibility="Auto">
                            <StackPanel>
                                <TextBlock Name="TxtSecExemplo1" Text="DIAGNOSTICO E HARDWARE (PREVIA VISUAL)" FontSize="11" FontWeight="Bold" Foreground="#64748B" Margin="0,0,0,6"/>
                                <Border Name="DivExemplo1" Height="1" Background="#232B40" Margin="0,0,0,12"/>
                                <TextBlock Name="TxtContAuto" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1" Margin="0,0,0,18"/>

                                <TextBlock Name="TxtSecExemplo2" Text="SEMAFORO E CORES METADE-A-METADE (PREVIA VISUAL)" FontSize="11" FontWeight="Bold" Foreground="#64748B" Margin="0,0,0,6"/>
                                <Border Name="DivExemplo2" Height="1" Background="#232B40" Margin="0,0,0,12"/>

                                <!-- Previa das Cores Metade-a-Metade (LinearGradientBrush) -->
                                <StackPanel Orientation="Horizontal" Margin="0,0,0,8">
                                    <Border Width="14" Height="14" CornerRadius="3" Margin="0,0,8,0">
                                        <Border.Background>
                                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                                <GradientStop Color="#FB923C" Offset="0.5"/>
                                                <GradientStop Color="#F87171" Offset="0.5"/>
                                            </LinearGradientBrush>
                                        </Border.Background>
                                    </Border>
                                    <TextBlock Name="TxtBadgeLV" FontSize="12.5" FontWeight="SemiBold">
                                        <TextBlock.Foreground>
                                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                                <GradientStop Color="#FB923C" Offset="0.5"/>
                                                <GradientStop Color="#F87171" Offset="0.5"/>
                                            </LinearGradientBrush>
                                        </TextBlock.Foreground>
                                    </TextBlock>
                                </StackPanel>

                                <StackPanel Orientation="Horizontal" Margin="0,0,0,8">
                                    <Border Width="14" Height="14" CornerRadius="3" Margin="0,0,8,0">
                                        <Border.Background>
                                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                                <GradientStop Color="#FB923C" Offset="0.5"/>
                                                <GradientStop Color="#FACC15" Offset="0.5"/>
                                            </LinearGradientBrush>
                                        </Border.Background>
                                    </Border>
                                    <TextBlock Name="TxtBadgeLA" FontSize="12.5" FontWeight="SemiBold">
                                        <TextBlock.Foreground>
                                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                                <GradientStop Color="#FB923C" Offset="0.5"/>
                                                <GradientStop Color="#FACC15" Offset="0.5"/>
                                            </LinearGradientBrush>
                                        </TextBlock.Foreground>
                                    </TextBlock>
                                </StackPanel>

                                <StackPanel Orientation="Horizontal">
                                    <Border Width="14" Height="14" CornerRadius="3" Margin="0,0,8,0">
                                        <Border.Background>
                                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                                <GradientStop Color="#FACC15" Offset="0.5"/>
                                                <GradientStop Color="#F87171" Offset="0.5"/>
                                            </LinearGradientBrush>
                                        </Border.Background>
                                    </Border>
                                    <TextBlock Name="TxtBadgeAV" FontSize="12.5" FontWeight="SemiBold">
                                        <TextBlock.Foreground>
                                            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                                <GradientStop Color="#FACC15" Offset="0.5"/>
                                                <GradientStop Color="#F87171" Offset="0.5"/>
                                            </LinearGradientBrush>
                                        </TextBlock.Foreground>
                                    </TextBlock>
                                </StackPanel>
                            </StackPanel>
                        </ScrollViewer>
                    </TabItem>

                    <TabItem Name="TabOtimizar" Header="Otimizar" IsSelected="True">
                        <TextBlock Name="TxtContOtim" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabEnergia" Header="Energia">
                        <TextBlock Name="TxtContEnerg" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabPersonalizar" Header="Personalizar">
                        <TextBlock Name="TxtContPers" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabApps" Header="Apps">
                        <TextBlock Name="TxtContApps" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabBloat" Header="Bloat">
                        <TextBlock Name="TxtContBloat" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabUpdates" Header="Atualizacoes">
                        <TextBlock Name="TxtContUpd" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabFerramentas" Header="Ferramentas">
                        <TextBlock Name="TxtContFerr" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                    <TabItem Name="TabInfo" Header="Info">
                        <TextBlock Name="TxtContInfo" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </TabItem>
                </TabControl>

                <!-- 2. PAINEL DE SETTINGS (OCULTO POR PADRAO) -->
                <Grid Name="PanelSettings" Visibility="Collapsed" Background="#121621" Margin="24">
                    <StackPanel MaxWidth="620" HorizontalAlignment="Left">
                        <TextBlock Name="TxtSettingsTitulo" Text="Configuracoes do JV Optimizer" FontSize="19" FontWeight="Bold" Foreground="White"/>
                        <TextBlock Name="TxtSettingsSub" Text="Ajustes visuais e comportamento da interface (Pressione Esc para voltar)" FontSize="12" Foreground="#94A3B8" Margin="0,4,0,16"/>
                        <Border Height="1" Background="#232B40" Margin="0,0,0,18"/>

                        <!-- Unica opcao de teste solicitada: Alinhamento em Grade Tecnica -->
                        <CheckBox Name="ChkGridAlign" Style="{StaticResource Win11Toggle}" IsChecked="True" Margin="0,0,0,6"/>
                        <TextBlock Name="TxtGridDesc" TextWrapping="Wrap" FontSize="12" Foreground="#64748B" Margin="48,0,0,24"/>

                        <Button Name="BtnVoltarSettings" Content="Voltar ao Aplicativo" HorizontalAlignment="Left" Background="#00005e" BorderBrush="#4C6EF5" Padding="16,8"/>
                    </StackPanel>
                </Grid>
            </Grid>

            <!-- RODAPE FIXO COM TOGGLE SWITCHES, LED DE STATUS E CONTADOR -->
            <Border Grid.Row="3" Background="#0E121B" BorderBrush="#1F273D" BorderThickness="0,1,0,0" CornerRadius="0,0,8,8" Padding="16,11">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,7">
                            <CheckBox Name="ChkRestore" Style="{StaticResource Win11Toggle}" IsChecked="True" Margin="0,0,22,0"
                                      ToolTip="Cria um ponto de restauracao antes de qualquer alteracao no Windows."/>
                            <CheckBox Name="ChkDelKey" Style="{StaticResource Win11Toggle}" IsChecked="False" Foreground="#FACC15"
                                      ToolTip="Apaga o arquivo jv_auth.key usado nesta sessao ao fechar o programa."/>
                        </StackPanel>

                        <!-- LED de Status + Contador -->
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Ellipse Width="7" Height="7" Fill="#22C55E" Margin="0,0,7,0"/>
                            <TextBlock Name="TxtStatus" Text="Pronto." FontSize="11.5" Foreground="#94A3B8"/>
                            <TextBlock Text="  •  " FontSize="11.5" Foreground="#475569"/>
                            <TextBlock Name="TxtContador" Text="0 opcoes selecionadas" FontSize="11.5" Foreground="#93C5FD"/>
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
'@

# 6. CARREGAMENTO DA JANELA E EVENTOS
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# Fade-In suave ao abrir
$window.Opacity = 0
$window.Add_Loaded({
    $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 1, [TimeSpan]::FromMilliseconds(180))
    $window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $anim)
})

# Arrastar janela pela barra superior
$topBar = $window.FindName("TopDragBar")
$topBar.Add_MouseLeftButtonDown({
    if ($_.ChangedButton -eq 'Left') { $window.DragMove() }
})

# Controles da janela (Minimizar, Maximizar, Fechar)
$window.FindName("BtnMin").Add_Click({ $window.WindowState = 'Minimized' })
$window.FindName("BtnMax").Add_Click({
    if ($window.WindowState -eq 'Maximized') { $window.WindowState = 'Normal' } else { $window.WindowState = 'Maximized' }
})
$window.FindName("BtnClose").Add_Click({ $window.Close() })

# Mapeamento dos elementos
$el = @{
    TxtSearch       = $window.FindName("TxtSearch")
    TxtSearchHint   = $window.FindName("TxtSearchHint")
    BtnClearSearch  = $window.FindName("BtnClearSearch")
    BtnPT           = $window.FindName("BtnPT")
    BtnEN           = $window.FindName("BtnEN")
    BtnSettings     = $window.FindName("BtnSettings")
    MainTabs        = $window.FindName("MainTabs")
    PanelSettings   = $window.FindName("PanelSettings")
    ChkGridAlign    = $window.FindName("ChkGridAlign")
    TxtGridDesc     = $window.FindName("TxtGridDesc")
    TxtSettingsTit  = $window.FindName("TxtSettingsTitulo")
    TxtSettingsSub  = $window.FindName("TxtSettingsSub")
    BtnVoltarSet    = $window.FindName("BtnVoltarSettings")
    DivExemplo1     = $window.FindName("DivExemplo1")
    DivExemplo2     = $window.FindName("DivExemplo2")
    TxtSecExemplo1  = $window.FindName("TxtSecExemplo1")
    TxtSecExemplo2  = $window.FindName("TxtSecExemplo2")
    TxtBadgeLV      = $window.FindName("TxtBadgeLV")
    TxtBadgeLA      = $window.FindName("TxtBadgeLA")
    TxtBadgeAV      = $window.FindName("TxtBadgeAV")
    TxtLegNormal    = $window.FindName("TxtLegNormal")
    TxtLegAmarelo   = $window.FindName("TxtLegAmarelo")
    TxtLegLaranja   = $window.FindName("TxtLegLaranja")
    TxtLegVermelho  = $window.FindName("TxtLegVermelho")
    TabAuto         = $window.FindName("TabAuto")
    TabOtimizar     = $window.FindName("TabOtimizar")
    TabEnergia      = $window.FindName("TabEnergia")
    TabPersonalizar = $window.FindName("TabPersonalizar")
    TabApps         = $window.FindName("TabApps")
    TabBloat        = $window.FindName("TabBloat")
    TabUpdates      = $window.FindName("TabUpdates")
    TabFerramentas  = $window.FindName("TabFerramentas")
    TabInfo         = $window.FindName("TabInfo")
    TxtContAuto     = $window.FindName("TxtContAuto")
    TxtContOtim     = $window.FindName("TxtContOtim")
    TxtContEnerg    = $window.FindName("TxtContEnerg")
    TxtContPers     = $window.FindName("TxtContPers")
    TxtContApps     = $window.FindName("TxtContApps")
    TxtContBloat    = $window.FindName("TxtContBloat")
    TxtContUpd      = $window.FindName("TxtContUpd")
    TxtContFerr     = $window.FindName("TxtContFerr")
    TxtContInfo     = $window.FindName("TxtContInfo")
    ChkRestore      = $window.FindName("ChkRestore")
    ChkDelKey       = $window.FindName("ChkDelKey")
    BtnSaveProf     = $window.FindName("BtnSaveProf")
    BtnLoadProf     = $window.FindName("BtnLoadProf")
    BtnOptimize     = $window.FindName("BtnOptimize")
    TxtStatus       = $window.FindName("TxtStatus")
    TxtContador     = $window.FindName("TxtContador")
}

# Barra de Pesquisa + Botao Limpar
$el.TxtSearch.Add_TextChanged({
    if ([string]::IsNullOrEmpty($el.TxtSearch.Text)) {
        $el.TxtSearchHint.Visibility = 'Visible'
        $el.BtnClearSearch.Visibility = 'Collapsed'
    } else {
        $el.TxtSearchHint.Visibility = 'Collapsed'
        $el.BtnClearSearch.Visibility = 'Visible'
    }
})
$el.BtnClearSearch.Add_Click({
    $el.TxtSearch.Text = ""
    $el.TxtSearch.Focus()
})

# Abrir e Sair das Settings (Engrenagem)
function Alternar-Settings([bool]$abrir) {
    if ($abrir) {
        $el.MainTabs.Visibility = 'Collapsed'
        $el.PanelSettings.Visibility = 'Visible'
    } else {
        $el.PanelSettings.Visibility = 'Collapsed'
        $el.MainTabs.Visibility = 'Visible'
    }
}
$el.BtnSettings.Add_Click({
    $estaAberta = ($el.PanelSettings.Visibility -eq 'Visible')
    Alternar-Settings (-not $estaAberta)
})
$el.BtnVoltarSet.Add_Click({ Alternar-Settings $false })

# Opcao de Teste na Config: Alinhamento em Grade Tecnica
$el.ChkGridAlign.Add_Checked({
    $el.DivExemplo1.Visibility = 'Visible'
    $el.DivExemplo2.Visibility = 'Visible'
    $el.MainTabs.Padding = "16,12"
})
$el.ChkGridAlign.Add_Unchecked({
    $el.DivExemplo1.Visibility = 'Collapsed'
    $el.DivExemplo2.Visibility = 'Collapsed'
    $el.MainTabs.Padding = "28,20"
})

# Atalhos de Teclado: Ctrl+F (Pesquisa) e Esc (Fechar Settings / Limpar Pesquisa)
$window.Add_KeyDown({
    if ($_.Key -eq 'F' -and ([System.Windows.Input.Keyboard]::Modifiers -eq 'Control')) {
        Alternar-Settings $false
        $el.TxtSearch.Focus()
    } elseif ($_.Key -eq 'Escape') {
        if ($el.PanelSettings.Visibility -eq 'Visible') {
            Alternar-Settings $false
        } elseif (-not [string]::IsNullOrEmpty($el.TxtSearch.Text)) {
            $el.TxtSearch.Text = ""
        }
    }
})

# Traducao PT-BR / EN-US
function Aplicar-Idioma([string]$lang) {
    $t = $traducoes[$lang]
    $el.TxtSearchHint.Text    = $t.SearchPlaceholder
    $el.TxtLegNormal.Text     = $t.LegendaNormal
    $el.TxtLegAmarelo.Text    = $t.LegendaAmarelo
    $el.TxtLegLaranja.Text    = $t.LegendaLaranja
    $el.TxtLegVermelho.Text   = $t.LegendaVermelho
    $el.TabAuto.Header        = $t.TabAuto
    $el.TabOtimizar.Header    = $t.TabOtimizar
    $el.TabEnergia.Header     = $t.TabEnergia
    $el.TabPersonalizar.Header= $t.TabPersonalizar
    $el.TabApps.Header        = $t.TabApps
    $el.TabBloat.Header       = $t.TabBloat
    $el.TabUpdates.Header     = $t.TabUpdates
    $el.TabFerramentas.Header = $t.TabFerramentas
    $el.TabInfo.Header        = $t.TabInfo
    $el.TxtContAuto.Text      = $t.ConteudoAuto
    $el.TxtContOtim.Text      = $t.ConteudoOtim
    $el.TxtContEnerg.Text     = $t.ConteudoEnerg
    $el.TxtContPers.Text      = $t.ConteudoPers
    $el.TxtContApps.Text      = $t.ConteudoApps
    $el.TxtContBloat.Text     = $t.ConteudoBloat
    $el.TxtContUpd.Text       = $t.ConteudoUpd
    $el.TxtContFerr.Text      = $t.ConteudoFerr
    $el.TxtContInfo.Text      = $t.ConteudoInfo
    $el.ChkRestore.Content    = $t.ChkRestore
    $el.ChkDelKey.Content     = $t.ChkDelKey
    $el.BtnSaveProf.Content   = $t.BtnSaveProf
    $el.BtnLoadProf.Content   = $t.BtnLoadProf
    $el.BtnOptimize.Content   = $t.BtnOptimize
    $el.TxtStatus.Text        = $t.StatusPronto
    $el.TxtContador.Text      = $t.ContadorSel
    $el.TxtSettingsTit.Text   = $t.SettingsTitulo
    $el.TxtSettingsSub.Text   = $t.SettingsSub
    $el.ChkGridAlign.Content  = $t.ChkGridAlign
    $el.TxtGridDesc.Text      = $t.ChkGridDesc
    $el.BtnVoltarSet.Content  = $t.BtnVoltarSettings
    $el.TxtSecExemplo1.Text   = $t.SecExemplo1
    $el.TxtSecExemplo2.Text   = $t.SecExemplo2
    $el.TxtBadgeLV.Text       = $t.BadgeLaranjaVerm
    $el.TxtBadgeLA.Text       = $t.BadgeLaranjaAmar
    $el.TxtBadgeAV.Text       = $t.BadgeAmareloVerm

    if ($lang -eq "PT") {
        $el.BtnPT.Background = "#00005e"
        $el.BtnPT.BorderBrush = "#4C6EF5"
        $el.BtnEN.Background = "#1B2234"
        $el.BtnEN.BorderBrush = "#2D3753"
    } else {
        $el.BtnEN.Background = "#00005e"
        $el.BtnEN.BorderBrush = "#4C6EF5"
        $el.BtnPT.Background = "#1B2234"
        $el.BtnPT.BorderBrush = "#2D3753"
    }
}

$el.BtnPT.Add_Click({ Aplicar-Idioma "PT" })
$el.BtnEN.Add_Click({ Aplicar-Idioma "EN" })

$window.Add_Closed({
    if ($el.ChkDelKey.IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Chave jv_auth.key removida deste computador conforme solicitado." "Yellow"
    }
    Write-LogTerminal "[INFO] JV Optimizer encerrado." "Cyan"
})

Aplicar-Idioma "PT"
[void]$window.ShowDialog()
