# ==============================================================================
# JV OPTIMIZER v1.0 - VISUAL ESTILO WINUTIL (PALETA ARDOSIA ABISSAL UNIFORME)
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Clear-Host

# 1. LOGO ASCII "JV" NO TERMINAL (ESTILO WINUTIL)
$asciiLogo = @"
       ____.____   ____   ________          __  .__        .__                     
      |    |\   \ /   /   \_____  \ _______/  |_|__| _____ |__|_______ ___________ 
      |    | \   Y   /     /   |   \\____ \   __\  |/     \|  \___   // __ \_  __ \
  /\__|    |  \     /     /    |    \  |_> >  | |  |  Y Y  \  |/    /\  ___/|  | \/
  \________|   \___/      \_______  /   __/|__| |__|__|_|  /__/_____ \\___  >__|   
                                  \/|__|                 \/         \/    \/       
                        ==== JV Optimizer v1.0 ====
                        ==== Windows Toolbox   ====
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
    Write-LogTerminal "[ACESSO NEGADO] Chave de autorizacao nao encontrada ou invalida!" "Red"
    Start-Sleep -Seconds 4
    exit
}

Write-LogTerminal "[ACESSO LIBERADO] Chave validada com sucesso!" "Green"
Write-LogTerminal "[INFO] Carregando interface grafica estilo WinUtil (Ardosia Abissal)..." "Cyan"

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# 3. DICIONARIO DE TRADUCAO (PT-BR / EN-US)
$traducoes = @{
    "PT" = @{
        SearchPlaceholder = "Pesquisar ajustes, apps, planos de energia..."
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
        ChkDelKey         = "Remover chave deste PC ao fechar"
        BtnSaveProf       = "Salvar Perfil"
        BtnLoadProf       = "Carregar Perfil"
        BtnOptimize       = "OTIMIZAR AGORA"
        StatusPronto      = "Pronto. Visual estilo WinUtil (Ardosia Abissal) carregado!"
        ConteudoAuto      = "Aqui o Auto Helper vai escanear seu PC automaticamente na Etapa 2, detectar jogos e recomendar o melhor Plano de Energia e Preset (Para Jogar vs. Recomendado)."
        ConteudoOtim      = "Aqui ficarao os 5 Presets e todas as caixas de limpeza, servicos, GPU, rede e emulador organizadas por cor (Etapa 3)."
        ConteudoEnerg     = "Aqui ficarao os 4 planos nativos, planos OEM detectados no PC, planos customizados e importacao de .pow (Etapa 2)."
        ConteudoPers      = "Aqui ficarao os 3 niveis de Efeitos Visuais, Dark Mode, Menu Classico Win 11, BSoD Verbose, Mouse e Barra de Tarefas (Etapa 2)."
        ConteudoApps      = "Aqui ficarao as categorias expansiveis (+ Navegadores, + Jogos, + Utilitarios) para instalar via winget sem pendrive (Etapa 4)."
        ConteudoBloat     = "Aqui voce podera Remover ou Instalar de volta aplicativos nativos do Windows, Xbox, Edge e OneDrive (Etapa 4)."
        ConteudoUpd       = "Aqui ficarao os 3 cartoes de perfil do Windows Update: Recomendado, Padrao e Desativar Atualizacoes (Etapa 4)."
        ConteudoFerr      = "Aqui ficarao os atalhos para Configuracoes, Painel de Controle, SFC/DISM, Startup, O&O ShutUp10++ e DDU (Etapa 4)."
        ConteudoInfo      = "Aqui aparecerao as pecas do PC, versao e data dos drivers, alertas em vermelho e saude de SSD/Bateria (Etapa 2)."
    }
    "EN" = @{
        SearchPlaceholder = "Search tweaks, apps, power plans..."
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
        ChkDelKey         = "Remove key from this PC on exit"
        BtnSaveProf       = "Save Profile"
        BtnLoadProf       = "Load Profile"
        BtnOptimize       = "OPTIMIZE NOW"
        StatusPronto      = "Ready. WinUtil-style (Abyssal Slate) UI loaded!"
        ConteudoAuto      = "Here Auto Helper will automatically scan your PC in Stage 2, detect installed games, and recommend the best Power Plan and Preset (Gaming vs. Recommended)."
        ConteudoOtim      = "Here will be the 5 Presets and all cleanup, services, GPU, network and emulator checkboxes organized by color (Stage 3)."
        ConteudoEnerg     = "Here will be the 4 native plans, detected OEM plans, safe custom plans and .pow file importer (Stage 2)."
        ConteudoPers      = "Here will be the 3 Visual Effects levels, Dark Mode, Win 11 Classic Menu, BSoD Verbose, Mouse and Taskbar tweaks (Stage 2)."
        ConteudoApps      = "Here will be expandable categories (+ Browsers, + Games, + Utilities) to install via winget without USB drive (Stage 4)."
        ConteudoBloat     = "Here you will be able to Remove or Reinstall built-in Windows apps, Xbox, Edge and OneDrive (Stage 4)."
        ConteudoUpd       = "Here will be the 3 Windows Update profile cards: Recommended, Default and Disable Updates (Stage 4)."
        ConteudoFerr      = "Here will be shortcuts to Settings, Control Panel, SFC/DISM, Startup Manager, O&O ShutUp10++ and DDU (Stage 4)."
        ConteudoInfo      = "Here PC hardware specs, driver versions/dates, red missing-driver alerts and SSD/Battery health will appear (Stage 2)."
    }
}

