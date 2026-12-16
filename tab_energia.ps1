# ==============================================================================
# MODULO: tab_energia.ps1 (ABA ENERGIA - PLANOS, TURBO POR APP E IMPORTACAO .POW)
# ==============================================================================

$u1 = "http://schemas.microsoft.com/winfx/2006/xaml/presentation"
$u2 = "http://schemas.microsoft.com/winfx/2006/xaml"

[xml]$energiaXaml = @"
<StackPanel xmlns="$u1" xmlns:x="$u2" Margin="4">

    <Border Background="#171E30" BorderBrush="#2A3580" BorderThickness="1" CornerRadius="4" Padding="12,8" Margin="0,0,0,14">
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0">
                <TextBlock Name="LblPlanoAtualTitulo" Text="PLANO DE ENERGIA ATIVO NO MOMENTO:" Foreground="#94A3B8" FontSize="11" FontWeight="Bold"/>
                <TextBlock Name="TxtPlanoAtivoNome" Text="Carregando..." Foreground="#4ADE80" FontSize="14" FontWeight="Bold" Margin="0,2,0,0"/>
            </StackPanel>
            <Button Name="BtnEnergiaRefresh" Grid.Column="1" Content="Atualizar Planos" VerticalAlignment="Center"/>
        </Grid>
    </Border>

    <TextBlock Name="SecPlanosNativos" Text="PLANOS NATIVOS DO WINDOWS (1 CLIQUE)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,14">
        <Button Name="BtnPwrSave" Content="Economia de Energia" Margin="0,0,8,6"/>
        <Button Name="BtnPwrBal" Content="Equilibrado (Padrao)" Margin="0,0,8,6"/>
        <Button Name="BtnPwrHigh" Content="Alto Desempenho" Foreground="#FB923C" Margin="0,0,8,6"/>
        <Button Name="BtnPwrUlt" Content="Desempenho Maximo (Ultimate)" Foreground="#FB923C" Margin="0,0,8,6"/>
    </WrapPanel>

    <TextBlock Name="SecPlanosJV" Text="PLANOS CUSTOMIZADOS JV OPTIMIZER" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,14">
        <Button Name="BtnJVQuiet" Content="JV — Silencioso &amp; Frio (Notebooks)" Margin="0,0,10,6"/>
        <Button Name="BtnJVGame" Content="JV — Potente &amp; Jogos (Desktop)" Foreground="#FB923C" Margin="0,0,10,6"/>
    </WrapPanel>

    <StackPanel Name="BoxOEM" Visibility="Collapsed" Margin="0,0,0,14">
        <TextBlock Name="SecPlanosOEM" Text="PLANOS DE FABRICA DETECTADOS (OEM)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
        <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
        <WrapPanel Name="PanelOEM"/>
    </StackPanel>

    <TextBlock Name="SecAjustesEnergia" Text="CONTROLES AVANCADOS SEPARADOS" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <CheckBox Name="ChkCoreParking" Style="{StaticResource Win11Toggle}" Content="Desativar Core Parking (Manter 100% dos nucleos acordados)" Foreground="#FB923C" Margin="0,4"/>
        <CheckBox Name="ChkIdleDisable" Style="{StaticResource Win11Toggle}" Content="Latencia Extrema — Idle Disabled (Zera descanso da CPU / Marca 100% no Gerenciador)" Foreground="#F87171" Margin="0,6"/>
        <StackPanel Orientation="Horizontal" Margin="0,8,0,2">
            <TextBlock Name="LblSuspensao" Text="Suspensao do PC:" Foreground="#CBD5E1" VerticalAlignment="Center" Margin="0,0,10,0"/>
            <Button Name="BtnSleep15" Content="15 min" Padding="9,3" Margin="0,0,6,0"/>
            <Button Name="BtnSleep30" Content="30 min" Padding="9,3" Margin="0,0,6,0"/>
            <Button Name="BtnSleepNever" Content="Nunca (Desativar)" Foreground="#FB923C" Padding="9,3"/>
        </StackPanel>
    </StackPanel>
    <TextBlock Name="SecTurboApp" Text="TURBO BOOST INTELIGENTE POR APLICATIVO (LISTA DE .EXE)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <StackPanel Margin="0,0,0,14">
        <TextBlock Name="TxtTurboDesc" Text="Ativa o Boost Agressivo da CPU automaticamente apenas enquanto estes programas estiverem abertos:" Foreground="#94A3B8" FontSize="11.5" Margin="0,0,0,6"/>
        <StackPanel Orientation="Horizontal" Margin="0,0,0,6">
            <TextBox Name="TxtNovoExe" Width="220" Height="26" Background="#171D2B" Foreground="White" BorderBrush="#2A344D" Padding="6,3" VerticalContentAlignment="Center" Text="HD-Player.exe"/>
            <Button Name="BtnAddExe" Content="+ Adicionar" Margin="6,0,6,0" Padding="10,3"/>
            <Button Name="BtnPickExe" Content="Procurar .exe..." Padding="10,3" Margin="0,0,6,0"/>
            <Button Name="BtnRemExe" Content="Remover Selecionado" Padding="10,3"/>
        </StackPanel>
        <ListBox Name="ListTurboExes" Height="74" Background="#171D2B" Foreground="#E2E8F0" BorderBrush="#2A344D" Margin="0,0,0,6"/>
        <CheckBox Name="ChkTurboAppAtivo" Style="{StaticResource Win11Toggle}" Content="Habilitar Monitor de Turbo Boost por Aplicativo em Segundo Plano" Foreground="#FB923C"/>
    </StackPanel>

    <TextBlock Name="SecPowIO" Text="IMPORTAR E EXPORTAR PLANOS (.POW)" Foreground="#74C0FC" FontWeight="Bold" FontSize="12" Margin="0,0,0,4"/>
    <Border Background="#232C42" Height="1" Margin="0,0,0,8"/>
    <WrapPanel Margin="0,0,0,10">
        <Button Name="BtnImportPow" Content="Importar Arquivo .pow..." Margin="0,0,8,4"/>
        <Button Name="BtnExportPow" Content="Exportar Plano Atual (.pow)..." Margin="0,0,8,4"/>
    </WrapPanel>
