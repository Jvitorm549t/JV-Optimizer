# ==============================================================================
# JV OPTIMIZER [DEV11] - CORE DEFINITIVO (run.ps1)
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Clear-Host

$versaoAtual = "DEV11"
$repoBaseUrl = "https://raw.githubusercontent.com/Jvitorm549t/JV-Optimizer/refs/heads/main"

$asciiLogo = @"
       JJJJJJJJJJJ VVVVVVVV           VVVVVVVV
       J:::::::::J V::::::V           V::::::V
       J:::::::::J V::::::V           V::::::V
       JJ:::::::JJ V::::::V           V::::::V
         J:::::J    V:::::V           V:::::V 
         J:::::J     V:::::V         V:::::V  
         J:::::J      V:::::V       V:::::V   
         J:::::J       V:::::V     V:::::V    
         J:::::J        V:::::V   V:::::V     
 JJJJJJJ J:::::J         V:::::V V:::::V      
 J:::::J J:::::J          V:::::V:::::V       
 J::::::J::::::J           V:::::::::V        
 J:::::::::::::J            V:::::::V         
  JJ:::::::::JJ              V:::::V          
    JJJJJJJJJ                 VVVVV           
     =======================================
          JV OPTIMIZER  [$versaoAtual]
          Windows System Utility
     =======================================
"@

Write-Host $asciiLogo -ForegroundColor Cyan
Write-Host ""

function Write-LogTerminal($mensagem, $cor = "Gray") {
    $hora = Get-Date -Format "HH:mm:ss"
    Write-Host "[$hora] $mensagem" -ForegroundColor $cor
}

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$global:IsAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

$hashAutorizado = "1EA5E93EE387C870371BA10A390397D387B6C0791EF12D478DCFE9311AEA256A"
Write-LogTerminal "[SEGURANCA] Verificando chave de autorizacao jv_auth.key..." "Yellow"

$caminhosPossiveis = @(
    "$env:USERPROFILE\Downloads\jv_auth.key",
    "$env:USERPROFILE\Desktop\jv_auth.key",
    "$env:USERPROFILE\OneDrive\Desktop\jv_auth.key",
    "$env:USERPROFILE\OneDrive\Downloads\jv_auth.key",
    "$env:USERPROFILE\Documents\jv_auth.key",
    "C:\jv_auth.key",
    "C:\Windows\jv_auth.key"
)
Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Name -ne 'C' } | ForEach-Object { $caminhosPossiveis += "$($_.Root)jv_auth.key" }