# 4. JANELA XAML SEM BARRA BRANCA (WINDOWSTYLE=NONE) + PALETA UNIFORME ARDOSIA ABISSAL
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="JV Optimizer v1.0" Height="700" Width="1160"
        WindowStartupLocation="CenterScreen" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" Foreground="#E6EAF2" FontFamily="Segoe UI">

    <Window.Resources>
        <!-- Estilo dos Botoes Gerais -->
        <Style TargetType="Button">
            <Setter Property="Background" Value="#1E2538"/>
            <Setter Property="Foreground" Value="#E6EAF2"/>
            <Setter Property="BorderBrush" Value="#2D3752"/>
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
                                <Setter Property="Background" Value="#00005e"/>
                                <Setter Property="BorderBrush" Value="#5C7CFA"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Estilo das Abas Superiores Estilo WinUtil -->
        <Style TargetType="TabItem">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="#9AA5BE"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="12,7"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="Border" Background="{TemplateBinding Background}" BorderBrush="#262F45"
                                BorderThickness="1" CornerRadius="5" Margin="0,0,5,0" Padding="{TemplateBinding Padding}">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#00005e"/>
                                <Setter TargetName="Border" Property="BorderBrush" Value="#5C7CFA"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#1C2336"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <!-- BORDA EXTERNA UNIFORME (ARDOSIA ABISSAL #121621) -->
    <Border Background="#121621" BorderBrush="#2A344D" BorderThickness="1" CornerRadius="8">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <!-- BARRA SUPERIOR INTEGRADA (ESTILO WINUTIL: LOGO + PESQUISA + IDIOMA + CONTROLES JANELA) -->
            <Border Name="TopDragBar" Grid.Row="0" Background="#161B29" BorderBrush="#242C40" BorderThickness="0,0,0,1" CornerRadius="8,8,0,0" Padding="14,9">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <!-- Logo JV -->
                    <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                        <Border Background="#00005e" BorderBrush="#4C6EF5" BorderThickness="1" CornerRadius="5" Padding="8,4" Margin="0,0,10,0">
                            <TextBlock Text="JV" FontSize="15" FontWeight="Bold" Foreground="White"/>
                        </Border>
                        <TextBlock Text="JV Optimizer" FontSize="15" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Center"/>
                        <TextBlock Text="v1.0" FontSize="11" Foreground="#748FFC" VerticalAlignment="Center" Margin="6,2,0,0"/>
                    </StackPanel>

                    <!-- Barra de Pesquisa Central Estilo WinUtil -->
                    <Border Grid.Column="1" Background="#0E121B" BorderBrush="#28324B" BorderThickness="1" CornerRadius="5" Margin="24,0" Height="30" MaxWidth="440">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBox Name="TxtSearch" Grid.Column="0" Background="Transparent" BorderThickness="0" Foreground="#F1F5F9"
                                     CaretBrush="White" VerticalContentAlignment="Center" Padding="10,0" FontSize="12.5"/>
                            <TextBlock Name="TxtSearchHint" Grid.Column="0" Text="Pesquisar ajustes, apps, planos de energia..."
                                       Foreground="#64748B" VerticalAlignment="Center" Margin="12,0,0,0" IsHitTestVisible="False" FontSize="12"/>
                            <TextBlock Grid.Column="1" Text="&#xE721;" FontFamily="Segoe MDL2 Assets" Foreground="#748FFC" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        </Grid>
                    </Border>

                    <!-- Seletor Idioma + Botoes Minimizar / Maximizar / Fechar -->
                    <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnPT" Content="PT" Padding="8,4" FontSize="11" Margin="0,0,4,0"/>
                        <Button Name="BtnEN" Content="EN" Padding="8,4" FontSize="11" Margin="0,0,14,0"/>

                        <Button Name="BtnMin" Content="&#x2014;" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Margin="0,0,2,0"/>
                        <Button Name="BtnMax" Content="&#x25A1;" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Margin="0,0,2,0"/>
                        <Button Name="BtnClose" Content="&#x2715;" Width="30" Height="28" Padding="0" Background="Transparent" BorderThickness="0" Foreground="#F87171"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LEGENDA DO SEMAFORO DE 4 CORES (DISCRETA E UNIFORME) -->
            <Border Grid.Row="1" Background="#141926" BorderBrush="#202738" BorderThickness="0,0,0,1" Padding="14,5">
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                    <StackPanel Orientation="Horizontal" Margin="0,0,16,0">
                        <Ellipse Width="8" Height="8" Fill="#F8FAFC" Margin="0,0,5,0"/>
                        <TextBlock Name="TxtLegNormal" Text="Normal: Seguro" Foreground="#CBD5E1" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="0,0,16,0">
                        <Ellipse Width="8" Height="8" Fill="#FACC15" Margin="0,0,5,0"/>
                        <TextBlock Name="TxtLegAmarelo" Text="Amarelo: Se necessario" Foreground="#FACC15" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="0,0,16,0">
                        <Ellipse Width="8" Height="8" Fill="#FB923C" Margin="0,0,5,0"/>
                        <TextBlock Name="TxtLegLaranja" Text="Laranja: Bom em PC / Ruim em Notebook" Foreground="#FB923C" FontSize="11.5"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal">
                        <Ellipse Width="8" Height="8" Fill="#F87171" Margin="0,0,5,0"/>
                        <TextBlock Name="TxtLegVermelho" Text="Vermelho: Alto Impacto / Risco" Foreground="#F87171" FontSize="11.5"/>
                    </StackPanel>
                </StackPanel>
            </Border>

            <!-- AREA CENTRAL COM AS 9 ABAS ESTILO BOTAO WINUTIL -->
            <TabControl Grid.Row="2" Name="MainTabs" Background="Transparent" BorderThickness="0" Margin="14,10,14,8">
                <TabItem Name="TabAuto" Header="Auto">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContAuto" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabOtimizar" Header="Otimizar" IsSelected="True">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContOtim" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabEnergia" Header="Energia">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContEnerg" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabPersonalizar" Header="Personalizar">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContPers" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabApps" Header="Apps">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContApps" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabBloat" Header="Bloat">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContBloat" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabUpdates" Header="Atualizacoes">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContUpd" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabFerramentas" Header="Ferramentas">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContFerr" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
                <TabItem Name="TabInfo" Header="Info">
                    <Border Background="#171C2B" BorderBrush="#252E44" BorderThickness="1" CornerRadius="6" Padding="18" Margin="0,8,0,0">
                        <TextBlock Name="TxtContInfo" TextWrapping="Wrap" FontSize="13.5" Foreground="#CBD5E1"/>
                    </Border>
                </TabItem>
            </TabControl>

            <!-- RODAPE UNIFORME -->
            <Border Grid.Row="3" Background="#161B29" BorderBrush="#242C40" BorderThickness="0,1,0,0" CornerRadius="0,0,8,8" Padding="16,10">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal">
                            <CheckBox Name="ChkRestore" Content="Criar Ponto de Restauracao antes (Recomendado)" IsChecked="True" Foreground="#E2E8F0" FontSize="12" Margin="0,0,18,0"/>
                            <CheckBox Name="ChkDelKey" Content="Remover chave deste PC ao fechar" IsChecked="False" Foreground="#FACC15" FontSize="12"/>
                        </StackPanel>
                        <TextBlock Name="TxtStatus" Text="Pronto." Foreground="#748FFC" FontSize="11.5" Margin="0,5,0,0"/>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="BtnSaveProf" Content="Salvar Perfil" Margin="0,0,8,0"/>
                        <Button Name="BtnLoadProf" Content="Carregar Perfil" Margin="0,0,12,0"/>
                        <Button Name="BtnOptimize" Content="OTIMIZAR AGORA" Background="#00005e" BorderBrush="#5C7CFA" Padding="18,9" FontSize="13"/>
                    </StackPanel>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