</StackPanel>
"@

$energiaReader = New-Object System.Xml.XmlNodeReader $energiaXaml
$energiaRoot = [Windows.Markup.XamlReader]::Load($energiaReader)
$gridAlvo.Children.Add($energiaRoot) | Out-Null

$txtPlanoAtivo = $energiaRoot.FindName("TxtPlanoAtivoNome")
$boxOEM        = $energiaRoot.FindName("BoxOEM")
$panelOEM      = $energiaRoot.FindName("PanelOEM")
$chkCorePark   = $energiaRoot.FindName("ChkCoreParking")
$chkIdleDis    = $energiaRoot.FindName("ChkIdleDisable")
$listExes      = $energiaRoot.FindName("ListTurboExes")
$txtNovoExe    = $energiaRoot.FindName("TxtNovoExe")
$chkTurboApp   = $energiaRoot.FindName("ChkTurboAppAtivo")

$listaExesPadrao = @("HD-Player.exe", "Bluestacks.exe", "javaw.exe")
foreach ($exeItem in $listaExesPadrao) { $listExes.Items.Add($exeItem) | Out-Null }

function Atualizar-StatusEnergia {
    $ativoRaw = (powercfg /getactivescheme) -join " "
    if ($ativoRaw -match "\((.+)\)") {
        $txtPlanoAtivo.Text = $Matches[1]
    } else {
        $txtPlanoAtivo.Text = $ativoRaw
    }

    $panelOEM.Children.Clear()
    $todosPlanos = powercfg /list
    $achouOEM = $false
    foreach ($linha in $todosPlanos) {
        if ($linha -match "([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\s+\((.+)\)") {
            $guidP = $Matches[1]
            $nomeP = $Matches[2]
            if ($guidP -notin @("381b4222-f694-41f0-9685-ff5bb260df2e","8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c","a1841308-3541-4fab-bc81-f71556f20b4a","e9a42b02-d5df-448d-aa00-03f14749eb61") -and $nomeP -notmatch "^JV ") {
                $achouOEM = $true
                $btnOem = New-Object System.Windows.Controls.Button
                $btnOem.Content = $nomeP
                $btnOem.Margin = "0,0,8,6"
                $btnOem.Tag = $guidP
                $btnOem.Add_Click({
                    powercfg /setactive $this.Tag | Out-Null
                    Atualizar-StatusEnergia
                })
                $panelOEM.Children.Add($btnOem) | Out-Null
            }
        }
    }
    $boxOEM.Visibility = if ($achouOEM) { "Visible" } else { "Collapsed" }
}
function Ativar-PlanoPorGuid([string]$guidAlvo, [string]$guidBaseFallback = "") {
    $lista = (powercfg /list) -join "`n"
    if ($lista -notmatch $guidAlvo -and $guidBaseFallback) {
        powercfg -duplicatescheme $guidBaseFallback $guidAlvo | Out-Null
    }
    powercfg /setactive $guidAlvo | Out-Null
    Atualizar-StatusEnergia
}