$chaveEncontrada = $null
foreach ($caminho in $caminhosPossiveis) {
    if (Test-Path -LiteralPath $caminho) {
        if ((Get-FileHash -LiteralPath $caminho -Algorithm SHA256).Hash -eq $hashAutorizado) {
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

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"
[xml]$splashXaml = @"
<Window xmlns="$u1" xmlns:x="$u2"
        Width="440" Height="230" WindowStyle="None" ResizeMode="NoResize"
        WindowStartupLocation="CenterScreen" AllowsTransparency="True" Background="Transparent" Topmost="True">
    <Border Background="#121621" BorderBrush="#2A3580" BorderThickness="1.5" CornerRadius="10" Padding="24">
        <StackPanel VerticalAlignment="Center">
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,0,0,10">
                <Border Background="#00005e" BorderBrush="#4C6EF5" BorderThickness="1.5" CornerRadius="6" Width="38" Height="38" Margin="0,0,12,0">
                    <Path Data="M 10,9 L 10,23 Q 10,28 5,28 M 17,9 L 23,28 L 29,9" Stroke="White" StrokeThickness="2.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                </Border>
                <TextBlock Text="JV OPTIMIZER" FontSize="22" FontWeight="Bold" Foreground="White" VerticalAlignment="Center"/>
                <Border Background="#1C2B99" CornerRadius="4" Padding="6,2" Margin="8,0,0,0" VerticalAlignment="Center">
                    <TextBlock Text="$versaoAtual" FontSize="11" FontWeight="Bold" Foreground="#A5B4FC"/>
                </Border>
            </StackPanel>

            <TextBlock Name="SplashText" Text="Autenticando chave de seguranca..." Foreground="#94A3B8" FontSize="12" HorizontalAlignment="Center" Margin="0,4,0,14"/>

            <Border Background="#1B2234" CornerRadius="4" Height="8" Width="360">
                <Border Name="SplashBar" Background="#3B5BDB" CornerRadius="4" Height="8" Width="36" HorizontalAlignment="Left"/>
            </Border>

            <TextBlock Name="SplashPct" Text="10%" Foreground="#60A5FA" FontSize="11" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
        </StackPanel>
    </Border>
</Window>
"@

$splashWin = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $splashXaml))
$splashText = $splashWin.FindName("SplashText")
$splashBar  = $splashWin.FindName("SplashBar")
$splashPct  = $splashWin.FindName("SplashPct")

function Update-Splash([string]$msg, [int]$pct) {
    if ($null -eq $splashWin -or -not $splashWin.IsVisible) { return }
    $splashText.Text = $msg
    $splashPct.Text  = "$pct%"
    $splashBar.Width = [math]::Round(360 * ($pct / 100.0))
    $splashWin.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
}

$splashWin.Show()
Update-Splash "Chave SHA-256 autenticada! Montando nucleo..." 15
$global:IdiomaAtual = "PT"
$global:AcoesOtimizar = @()
$global:AcoesDesempenho = @()
$global:AcoesSemAdmin = @()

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
        TabJogos          = "Jogos"
        TabApps           = "Apps"
        TabBloat          = "Bloat"
        TabUpdates        = "Atualizacoes"
        TabFerramentas    = "Ferramentas"
        TabInfo           = "Info"
        TabSemAdmin       = "Sem Admin"
        ChkRestore        = "Criar Ponto de Restauracao antes (Recomendado)"
        ChkDelKey         = "Remover chave jv_auth.key deste PC ao fechar"
        BtnSaveProf       = "Salvar Perfil"
        BtnLoadProf       = "Carregar Perfil"
        BtnExportPs1      = "Exportar .PS1"
        BtnUndo           = "Reverter Selecionados"
        BtnOptimize       = "OTIMIZAR AGORA"
        StatusPronto      = "Sistema ativo e pronto (Modo Administrador)."
        StatusNoAdmin     = "MODO SEM ADMIN: Aba 'Sem Admin' liberada para ajustes seguros!"
        SettingsTitle     = "Configuracoes & Personalizacao do JV Optimizer"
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
        TabJogos          = "Games"
        TabApps           = "Apps"
        TabBloat          = "Bloat"
        TabUpdates        = "Updates"
        TabFerramentas    = "Tools"
        TabInfo           = "Info"
        TabSemAdmin       = "No Admin"
        ChkRestore        = "Create Restore Point first (Recommended)"
        ChkDelKey         = "Remove jv_auth.key from this PC on exit"
        BtnSaveProf       = "Save Profile"
        BtnLoadProf       = "Load Profile"
        BtnExportPs1      = "Export .PS1"
        BtnUndo           = "Undo Selected"
        BtnOptimize       = "OPTIMIZE NOW"
        StatusPronto      = "System active and ready (Administrator Mode)."
        StatusNoAdmin     = "NO-ADMIN MODE: 'No Admin' tab unlocked for safe user tweaks!"
        SettingsTitle     = "JV Optimizer Settings & Customization"
        BtnBack           = "Back (ESC)"
        ErroModulo        = "ERROR: MODULE {0} NOT DETECTED"
    }
}

