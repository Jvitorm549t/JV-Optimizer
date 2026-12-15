# ==============================================================================
# JV OPTIMIZER v1.0 - ETAPA 1 (CADEADO SHA-256 + INTERFACE XAML + 9 ABAS + PT/EN)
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
Write-LogTerminal "[INFO] Carregando interface grafica WPF (Azul Abissal #00005e)..." "Cyan"

# 3. CARREGAMENTO DAS BIBLIOTECAS VISUAIS DO WINDOWS (WPF)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# 4. DICIONARIO DE TRADUCAO (PT-BR / EN-US)
$traducoes = @{
    "PT" = @{
        Subtitulo      = "Ferramenta Privada de Otimizacao Avancada para Windows 10 / 11"
        LegendaNormal  = "Normal: Seguro"
        LegendaAmarelo = "Amarelo: Se necessario"
        LegendaLaranja = "Laranja: Bom em PC / Ruim em Notebook"
        LegendaVermelho= "Vermelho: Alto Impacto / Risco"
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
        ChkDelKey      = "Remover chave jv_auth.key deste PC ao fechar"
        BtnSaveProf    = "Salvar Perfil"
        BtnLoadProf    = "Carregar Perfil"
        BtnOptimize    = "OTIMIZAR AGORA"
        StatusPronto   = "Pronto. Etapa 1 (Base Visual) carregada com sucesso!"
        ConteudoAuto   = "Aqui o Auto Helper vai escanear seu PC automaticamente na Etapa 2, detectar jogos e recomendar o melhor Plano de Energia e Preset (Para Jogar vs. Recomendado)."
        ConteudoOtim   = "Aqui ficarao os 5 Presets e todas as caixas de limpeza, servicos, GPU, rede e emulador organizadas por cor (Etapa 3)."
        ConteudoEnerg  = "Aqui ficarao os 4 planos nativos, planos OEM detectados no PC, planos customizados e importacao de .pow (Etapa 2)."
        ConteudoPers   = "Aqui ficarao os 3 niveis de Efeitos Visuais, Dark Mode, Menu Classico Win 11, BSoD Verbose, Mouse e Barra de Tarefas (Etapa 2)."
        ConteudoApps   = "Aqui ficarao as categorias expansiveis (+ Navegadores, + Jogos, + Utilitarios) para instalar via winget sem pendrive (Etapa 4)."
        ConteudoBloat  = "Aqui voce podera Remover ou Instalar de volta aplicativos nativos do Windows, Xbox, Edge e OneDrive (Etapa 4)."
        ConteudoUpd    = "Aqui ficarao os 3 cartoes de perfil do Windows Update: Recomendado, Padrao e Desativar Atualizacoes (Etapa 4)."
        ConteudoFerr   = "Aqui ficarao os atalhos para Configuracoes, Painel de Controle, SFC/DISM, Startup, O&O ShutUp10++ e DDU (Etapa 4)."
        ConteudoInfo   = "Aqui aparecerao as pecas do PC, versao e data dos drivers, alertas em vermelho e saude de SSD/Bateria (Etapa 2)."
    }
    "EN" = @{
        Subtitulo      = "Private Advanced Optimization Toolbox for Windows 10 / 11"
        LegendaNormal  = "Normal: Safe"
        LegendaAmarelo = "Yellow: If needed"
        LegendaLaranja = "Orange: Good on Desktop / Bad on Laptop"
        LegendaVermelho= "Red: High Impact / Risk"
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
        ChkDelKey      = "Remove jv_auth.key from this PC on exit"
        BtnSaveProf    = "Save Profile"
        BtnLoadProf    = "Load Profile"
        BtnOptimize    = "OPTIMIZE NOW"
        StatusPronto   = "Ready. Stage 1 (Visual Base) loaded successfully!"
        ConteudoAuto   = "Here Auto Helper will automatically scan your PC in Stage 2, detect installed games, and recommend the best Power Plan and Preset (Gaming vs. Recommended)."
        ConteudoOtim   = "Here will be the 5 Presets and all cleanup, services, GPU, network and emulator checkboxes organized by color (Stage 3)."
        ConteudoEnerg  = "Here will be the 4 native plans, detected OEM plans, safe custom plans and .pow file importer (Stage 2)."
        ConteudoPers   = "Here will be the 3 Visual Effects levels, Dark Mode, Win 11 Classic Menu, BSoD Verbose, Mouse and Taskbar tweaks (Stage 2)."
        ConteudoApps   = "Here will be expandable categories (+ Browsers, + Games, + Utilities) to install via winget without USB drive (Stage 4)."
        ConteudoBloat  = "Here you will be able to Remove or Reinstall built-in Windows apps, Xbox, Edge and OneDrive (Stage 4)."
        ConteudoUpd    = "Here will be the 3 Windows Update profile cards: Recommended, Default and Disable Updates (Stage 4)."
        ConteudoFerr   = "Here will be shortcuts to Settings, Control Panel, SFC/DISM, Startup Manager, O&O ShutUp10++ and DDU (Stage 4)."
        ConteudoInfo   = "Here PC hardware specs, driver versions/dates, red missing-driver alerts and SSD/Battery health will appear (Stage 2)."
    }
}