# Planos Nativos
$energiaRoot.FindName("BtnPwrSave").Add_Click({ Ativar-PlanoPorGuid "a1841308-3541-4fab-bc81-f71556f20b4a" "a1841308-3541-4fab-bc81-f71556f20b4a" })
$energiaRoot.FindName("BtnPwrBal").Add_Click({  Ativar-PlanoPorGuid "381b4222-f694-41f0-9685-ff5bb260df2e" "381b4222-f694-41f0-9685-ff5bb260df2e" })
$energiaRoot.FindName("BtnPwrHigh").Add_Click({ Ativar-PlanoPorGuid "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" })
$energiaRoot.FindName("BtnPwrUlt").Add_Click({  Ativar-PlanoPorGuid "e9a42b02-d5df-448d-aa00-03f14749eb61" "e9a42b02-d5df-448d-aa00-03f14749eb61" })

# Plano JV - Silencioso & Frio
$energiaRoot.FindName("BtnJVQuiet").Add_Click({
    $guidQ = "11111111-2222-3333-4444-555555555501"
    $lista = (powercfg /list) -join "`n"
    if ($lista -notmatch $guidQ) {
        powercfg -duplicatescheme 381b4222-f694-41f0-9685-ff5bb260df2e $guidQ | Out-Null
        powercfg -changename $guidQ "JV - Silencioso & Frio" "Plano economico e frio para notebooks" | Out-Null
    }
    powercfg -setacvalueindex $guidQ sub_processor PROCTHROTTLEMAX 99 | Out-Null
    powercfg -setdcvalueindex $guidQ sub_processor PROCTHROTTLEMAX 85 | Out-Null
    powercfg -setacvalueindex $guidQ sub_processor SYSCOOLPOL 0 | Out-Null
    powercfg /setactive $guidQ | Out-Null
    Atualizar-StatusEnergia
})

# Plano JV - Potente & Jogos (Sem alterar Suspensao!)
$energiaRoot.FindName("BtnJVGame").Add_Click({
    $guidG = "11111111-2222-3333-4444-555555555502"
    $lista = (powercfg /list) -join "`n"
    if ($lista -notmatch $guidG) {
        $base = if ($lista -match "e9a42b02-d5df-448d-aa00-03f14749eb61") { "e9a42b02-d5df-448d-aa00-03f14749eb61" } else { "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" }
        powercfg -duplicatescheme $base $guidG | Out-Null
        powercfg -changename $guidG "JV - Potente & Jogos" "Alto desempenho para jogos sem alterar suspensao" | Out-Null
    }
    powercfg -setacvalueindex $guidG sub_processor PROCTHROTTLEMIN 100 | Out-Null
    powercfg -setacvalueindex $guidG sub_processor PROCTHROTTLEMAX 100 | Out-Null
    powercfg -setacvalueindex $guidG sub_processor PERFBOOSTMODE 2 | Out-Null
    powercfg -setacvalueindex $guidG 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 | Out-Null
    powercfg -setacvalueindex $guidG 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0 | Out-Null
    powercfg /setactive $guidG | Out-Null
    Atualizar-StatusEnergia
})

# Controles Avancados Separados
$chkCorePark.Add_Checked({
    powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100 | Out-Null
    powercfg -setactive scheme_current | Out-Null
})
$chkCorePark.Add_Unchecked({
    powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 5 | Out-Null
    powercfg -setactive scheme_current | Out-Null
})

$chkIdleDis.Add_Checked({
    powercfg -setacvalueindex scheme_current sub_processor 5d76a2ca-e8c0-402f-a133-2158492d58ad 1 | Out-Null
    powercfg -setactive scheme_current | Out-Null
})
$chkIdleDis.Add_Unchecked({
    powercfg -setacvalueindex scheme_current sub_processor 5d76a2ca-e8c0-402f-a133-2158492d58ad 0 | Out-Null
    powercfg -setactive scheme_current | Out-Null
})