$workArea = [System.Windows.SystemParameters]::WorkArea
$winWidth  = [math]::Min(1220, [math]::Max(960, [math]::Round($workArea.Width * 0.89)))
$winHeight = [math]::Min(760,  [math]::Max(590, [math]::Round($workArea.Height * 0.87)))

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
            <Setter Property="Padding" Value="10,5"/>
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
                                <Setter TargetName="Thumb" Property="HorizontalAlignment" Value="Right"/>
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
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="9,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="TabBorder" Background="{TemplateBinding Background}" BorderBrush="Transparent"
                                BorderThickness="0,0,0,2" Padding="{TemplateBinding Padding}" Margin="0,0,1,0">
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
    <Border Name="MainFrame" BorderBrush="#232C42" BorderThickness="1" Background="#121621">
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
                            <TextBlock Text="$versaoAtual" FontSize="10" FontWeight="Bold" Foreground="#A5B4FC"/>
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

            <Border Grid.Row="1" Background="#121621" Padding="12,5" BorderBrush="#20283B" BorderThickness="0,0,0,1">
                <WrapPanel HorizontalAlignment="Center">
                    <StackPanel Orientation="Horizontal" Margin="8,2">
                        <Ellipse Width="9" Height="9" Fill="#F8FAFC" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegNormal" Text="Normal: Seguro" Foreground="#F8FAFC" FontSize="11"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="8,2">
                        <Ellipse Width="9" Height="9" Fill="#FACC15" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegAmarelo" Text="Amarelo: Se necessario" Foreground="#FACC15" FontSize="11"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="8,2">
                        <Ellipse Width="9" Height="9" Fill="#FB923C" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegLaranja" Text="Laranja: Bom em PC / Ruim em Notebook" Foreground="#FB923C" FontSize="11"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="8,2">
                        <Ellipse Width="9" Height="9" Fill="#F87171" Margin="0,0,6,0"/>
                        <TextBlock Name="TxtLegVermelho" Text="Vermelho: Alto Impacto / Risco" Foreground="#F87171" FontSize="11"/>
                    </StackPanel>
                </WrapPanel>
            </Border>

            <TabControl Grid.Row="2" Name="MainTabs" Background="#121621" BorderThickness="0" Padding="12,8">
                <TabItem Name="TabAuto" Header="Auto"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridAuto"/></ScrollViewer></TabItem>
                <TabItem Name="TabOtimizar" Header="Otimizar" IsSelected="True"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridOtimizar"/></ScrollViewer></TabItem>
                <TabItem Name="TabDesempenho" Header="Desempenho"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridDesempenho"/></ScrollViewer></TabItem>
                <TabItem Name="TabEnergia" Header="Energia"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridEnergia"/></ScrollViewer></TabItem>
                <TabItem Name="TabPersonalizar" Header="Personalizar"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridPersonalizar"/></ScrollViewer></TabItem>
                <TabItem Name="TabJogos" Header="Jogos"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridJogos"/></ScrollViewer></TabItem>
                <TabItem Name="TabApps" Header="Apps"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridApps"/></ScrollViewer></TabItem>
                <TabItem Name="TabBloat" Header="Bloat"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridBloat"/></ScrollViewer></TabItem>
                <TabItem Name="TabUpdates" Header="Atualizacoes"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridUpdates"/></ScrollViewer></TabItem>
                <TabItem Name="TabFerramentas" Header="Ferramentas"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridFerramentas"/></ScrollViewer></TabItem>
                <TabItem Name="TabInfo" Header="Info"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridInfo"/></ScrollViewer></TabItem>
                <TabItem Name="TabSemAdmin" Header="Sem Admin" Visibility="Collapsed"><ScrollViewer VerticalScrollBarVisibility="Auto"><Grid Name="GridSemAdmin"/></ScrollViewer></TabItem>
            </TabControl>
            <Border Grid.Row="1" Grid.RowSpan="2" Name="OverlaySettings" Background="#121621" Visibility="Collapsed" Padding="24">
                <StackPanel MaxWidth="620" VerticalAlignment="Center" HorizontalAlignment="Center">
                    <TextBlock Name="TxtSettingsTitle" Text="Configuracoes &amp; Personalizacao do JV Optimizer" FontSize="20" FontWeight="Bold" Foreground="White" Margin="0,0,0,8"/>
                    <Border Background="#20283B" Height="1" Margin="0,0,0,14"/>

                    <TextBlock Text="TEMA VISUAL DA INTERFACE" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,6"/>
                    <WrapPanel Margin="0,0,0,16">
                        <Button Name="BtnThemeBlue" Content="Azul Abissal (Padrao)" Background="#00008B" BorderBrush="#60A5FA" Margin="0,0,8,6"/>
                        <Button Name="BtnThemePurple" Content="Roxo Cyber" Background="#3B0764" BorderBrush="#A855F7" Margin="0,0,8,6"/>
                        <Button Name="BtnThemeGreen" Content="Verde Matrix" Background="#064E3B" BorderBrush="#34D399" Margin="0,0,8,6"/>
                        <Button Name="BtnThemeAmoled" Content="Preto Puro (AMOLED)" Background="#09090B" BorderBrush="#52525B" Margin="0,0,8,6"/>
                    </WrapPanel>

                    <TextBlock Text="UTILIDADES &amp; AUDITORIA" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,6"/>
                    <WrapPanel Margin="0,0,0,20">
                        <Button Name="BtnSetOpenLog" Content="Abrir Ultimo Log de Execucao (.txt)" Margin="0,0,8,6"/>
                        <Button Name="BtnSetExportKey" Content="Copiar Chave jv_auth.key para Pendrive / Pasta..." Margin="0,0,8,6"/>
                    </WrapPanel>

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
                        <Button Name="BtnSaveProf" Content="Salvar Perfil" Margin="0,0,5,0"/>
                        <Button Name="BtnLoadProf" Content="Carregar Perfil" Margin="0,0,5,0"/>
                        <Button Name="BtnExportPs1" Content="Exportar .PS1" Background="#1E2538" Margin="0,0,5,0"/>
                        <Button Name="BtnUndo" Content="Reverter Selecionados" Background="#1E2538" Margin="0,0,8,0"/>
                        <Button Name="BtnOptimize" Content="OTIMIZAR AGORA" Background="#00008B" BorderBrush="#60A5FA" Padding="15,8" FontSize="13"/>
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
    $tabSemAdm = $global:Window.FindName("TabSemAdmin")
    $tabSemAdm.Visibility = "Visible"
    $tabSemAdm.IsSelected = $true
}

