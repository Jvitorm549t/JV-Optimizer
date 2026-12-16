# ==============================================================================
# MODULO: tab_personalizar.ps1 (ABA PERSONALIZAR - VISUAL, MOUSE E EXPLORER)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$persXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <TextBlock Name="SecVfx" Text="EFEITOS VISUAIS DO WINDOWS (3 NIVEIS)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,16">
        <Button Name="BtnVfxBonito" Content="Bonito (Padrao do Windows)" Margin="0,0,8,6"/>
        <Button Name="BtnVfxEquil" Content="Rapido, Mas Nao Feio (Equilibrado)" Margin="0,0,8,6"/>
        <Button Name="BtnVfxMax" Content="Desempenho Maximo (Classico)" Foreground="#FACC15" Margin="0,0,8,6"/>
    </WrapPanel>

    <TextBlock Name="SecAparencia" Text="APARENCIA E SISTEMA (WINDOWS 10 / 11)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,16">
        <CheckBox Name="ChkDarkMode" Style="{StaticResource Win11Toggle}" Content="Modo Escuro Global (Sistema e Aplicativos)" Margin="0,4"/>
        <CheckBox Name="ChkClassicMenu" Style="{StaticResource Win11Toggle}" Content="Menu de Contexto Classico do Windows 11 (Botao direito completo)" Margin="0,6"/>
        <CheckBox Name="ChkVerboseBoot" Style="{StaticResource Win11Toggle}" Content="Tela Azul (BSoD) e Logon Detalhado (Mostra servicos ao ligar/desligar)" Margin="0,6"/>
    </StackPanel>

    <TextBlock Name="SecMouseExp" Text="MOUSE E EXPLORADOR DE ARQUIVOS" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,16">
        <CheckBox Name="ChkNoMouseAccel" Style="{StaticResource Win11Toggle}" Content="Desativar Aceleracao do Mouse (Mira 1:1 linear para jogos)" Margin="0,4"/>
        <CheckBox Name="ChkShowExt" Style="{StaticResource Win11Toggle}" Content="Mostrar Extensoes de Arquivos (.exe, .ps1, .zip)" Margin="0,6"/>
        <CheckBox Name="ChkShowHidden" Style="{StaticResource Win11Toggle}" Content="Mostrar Arquivos e Pastas Ocultas" Margin="0,6"/>
        <CheckBox Name="ChkThisPC" Style="{StaticResource Win11Toggle}" Content="Abrir Explorador de Arquivos direto em 'Este Computador'" Margin="0,6"/>
    </StackPanel>

    <TextBlock Name="SecTaskbar" Text="BARRA DE TAREFAS (WINDOWS 11)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="ChkTaskbarLeft" Style="{StaticResource Win11Toggle}" Content="Alinhar Icones da Barra de Tarefas a Esquerda" Margin="0,4"/>
        <CheckBox Name="ChkHideWidgets" Style="{StaticResource Win11Toggle}" Content="Ocultar Widgets, Chat e Visao de Tarefas da Barra" Margin="0,6"/>
    </StackPanel>

    <WrapPanel Margin="0,4,0,10">
        <Button Name="BtnRestartExplorer" Content="Reiniciar Windows Explorer (Aplicar Visual)" Background="#1C2B99" Margin="0,0,8,4"/>
    </WrapPanel>
</StackPanel>
"@
$persReader = New-Object System.Xml.XmlNodeReader $persXaml
$persRoot = [Windows.Markup.XamlReader]::Load($persReader)
$gridAlvo.Children.Add($persRoot) | Out-Null

$chkDarkMode    = $persRoot.FindName("ChkDarkMode")
$chkClassicMenu = $persRoot.FindName("ChkClassicMenu")
$chkVerboseBoot = $persRoot.FindName("ChkVerboseBoot")
$chkNoMouseAcc  = $persRoot.FindName("ChkNoMouseAccel")
$chkShowExt     = $persRoot.FindName("ChkShowExt")
$chkShowHidden  = $persRoot.FindName("ChkShowHidden")
$chkThisPC      = $persRoot.FindName("ChkThisPC")
$chkTaskbarLeft = $persRoot.FindName("ChkTaskbarLeft")
$chkHideWidgets = $persRoot.FindName("ChkHideWidgets")

function Set-RegValueSafe([string]$path, [string]$name, $value, [string]$type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}