# 5. DEFINICAO DA JANELA XAML (DARK MODE + AZUL ABISSAL #00005e)
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="JV Optimizer v1.0" Height="690" Width="1080"
        WindowStartupLocation="CenterScreen" Background="#0D0F14" Foreground="#F0F2F5"
        FontFamily="Segoe UI">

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
            <Setter Property="Background" Value="#161922"/>
            <Setter Property="Foreground" Value="#A0A8B8"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="14,8"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="Border" Background="{TemplateBinding Background}" BorderBrush="#252A3A"
                                BorderThickness="1,1,1,0" CornerRadius="6,6,0,0" Margin="2,0" Padding="{TemplateBinding Padding}">
                            <ContentPresenter x:Name="ContentSite" VerticalAlignment="Center" HorizontalAlignment="Center" ContentSource="Header"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#00005e"/>
                                <Setter TargetName="Border" Property="BorderBrush" Value="#4C6EF5"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#1E2336"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- CABECALHO SUPERIOR (AZUL ABISSAL #00005e) -->
        <Border Grid.Row="0" Background="#00005e" Padding="18,12" BorderBrush="#2A3580" BorderThickness="0,0,0,1">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>

                <StackPanel Grid.Column="0" VerticalAlignment="Center">
                    <StackPanel Orientation="Horizontal">
                        <TextBlock Text="JV OPTIMIZER" FontSize="22" FontWeight="Bold" Foreground="White"/>
                        <Border Background="#1C2B99" CornerRadius="4" Padding="6,2" Margin="10,0,0,0" VerticalAlignment="Center">
                            <TextBlock Text="v1.0" FontSize="11" FontWeight="Bold" Foreground="#A5B4FC"/>
                        </Border>
                    </StackPanel>
                    <TextBlock Name="TxtSubtitulo" Text="Ferramenta Privada de Otimizacao Avancada para Windows 10 / 11"
                               FontSize="12" Foreground="#CBD5E1" Margin="0,3,0,0"/>
                </StackPanel>

                <!-- SELETOR DE IDIOMA PT / EN -->
                <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                    <Button Name="BtnPT" Content="PT-BR" Width="64" Margin="0,0,6,0" Background="#1C2B99"/>
                    <Button Name="BtnEN" Content="EN-US" Width="64" Background="#0A0E3F"/>
                </StackPanel>
            </Grid>
        </Border>

        <!-- BARRA LEGENDA DO SEMAFORO DE 4 CORES -->
        <Border Grid.Row="1" Background="#131620" Padding="18,7" BorderBrush="#222736" BorderThickness="0,0,0,1">
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                <StackPanel Orientation="Horizontal" Margin="0,0,22,0">
                    <Ellipse Width="10" Height="10" Fill="#F8FAFC" Margin="0,0,6,0"/>
                    <TextBlock Name="TxtLegNormal" Text="Normal: Seguro" Foreground="#F8FAFC" FontSize="12"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" Margin="0,0,22,0">
                    <Ellipse Width="10" Height="10" Fill="#FACC15" Margin="0,0,6,0"/>
                    <TextBlock Name="TxtLegAmarelo" Text="Amarelo: Se necessario" Foreground="#FACC15" FontSize="12"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" Margin="0,0,22,0">
                    <Ellipse Width="10" Height="10" Fill="#FB923C" Margin="0,0,6,0"/>
                    <TextBlock Name="TxtLegLaranja" Text="Laranja: Bom em PC / Ruim em Notebook" Foreground="#FB923C" FontSize="12"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal">
                    <Ellipse Width="10" Height="10" Fill="#F87171" Margin="0,0,6,0"/>
                    <TextBlock Name="TxtLegVermelho" Text="Vermelho: Alto Impacto / Risco" Foreground="#F87171" FontSize="12"/>
                </StackPanel>
            </StackPanel>
        </Border>

        <!-- AREA CENTRAL COM AS 9 ABAS -->
        <TabControl Grid.Row="2" Name="MainTabs" Background="#11141D" BorderBrush="#252A3A" BorderThickness="1" Margin="14,12,14,10">
            <TabItem Name="TabAuto" Header="Auto">
                <Border Padding="20">
                    <TextBlock Name="TxtContAuto" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabOtimizar" Header="Otimizar">
                <Border Padding="20">
                    <TextBlock Name="TxtContOtim" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabEnergia" Header="Energia">
                <Border Padding="20">
                    <TextBlock Name="TxtContEnerg" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabPersonalizar" Header="Personalizar">
                <Border Padding="20">
                    <TextBlock Name="TxtContPers" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabApps" Header="Apps">
                <Border Padding="20">
                    <TextBlock Name="TxtContApps" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabBloat" Header="Bloat">
                <Border Padding="20">
                    <TextBlock Name="TxtContBloat" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabUpdates" Header="Atualizacoes">
                <Border Padding="20">
                    <TextBlock Name="TxtContUpd" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabFerramentas" Header="Ferramentas">
                <Border Padding="20">
                    <TextBlock Name="TxtContFerr" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
            <TabItem Name="TabInfo" Header="Info">
                <Border Padding="20">
                    <TextBlock Name="TxtContInfo" TextWrapping="Wrap" FontSize="14" Foreground="#E2E8F0"/>
                </Border>
            </TabItem>
        </TabControl>

        <!-- BARRA INFERIOR FIXA -->
        <Border Grid.Row="3" Background="#131620" Padding="16,12" BorderBrush="#252A3A" BorderThickness="0,1,0,0">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>

                <StackPanel Grid.Column="0" VerticalAlignment="Center">
                    <CheckBox Name="ChkRestore" Content="Criar Ponto de Restauracao antes (Recomendado)" IsChecked="True" Foreground="#F8FAFC" FontSize="12" Margin="0,0,0,4"/>
                    <CheckBox Name="ChkDelKey" Content="Remover chave jv_auth.key deste PC ao fechar" IsChecked="False" Foreground="#FACC15" FontSize="12" Margin="0,0,0,6"/>
                    <TextBlock Name="TxtStatus" Text="Pronto." Foreground="#94A3B8" FontSize="11"/>
                </StackPanel>

                <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                    <Button Name="BtnSaveProf" Content="Salvar Perfil" Margin="0,0,8,0"/>
                    <Button Name="BtnLoadProf" Content="Carregar Perfil" Margin="0,0,12,0"/>
                    <Button Name="BtnOptimize" Content="OTIMIZAR AGORA" Background="#00008B" BorderBrush="#60A5FA" Padding="18,10" FontSize="13"/>
                </StackPanel>
            </Grid>
        </Border>
    </Grid>
</Window>
'@

# 6. CARREGAMENTO DA JANELA E LOGICA DE IDIOMA
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$elementos = @{
    TxtSubtitulo    = $window.FindName("TxtSubtitulo")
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

function Aplicar-Idioma([string]$lang) {
    $t = $traducoes[$lang]
    $elementos.TxtSubtitulo.Text     = $t.Subtitulo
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
        $elementos.BtnPT.Background = "#1C2B99"
        $elementos.BtnEN.Background = "#0A0E3F"
    } else {
        $elementos.BtnEN.Background = "#1C2B99"
        $elementos.BtnPT.Background = "#0A0E3F"
    }
}

$elementos.BtnPT.Add_Click({ Aplicar-Idioma "PT" })
$elementos.BtnEN.Add_Click({ Aplicar-Idioma "EN" })

$window.Add_Closed({
    if ($elementos.ChkDelKey.IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Chave jv_auth.key removida deste computador conforme solicitado." "Yellow"
    }
    Write-LogTerminal "[INFO] JV Optimizer encerrado." "Cyan"
})

Aplicar-Idioma "PT"
[void]$window.ShowDialog()