$titleBar.Add_MouseLeftButtonDown({ $global:Window.DragMove() })
$global:Window.FindName("BtnMin").Add_Click({ $global:Window.WindowState = "Minimized" })
$global:Window.FindName("BtnMax").Add_Click({
    $global:Window.WindowState = if ($global:Window.WindowState -eq "Maximized") { "Normal" } else { "Maximized" }
})
$global:Window.FindName("BtnClose").Add_Click({ $global:Window.Close() })

function Aplicar-FiltroPesquisa([string]$termo) {
    $q = $termo.Trim().ToLower()
    function Filtrar-Arvore($node) {
        if ($null -eq $node) { return }
        foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($node)) {
            if ($child -is [System.Windows.Controls.CheckBox] -or $child -is [System.Windows.Controls.Button]) {
                $txtItem = ([string]$child.Content).ToLower()
                $child.Visibility = if ([string]::IsNullOrEmpty($q) -or $txtItem.Contains($q)) { "Visible" } else { "Collapsed" }
            } elseif ($child -is [System.Windows.DependencyObject]) {
                Filtrar-Arvore $child
            }
        }
    }
    foreach ($tab in $global:Window.FindName("MainTabs").Items) {
        if ($tab.Content -and $tab.Content.Content) { Filtrar-Arvore $tab.Content.Content }
    }
}

$txtSearch.Add_TextChanged({
    $temTexto = -not [string]::IsNullOrEmpty($txtSearch.Text)
    $txtSearchHint.Visibility  = if ($temTexto) { "Collapsed" } else { "Visible" }
    $btnClearSearch.Visibility = if ($temTexto) { "Visible" } else { "Collapsed" }
    Aplicar-FiltroPesquisa $txtSearch.Text
})
$btnClearSearch.Add_Click({ $txtSearch.Clear(); $txtSearch.Focus() })

function Aplicar-TemaVisual([string]$bgHex, [string]$borderHex) {
    $global:Window.Background = $bgHex
    $global:Window.FindName("MainFrame").Background = $bgHex
    $global:Window.FindName("MainFrame").BorderBrush = $borderHex
    $titleBar.Background = $bgHex
    $overlaySettings.Background = $bgHex
    $global:Window.FindName("MainTabs").Background = $bgHex
}

$global:Window.FindName("BtnThemeBlue").Add_Click({   Aplicar-TemaVisual "#121621" "#232C42" })
$global:Window.FindName("BtnThemePurple").Add_Click({ Aplicar-TemaVisual "#140E24" "#581C87" })
$global:Window.FindName("BtnThemeGreen").Add_Click({  Aplicar-TemaVisual "#0A1914" "#065F46" })
$global:Window.FindName("BtnThemeAmoled").Add_Click({ Aplicar-TemaVisual "#000000" "#27272A" })