'@

# 5. CARREGAMENTO E EVENTOS DA JANELA
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$elementos = @{
    TopDragBar      = $window.FindName("TopDragBar")
    TxtSearch       = $window.FindName("TxtSearch")
    TxtSearchHint   = $window.FindName("TxtSearchHint")
    BtnMin          = $window.FindName("BtnMin")
    BtnMax          = $window.FindName("BtnMax")
    BtnClose        = $window.FindName("BtnClose")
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
    BtnPT           = $window.FindName("BtnPT")
    BtnEN           = $window.FindName("BtnEN")
}

# Arrastar janela pela barra superior personalizada
$elementos.TopDragBar.Add_MouseLeftButtonDown({
    if ($_.ChangedButton -eq 'Left') { $window.DragMove() }
})

# Controles da janela (Minimizar, Maximizar, Fechar)
$elementos.BtnMin.Add_Click({ $window.WindowState = 'Minimized' })
$elementos.BtnMax.Add_Click({
    if ($window.WindowState -eq 'Maximized') { $window.WindowState = 'Normal' }
    else { $window.WindowState = 'Maximized' }
})
$elementos.BtnClose.Add_Click({ $window.Close() })

# Placeholder da Barra de Pesquisa
$elementos.TxtSearch.Add_TextChanged({
    if ([string]::IsNullOrEmpty($elementos.TxtSearch.Text)) {
        $elementos.TxtSearchHint.Visibility = 'Visible'
    } else {
        $elementos.TxtSearchHint.Visibility = 'Collapsed'
    }
})

