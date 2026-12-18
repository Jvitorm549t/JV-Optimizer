# ==============================================================================
# MODULO: tab_sem_admin.ps1 (ABA EXCLUSIVA SEM ADMIN - 100% HKCU & USUARIO)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$noAdmXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <Border Background="#171D2B" BorderBrush="#FACC15" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,14">
        <StackPanel>
            <TextBlock Text="MODO USUARIO PADRAO ATIVO (SEM SENHA DE ADMINISTRADOR)" Foreground="#FACC15" FontWeight="Bold" FontSize="12.5"/>
            <TextBlock Text="Todas as opcoes desta aba funcionam 100% sem privilegios de Admin (Registro do Usuario HKCU, %TEMP% e GPU DirectX)." Foreground="#CBD5E1" FontSize="11.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
        </StackPanel>
    </Border>

    <TextBlock Text="LIMPEZA &amp; DESEMPENHO SEM ADMIN" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="NoAdmTemp" Content="Limpar Arquivos Temporarios do Usuario (%TEMP%) + Cache DNS" IsChecked="True" Margin="0,4"/>
        <CheckBox Name="NoAdmGameDvr" Content="Desativar Game DVR e Gravacao em Segundo Plano do Xbox (Melhora FPS)" IsChecked="True" Margin="0,6"/>
        <CheckBox Name="NoAdmBgApps" Content="Bloquear Apps da Microsoft Store em Segundo Plano" IsChecked="True" Margin="0,6"/>
        <CheckBox Name="NoAdmStickyKeys" Content="Desativar Teclas de Aderencia (Shift 5x em jogos)" IsChecked="True" Margin="0,6"/>
        <CheckBox Name="NoAdmNoMouseAccel" Content="Desativar Aceleracao do Mouse (Mira 1:1 linear para jogos)" IsChecked="True" Margin="0,6"/>
        <CheckBox Name="NoAdmVfxFast" Content="Efeitos Visuais 'Rapido, Mas Nao Feio' (Preserva fontes ClearType)" Margin="0,6"/>
    </StackPanel>

    <TextBlock Text="PRIVACIDADE &amp; VISUAL DO WINDOWS (SEM ADMIN)" Foreground="#FACC15" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="NoAdmAds" Foreground="#FACC15" Content="Cortar ID de Propaganda, Dicas da Tela de Bloqueio e Sugestoes no Menu Iniciar" IsChecked="True" Margin="0,4"/>
        <CheckBox Name="NoAdmCopilot" Foreground="#FACC15" Content="Ocultar / Bloquear Windows Copilot no Usuario Atual" Margin="0,6"/>
        <CheckBox Name="NoAdmDarkMode" Content="Ativar Modo Escuro Global (Sistema e Apps)" Margin="0,6"/>
        <CheckBox Name="NoAdmClassicMenu" Content="Menu de Contexto Classico do Windows 11 (Botao direito completo)" Margin="0,6"/>
        <CheckBox Name="NoAdmFastExplorer" Content="Explorador de Arquivos Instantaneo + Mostrar Extensoes (.exe, .zip)" Margin="0,6"/>
        <CheckBox Name="NoAdmEndTask" Content="Ativar 'Finalizar Tarefa' ao clicar com botao direito na Barra de Tarefas (Win 11)" Margin="0,6"/>
    </StackPanel>

    <Border Background="#232C42" Height="1" Margin="0,4,0,10"/>
    <WrapPanel>
        <Button Name="BtnNoAdmApply" Content="APLICAR OTIMIZACOES SEM ADMIN AGORA" Background="#00008B" BorderBrush="#60A5FA" Padding="14,8" FontSize="12.5" Margin="0,0,8,6"/>
        <Button Name="BtnNoAdmGpu" Content="Forcar GPU Dedicada em Jogos/Emuladores" Margin="0,0,8,6"/>
        <Button Name="BtnNoAdmExplorer" Content="Reiniciar Windows Explorer" Background="#1E2538" Margin="0,0,8,6"/>
    </WrapPanel>