$energiaRoot.FindName("BtnSleep15").Add_Click({ powercfg -change -standby-timeout-ac 15 | Out-Null })
$energiaRoot.FindName("BtnSleep30").Add_Click({ powercfg -change -standby-timeout-ac 30 | Out-Null })
$energiaRoot.FindName("BtnSleepNever").Add_Click({ powercfg -change -standby-timeout-ac 0 | Out-Null })
# Gerenciamento da Lista de .EXE para Turbo Boost Inteligente
$energiaRoot.FindName("BtnAddExe").Add_Click({
    $val = $txtNovoExe.Text.Trim()
    if ($val -and -not ($listExes.Items -contains $val)) {
        if ($val -notmatch "\.exe$") { $val += ".exe" }
        $listExes.Items.Add($val) | Out-Null
        $txtNovoExe.Clear()
    }
})

$energiaRoot.FindName("BtnPickExe").Add_Click({
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = "Executaveis (*.exe)|*.exe"
    if ($dlg.ShowDialog() -eq "OK") {
        $nomeExe = [System.IO.Path]::GetFileName($dlg.FileName)
        if (-not ($listExes.Items -contains $nomeExe)) { $listExes.Items.Add($nomeExe) | Out-Null }
    }
})

$energiaRoot.FindName("BtnRemExe").Add_Click({
    if ($listExes.SelectedItem) { $listExes.Items.Remove($listExes.SelectedItem) }
})

# Timer leve (a cada 4 segundos) enquanto o app estiver aberto para alternar Turbo Boost por .EXE
$global:TimerTurboApp = New-Object System.Windows.Threading.DispatcherTimer
$global:TimerTurboApp.Interval = [TimeSpan]::FromSeconds(4)
$global:UltimoEstadoBoost = -1

$global:TimerTurboApp.Add_Tick({
    if (-not $chkTurboApp.IsChecked) { return }
    $alvos = @()
    foreach ($it in $listExes.Items) { $alvos += ($it -replace "\.exe$","") }
    $rodando = Get-Process -Name $alvos -ErrorAction SilentlyContinue
    $modoDesejado = if ($rodando) { 2 } else { 1 }
    if ($modoDesejado -ne $global:UltimoEstadoBoost) {
        $global:UltimoEstadoBoost = $modoDesejado
        powercfg -setacvalueindex scheme_current sub_processor PERFBOOSTMODE $modoDesejado | Out-Null
        powercfg -setactive scheme_current | Out-Null
    }
})
$global:TimerTurboApp.Start()

# Importar e Exportar .POW
$energiaRoot.FindName("BtnImportPow").Add_Click({
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = "Planos de Energia (*.pow)|*.pow"
    if ($dlg.ShowDialog() -eq "OK") {
        $novoGuid = [guid]::NewGuid().ToString()
        powercfg /import $dlg.FileName $novoGuid | Out-Null
        powercfg /setactive $novoGuid | Out-Null
        Atualizar-StatusEnergia
    }
})

$energiaRoot.FindName("BtnExportPow").Add_Click({
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Plano de Energia (*.pow)|*.pow"
    $dlg.FileName = "JV_PowerPlan_Backup.pow"
    if ($dlg.ShowDialog() -eq "OK") {
        $ativoRaw = (powercfg /getactivescheme) -join " "
        if ($ativoRaw -match "([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})") {
            powercfg /export $dlg.FileName $Matches[1] | Out-Null
        }
    }
})

$energiaRoot.FindName("BtnEnergiaRefresh").Add_Click({ Atualizar-StatusEnergia })

# Tooltips explicativos
$energiaRoot.FindName("BtnJVQuiet").ToolTip     = "Limita CPU em 99% (desliga Turbo Boost) para manter notebooks frios e silenciosos."
$energiaRoot.FindName("BtnJVGame").ToolTip      = "Ativa Desempenho Maximo + PCIe ASPM Desligado + Rede Maxima sem alterar sua suspensao."
$chkCorePark.ToolTip                            = "Impede que o Windows desligue nucleos secundarios da CPU. Melhora 1% Low FPS (aumenta consumo em notebooks)."
$chkIdleDis.ToolTip                             = "Comando extremo (5d76a2ca...=1): impede qualquer repouso da CPU. Trava leitura em 100% no Gerenciador e esquenta mais parado."

Atualizar-StatusEnergia