function Aplicar-Idioma([string]$lang) {
    $t = $traducoes[$lang]
    $elementos.TxtSearchHint.Text    = $t.SearchPlaceholder
    $elementos.TxtLegNormal.Text     = $t.LegendaNormal
    $elementos.TxtLegAmarelo.Text    = $t.LegendaAmarelo
    $elementos.TxtLegLaranja.Text    = $t.LegendaLaranja
    $elementos.TxtLegVermelho.Text   = $t.LegendaVermelho
    $elementos.TabAuto.Header        = $t.TabAuto
    $elementos.TabOtimizar.Header    = $t.TabOtimizar
    $elementos.TabEnergia.Header     = $t.TabEnergia
    $elementos.TabPersonalizar.Header= $t.TabPersonalizar
    $elementos.TabApps.Header        = $t.TabApps
    $elementos.TabBloat.Header       = $t.TabBloat
    $elementos.TabUpdates.Header     = $t.TabUpdates
    $elementos.TabFerramentas.Header = $t.TabFerramentas
    $elementos.TabInfo.Header        = $t.TabInfo
    $elementos.TxtContAuto.Text      = $t.ConteudoAuto
    $elementos.TxtContOtim.Text      = $t.ConteudoOtim
    $elementos.TxtContEnerg.Text     = $t.ConteudoEnerg
    $elementos.TxtContPers.Text      = $t.ConteudoPers
    $elementos.TxtContApps.Text      = $t.ConteudoApps
    $elementos.TxtContBloat.Text     = $t.ConteudoBloat
    $elementos.TxtContUpd.Text       = $t.ConteudoUpd
    $elementos.TxtContFerr.Text      = $t.ConteudoFerr
    $elementos.TxtContInfo.Text      = $t.ConteudoInfo
    $elementos.ChkRestore.Content    = $t.ChkRestore
    $elementos.ChkDelKey.Content     = $t.ChkDelKey
    $elementos.BtnSaveProf.Content   = $t.BtnSaveProf
    $elementos.BtnLoadProf.Content   = $t.BtnLoadProf
    $elementos.BtnOptimize.Content   = $t.BtnOptimize
    $elementos.TxtStatus.Text        = $t.StatusPronto

    if ($lang -eq "PT") {
        $elementos.BtnPT.Background = "#00005e"
        $elementos.BtnPT.BorderBrush = "#5C7CFA"
        $elementos.BtnEN.Background = "#1E2538"
        $elementos.BtnEN.BorderBrush = "#2D3752"
    } else {
        $elementos.BtnEN.Background = "#00005e"
        $elementos.BtnEN.BorderBrush = "#5C7CFA"
        $elementos.BtnPT.Background = "#1E2538"
        $elementos.BtnPT.BorderBrush = "#2D3752"
    }
}

$elementos.BtnPT.Add_Click({ Aplicar-Idioma "PT" })
$elementos.BtnEN.Add_Click({ Aplicar-Idioma "EN" })

$window.Add_Closed({
    if ($elementos.ChkDelKey.IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Chave removida deste computador conforme solicitado." "Yellow"
    }
    Write-LogTerminal "[INFO] JV Optimizer encerrado." "Cyan"
})

Aplicar-Idioma "PT"
[void]$window.ShowDialog()