# Ler estado atual do PC ao abrir a aba (Interruptores Inteligentes!)
function Ler-EstadoPersonalizar {
    $theme = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -ErrorAction SilentlyContinue).AppsUseLightTheme
    $chkDarkMode.IsChecked = ($theme -eq 0)

    $clsidMenu = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    $chkClassicMenu.IsChecked = (Test-Path $clsidMenu)

    $verb = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "VerboseStatus" -ErrorAction SilentlyContinue).VerboseStatus
    $chkVerboseBoot.IsChecked = ($verb -eq 1)

    $mSpeed = (Get-ItemProperty "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -ErrorAction SilentlyContinue).MouseSpeed
    $chkNoMouseAcc.IsChecked = ($mSpeed -eq "0")

    $ext = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -ErrorAction SilentlyContinue).HideFileExt
    $chkShowExt.IsChecked = ($ext -eq 0)

    $hid = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -ErrorAction SilentlyContinue).Hidden
    $chkShowHidden.IsChecked = ($hid -eq 1)

    $launch = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -ErrorAction SilentlyContinue).LaunchTo
    $chkThisPC.IsChecked = ($launch -eq 1)

    $al = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -ErrorAction SilentlyContinue).TaskbarAl
    $chkTaskbarLeft.IsChecked = ($al -eq 0)

    $da = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -ErrorAction SilentlyContinue).TaskbarDa
    $chkHideWidgets.IsChecked = ($da -eq 0)
}
# 3 Niveis de Efeitos Visuais
$persRoot.FindName("BtnVfxBonito").Add_Click({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 1
    Set-RegValueSafe "HKCU:\Control Panel\Desktop" "FontSmoothing" "2" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Desktop" "DragFullWindows" "1" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" "1" "String"
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "IconsOnly" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ListviewAlphaSelect" 1
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 1
})

$persRoot.FindName("BtnVfxEquil").Add_Click({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 3
    Set-RegValueSafe "HKCU:\Control Panel\Desktop" "FontSmoothing" "2" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Desktop" "DragFullWindows" "1" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" "0" "String"
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "IconsOnly" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ListviewAlphaSelect" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 0
})

$persRoot.FindName("BtnVfxMax").Add_Click({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 2
    Set-RegValueSafe "HKCU:\Control Panel\Desktop" "DragFullWindows" "0" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" "0" "String"
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "IconsOnly" 1
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ListviewAlphaSelect" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 0
})

# Dark Mode
$chkDarkMode.Add_Checked({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 0
})
$chkDarkMode.Add_Unchecked({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 1
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 1
})

# Menu Classico Win 11
$chkClassicMenu.Add_Checked({
    $p = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "(Default)" -Value "" -Force
})
$chkClassicMenu.Add_Unchecked({
    $p = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
    if (Test-Path $p) { Remove-Item -Path $p -Recurse -Force }
})
# BSoD & Logon Detalhado (Verbose)
$chkVerboseBoot.Add_Checked({
    Set-RegValueSafe "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" "VerboseStatus" 1
    Set-RegValueSafe "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" "DisplayParameters" 1
})
$chkVerboseBoot.Add_Unchecked({
    Set-RegValueSafe "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" "VerboseStatus" 0
    Set-RegValueSafe "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" "DisplayParameters" 0
})

# Desativar Aceleracao do Mouse (1:1)
$chkNoMouseAcc.Add_Checked({
    Set-RegValueSafe "HKCU:\Control Panel\Mouse" "MouseSpeed" "0" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Mouse" "MouseThreshold1" "0" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Mouse" "MouseThreshold2" "0" "String"
})
$chkNoMouseAcc.Add_Unchecked({
    Set-RegValueSafe "HKCU:\Control Panel\Mouse" "MouseSpeed" "1" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Mouse" "MouseThreshold1" "6" "String"
    Set-RegValueSafe "HKCU:\Control Panel\Mouse" "MouseThreshold2" "10" "String"
})

# Extensoes, Ocultos e Este Computador
$chkShowExt.Add_Checked({    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 0 })
$chkShowExt.Add_Unchecked({  Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 1 })

$chkShowHidden.Add_Checked({   Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 1 })
$chkShowHidden.Add_Unchecked({ Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 2 })

$chkThisPC.Add_Checked({   Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "LaunchTo" 1 })
$chkThisPC.Add_Unchecked({ Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "LaunchTo" 2 })

# Barra de Tarefas Win 11
$chkTaskbarLeft.Add_Checked({   Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" 0 })
$chkTaskbarLeft.Add_Unchecked({ Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" 1 })

$chkHideWidgets.Add_Checked({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarDa" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarMn" 0
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" 0
})
$chkHideWidgets.Add_Unchecked({
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarDa" 1
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarMn" 1
    Set-RegValueSafe "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" 1
})

# Reiniciar Explorer
$persRoot.FindName("BtnRestartExplorer").Add_Click({
    Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
    Start-Process "explorer.exe"
})

# Tooltips explicativos
$persRoot.FindName("BtnVfxEquil").ToolTip = "Desativa animacoes pesadas de janela, mas preserva fontes suaves (ClearType) e miniaturas."
$chkNoMouseAcc.ToolTip                    = "Desliga o 'Aprimorar precisao do ponteiro' do Windows para resposta linear 1:1 em jogos."
$chkClassicMenu.ToolTip                   = "Restaura o menu completo do botao direito no Windows 11 sem precisar clicar em 'Mostrar mais opcoes'."

Ler-EstadoPersonalizar