</StackPanel>
"@
$noAdmReader = New-Object System.Xml.XmlNodeReader $noAdmXaml
$noAdmRoot = [Windows.Markup.XamlReader]::Load($noAdmReader)
$gridAlvo.Children.Add($noAdmRoot) | Out-Null

function Set-RegUserOnly([string]$path, [string]$name, $value, [string]$type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}

$noAdmRoot.FindName("BtnNoAdmApply").Add_Click({
    $livreAntes = (Get-Volume -DriveLetter C -ErrorAction SilentlyContinue).SizeRemaining
    $aplicados = 0

    if ($noAdmRoot.FindName("NoAdmTemp").IsChecked) {
        Get-ChildItem -Path "$env:TEMP\*" -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
        ipconfig /flushdns | Out-Null
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmGameDvr").IsChecked) {
        Set-RegUserOnly "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0
        Set-RegUserOnly "HKCU:\System\GameConfigStore" "GameDVR_FSEBehaviorMode" 2
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmBgApps").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmStickyKeys").IsChecked) {
        Set-RegUserOnly "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "506" "String"
        Set-RegUserOnly "HKCU:\Control Panel\Accessibility\ToggleKeys" "Flags" "58" "String"
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmNoMouseAccel").IsChecked) {
        Set-RegUserOnly "HKCU:\Control Panel\Mouse" "MouseSpeed" "0" "String"
        Set-RegUserOnly "HKCU:\Control Panel\Mouse" "MouseThreshold1" "0" "String"
        Set-RegUserOnly "HKCU:\Control Panel\Mouse" "MouseThreshold2" "0" "String"
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmVfxFast").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 3
        Set-RegUserOnly "HKCU:\Control Panel\Desktop" "FontSmoothing" "2" "String"
        Set-RegUserOnly "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" "0" "String"
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 0
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmAds").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 0
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SystemPaneSuggestionsEnabled" 0
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "RotatingLockScreenOverlayEnabled" 0
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmCopilot").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowCopilotButton" 0
        $aplicados++
    }
    if ($noAdmRoot.FindName("NoAdmDarkMode").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 0
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 0
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmClassicMenu").IsChecked) {
        $p = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
        if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
        Set-ItemProperty -Path $p -Name "(Default)" -Value "" -Force
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmFastExplorer").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" "FolderType" "NotSpecified" "String"
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 0
        $aplicados++
    }

    if ($noAdmRoot.FindName("NoAdmEndTask").IsChecked) {
        Set-RegUserOnly "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" 1
        $aplicados++
    }

    $livreDepois = (Get-Volume -DriveLetter C -ErrorAction SilentlyContinue).SizeRemaining
    $ganhoMB = [math]::Max(0, [math]::Round(($livreDepois - $livreAntes) / 1MB, 1))
    $txtStatus.Text = "Modo Sem Admin concluido! ($aplicados ajustes aplicados | $ganhoMB MB liberados)"
})

$noAdmRoot.FindName("BtnNoAdmGpu").Add_Click({
    $alvosGpu = @(
        "C:\Program Files\BlueStacks_nxt\HD-Player.exe",
        "C:\Program Files\BlueStacks\HD-Player.exe",
        "C:\Program Files\LDPlayer\LDPlayer9\dnplayer.exe",
        "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\bin\win64\cs2.exe",
        "C:\Riot Games\VALORANT\live\ShooterGame\Binaries\Win64\VALORANT-Win64-Shipping.exe"
    )
    $countGpu = 0
    foreach ($exe in $alvosGpu) {
        if (Test-Path $exe) {
            Set-RegUserOnly "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences" $exe "GpuPreference=2;" "String"
            $countGpu++
        }
    }
    $txtStatus.Text = "GPU Dedicada forcada via HKCU (Sem Admin) em $countGpu executaveis encontrados!"
})

$noAdmRoot.FindName("BtnNoAdmExplorer").Add_Click({
    Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
    Start-Process "explorer.exe"
})