$global:Window.FindName("BtnSetOpenLog").Add_Click({
    $logP = "$env:TEMP\JVOptimizer_LastLog.txt"
    if (Test-Path $logP) { Start-Process "notepad.exe" -ArgumentList $logP }
    else { $txtStatus.Text = "Nenhum log registrado ainda nesta sessao." }
})

$global:Window.FindName("BtnSetExportKey").Add_Click({
    if ($chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        $dlg = New-Object System.Windows.Forms.SaveFileDialog
        $dlg.FileName = "jv_auth.key"
        $dlg.Filter = "Chave JV Optimizer (*.key)|*.key"
        if ($dlg.ShowDialog() -eq "OK") {
            Copy-Item -LiteralPath $chaveEncontrada -Destination $dlg.FileName -Force
            $txtStatus.Text = "Chave jv_auth.key copiada para: $($dlg.FileName)"
        }
    }
})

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
    @{ NomeArquivo = "tab_jogos.ps1";        GridName = "GridJogos" },
    @{ NomeArquivo = "tab_apps.ps1";         GridName = "GridApps" },
    @{ NomeArquivo = "tab_bloat.ps1";        GridName = "GridBloat" },
    @{ NomeArquivo = "tab_updates.ps1";      GridName = "GridUpdates" },
    @{ NomeArquivo = "tab_ferramentas.ps1";  GridName = "GridFerramentas" },
    @{ NomeArquivo = "tab_info.ps1";         GridName = "GridInfo" },
    @{ NomeArquivo = "tab_sem_admin.ps1";    GridName = "GridSemAdmin" }
)

$global:CallbacksIdiomaModulos = @()
$idxMod = 0
$totMod = $modulosMapa.Count

foreach ($mod in $modulosMapa) {
    $idxMod++
    $pctAtual = 15 + [math]::Round(($idxMod / $totMod) * 80)
    Update-Splash "[$idxMod/$totMod] Carregando $($mod.NomeArquivo)..." $pctAtual

    $gridAlvo = $global:Window.FindName($mod.GridName)
    $urlModulo = "$repoBaseUrl/$($mod.NomeArquivo)?t=$(Get-Random)"
    try {
        $codigoModulo = Invoke-RestMethod -Uri $urlModulo -ErrorAction Stop
        Write-LogTerminal "[MODULO OK] $($mod.NomeArquivo) carregado." "Green"
        Invoke-Expression $codigoModulo
    } catch {
        Write-LogTerminal "[AVISO] $($mod.NomeArquivo): $($_.Exception.Message)" "DarkGray"
        if ($gridAlvo.Children.Count -eq 0) {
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

# Salvar e Carregar Perfil (.json) + Exportar Script Autonomo (.ps1)
Add-Type -AssemblyName System.Windows.Forms
$global:Window.FindName("BtnSaveProf").Add_Click({
    $todas = @($global:AcoesOtimizar) + @($global:AcoesDesempenho)
    $marcadas = @($todas | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.CheckBox.Name })
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Perfil JV Optimizer (*.json)|*.json"
    $dlg.FileName = "MeuPerfil_JVOptimizer.json"
    if ($dlg.ShowDialog() -eq "OK") {
        @{ Versao = $versaoAtual; Data = (Get-Date -Format "yyyy-MM-dd"); Marcadas = $marcadas } | ConvertTo-Json | Out-File $dlg.FileName -Encoding UTF8 -Force
        $txtStatus.Text = "Perfil salvo ($($marcadas.Count) opcoes) em: $($dlg.FileName)"
    }
})

$global:Window.FindName("BtnLoadProf").Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = "Perfil JV Optimizer (*.json)|*.json"
    if ($dlg.ShowDialog() -eq "OK") {
        $dados = Get-Content $dlg.FileName -Raw -Encoding UTF8 | ConvertFrom-Json
        $todas = @($global:AcoesOtimizar) + @($global:AcoesDesempenho)
        foreach ($a in $todas) { $a.CheckBox.IsChecked = ($dados.Marcadas -contains $a.CheckBox.Name) }
        $txtStatus.Text = "Perfil carregado com sucesso ($($dados.Marcadas.Count) opcoes marcadas)!"
    }
})

$global:Window.FindName("BtnExportPs1").Add_Click({
    $todas = @($global:AcoesOtimizar) + @($global:AcoesDesempenho)
    $selecionadas = @($todas | Where-Object { $_.CheckBox.IsChecked })
    if ($selecionadas.Count -eq 0) { $txtStatus.Text = "Marque pelo menos 1 ajuste antes de exportar o .PS1!"; return }
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Script PowerShell (*.ps1)|*.ps1"
    $dlg.FileName = "JVOptimizer_AutoSetup.ps1"
    if ($dlg.ShowDialog() -eq "OK") {
        $linhasPs1 = @("# Script Autonomo gerado pelo JV Optimizer [$versaoAtual] em $(Get-Date)", "Write-Host 'Aplicando $($selecionadas.Count) otimizacoes...' -ForegroundColor Cyan")
        foreach ($s in $selecionadas) {
            $linhasPs1 += "`n# --- $($s.Nome) ---"
            $linhasPs1 += $s.ApplyScript.ToString()
        }
        $linhasPs1 += "`nWrite-Host 'Concluido! Reinicie o PC para aplicar tudo.' -ForegroundColor Green"
        $linhasPs1 | Out-File $dlg.FileName -Encoding UTF8 -Force
        $txtStatus.Text = "Script autonomo .PS1 gerado com $($selecionadas.Count) ajustes!"
    }
})

function Atualizar-IdiomaGlobal([string]$lang) {
    $global:IdiomaAtual = $lang
    $t = $global:Traducoes[$lang]
    $txtSearchHint.Text = $t.SearchPlaceholder
    $global:Window.FindName("TxtLegNormal").Text      = $t.LegNormal
    $global:Window.FindName("TxtLegAmarelo").Text     = $t.LegAmarelo
    $global:Window.FindName("TxtLegLaranja").Text     = $t.LegLaranja
    $global:Window.FindName("TxtLegVermelho").Text    = $t.LegVermelho
    $global:Window.FindName("TabAuto").Header         = $t.TabAuto
    $global:Window.FindName("TabOtimizar").Header     = $t.TabOtimizar
    $global:Window.FindName("TabDesempenho").Header   = $t.TabDesempenho
    $global:Window.FindName("TabEnergia").Header      = $t.TabEnergia
    $global:Window.FindName("TabPersonalizar").Header = $t.TabPersonalizar
    $global:Window.FindName("TabJogos").Header        = $t.TabJogos
    $global:Window.FindName("TabApps").Header         = $t.TabApps
    $global:Window.FindName("TabBloat").Header        = $t.TabBloat
    $global:Window.FindName("TabUpdates").Header      = $t.TabUpdates
    $global:Window.FindName("TabFerramentas").Header  = $t.TabFerramentas
    $global:Window.FindName("TabInfo").Header         = $t.TabInfo
    $global:Window.FindName("TabSemAdmin").Header     = $t.TabSemAdmin
    $global:Window.FindName("ChkRestore").Content     = $t.ChkRestore
    $global:Window.FindName("ChkDelKey").Content      = $t.ChkDelKey
    $global:Window.FindName("BtnSaveProf").Content    = $t.BtnSaveProf
    $global:Window.FindName("BtnLoadProf").Content    = $t.BtnLoadProf
    $global:Window.FindName("BtnExportPs1").Content   = $t.BtnExportPs1
    $global:Window.FindName("BtnUndo").Content        = $t.BtnUndo
    $global:Window.FindName("BtnOptimize").Content    = $t.BtnOptimize
    $txtStatus.Text = if ($global:IsAdmin) { $t.StatusPronto } else { $t.StatusNoAdmin }
    $global:Window.FindName("TxtSettingsTitle").Text  = $t.SettingsTitle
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

Update-Splash "Finalizando interface..." 100
Atualizar-IdiomaGlobal "PT"

$global:Window.Add_Loaded({
    if ($splashWin -and $splashWin.IsVisible) { $splashWin.Close() }
    $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 1, [TimeSpan]::FromMilliseconds(160))
    $global:Window.BeginAnimation([System.Windows.Window]::OpacityProperty, $anim)
})

$global:Window.Add_Closed({
    if ($global:Window.FindName("ChkDelKey").IsChecked -and $chaveEncontrada -and (Test-Path -LiteralPath $chaveEncontrada)) {
        Remove-Item -LiteralPath $chaveEncontrada -Force
        Write-LogTerminal "[SEGURANCA] Chave jv_auth.key removida deste PC." "Yellow"
    }
})

[void]$global:Window.ShowDialog()
