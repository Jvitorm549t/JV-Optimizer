# ==============================================================================
# JV OPTIMIZER - VERIFICADOR AUTOMATICO & BENCHMARK DRY-RUN FIXV3 (test_jv.ps1)
# Nao altera absolutamente nada no Windows (100% simulacao/mock em memoria)
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Error.Clear()
$global:ConsoleLines = New-Object System.Collections.Generic.List[string]

function Write-Host {
    param([Parameter(Position=0)]$Object, $ForegroundColor, $BackgroundColor, [switch]$NoNewline)
    $txt = [string]$Object
    if ($NoNewline) {
        if ($global:ConsoleLines.Count -gt 0) { $global:ConsoleLines[$global:ConsoleLines.Count - 1] += $txt }
        else { $global:ConsoleLines.Add($txt) }
        [Console]::Write($txt)
    } else {
        $global:ConsoleLines.Add($txt)
        [Console]::WriteLine($txt)
    }
}

Clear-Host
Write-Host "=== INICIANDO AUDITORIA & BENCHMARK DRY-RUN DO JV OPTIMIZER ===" -ForegroundColor Cyan

$swTotal = [System.Diagnostics.Stopwatch]::StartNew()
$global:MockStats = @{ Registry = 0; FileSystem = 0; Services = 0; PowerCfg = 0; Process = 0; Network = 0; System = 0 }
$global:AuditEvents = New-Object System.Collections.Generic.List[string]

function Add-Audit([string]$cat, [string]$msg) {
    $global:MockStats[$cat]++
    $global:AuditEvents.Add("[$cat] $msg")
}

# 1. GAIOLA VIRTUAL (FUNCTION SHADOWING) - BLOQUEIA QUALQUER ALTERACAO REAL NO PC
function Set-ItemProperty { param($Path, $Name, $Value, $Type, [switch]$Force, $ErrorAction) Add-Audit "Registry" "Set-ItemProperty $Path -> $Name = $Value" }
function New-Item { param($Path, $ItemType, [switch]$Force, $ErrorAction) Add-Audit "Registry" "New-Item $Path" }
function Remove-Item { param($Path, $LiteralPath, [switch]$Recurse, [switch]$Force, $ErrorAction) Add-Audit "FileSystem" "Remove-Item $Path $LiteralPath" }
function Remove-ItemProperty { param($Path, $Name, $ErrorAction) Add-Audit "Registry" "Remove-ItemProperty $Path -> $Name" }
function Stop-Service { param($Name, [switch]$Force, $ErrorAction) Add-Audit "Services" "Stop-Service $Name" }
function Set-Service { param($Name, $StartupType, $ErrorAction) Add-Audit "Services" "Set-Service $Name -> $StartupType" }
function Start-Service { param($Name, $ErrorAction) Add-Audit "Services" "Start-Service $Name" }
function Start-Process { param($FilePath, $ArgumentList, [switch]$Wait, $WindowStyle) Add-Audit "Process" "Start-Process $FilePath $ArgumentList" }
function powercfg { Add-Audit "PowerCfg" "powercfg $($args -join ' ')" }
function fsutil { Add-Audit "FileSystem" "fsutil $($args -join ' ')" }
function netsh { Add-Audit "Network" "netsh $($args -join ' ')" }
function ipconfig { Add-Audit "Network" "ipconfig $($args -join ' ')" }
function reg { Add-Audit "Registry" "reg $($args -join ' ')" }
function shutdown { Add-Audit "Process" "shutdown $($args -join ' ')" }
function Checkpoint-Computer { param($Description, $RestorePointType, $ErrorAction) Add-Audit "System" "Checkpoint-Computer $Description" }
function Enable-ComputerRestore { param($Drive, $ErrorAction) Add-Audit "System" "Enable-ComputerRestore $Drive" }
function Optimize-Volume { param($DriveLetter, [switch]$ReTrim, $ErrorAction) Add-Audit "FileSystem" "Optimize-Volume $DriveLetter ReTrim" }
function Disable-BitLocker { param($MountPoint, $ErrorAction) Add-Audit "FileSystem" "Disable-BitLocker $MountPoint" }
function Set-WindowsReservedStorageState { param($State, $ErrorAction) Add-Audit "FileSystem" "ReservedStorage -> $State" }
function Set-DnsClientServerAddress { param($InterfaceIndex, $ServerAddresses, [switch]$ResetServerAddresses, $ErrorAction) Add-Audit "Network" "Set-DNS ($InterfaceIndex) -> $($ServerAddresses -join ',')" }
function Disable-NetAdapterPowerManagement { param($Name, $ErrorAction) Add-Audit "Network" "Disable-NetPower $Name" }
function Enable-NetAdapterPowerManagement { param($Name, $ErrorAction) Add-Audit "Network" "Enable-NetPower $Name" }
function Remove-AppxPackage { param([switch]$AllUsers, $Package, $ErrorAction) Add-Audit "FileSystem" "Remove-AppxPackage $Package" }
function Remove-AppxProvisionedPackage { param([switch]$Online, $PackageName, $ErrorAction) Add-Audit "FileSystem" "Remove-Provisioned $PackageName" }
# 2. BAIXA O run.ps1 DO GITHUB SEM EXECUTAR O ShowDialog() BLOQUEANTE
$repoUrl = "https://raw.githubusercontent.com/Jvitorm549t/JV-Optimizer/refs/heads/main"
$swBoot = [System.Diagnostics.Stopwatch]::StartNew()

Write-Host "[1/4] Baixando e carregando run.ps1 + 11 modulos..." -ForegroundColor Yellow
$rawRun = Invoke-RestMethod -Uri "$repoUrl/run.ps1?t=$(Get-Random)" -ErrorAction Stop
$rawRunSemModal = $rawRun -replace '\[void\]\$global:Window\.ShowDialog\(\)', '# [MOCKED ShowDialog]'
$rawRunSemModal = $rawRunSemModal -replace 'Start-Sleep -Milliseconds \$passo\.Delay', 'Start-Sleep -Milliseconds 10'
$rawRunSemModal = $rawRunSemModal -replace 'Clear-Host', '# [MOCKED Clear-Host]'
$rawRunSemModal = $rawRunSemModal -replace '\[System\.Windows\.MessageBox\]::Show\(\$msgReiniciar[^\)]+\)', '"No"'

Invoke-Expression $rawRunSemModal
$swBoot.Stop()

# 3. FUNCAO RECURSIVA PARA ENCONTRAR TODOS OS BOTOES E CHECKBOXES DA INTERFACE
function Get-VisualControls($parent) {
    $lista = @()
    if ($null -eq $parent) { return $lista }
    foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($parent)) {
        if ($child -is [System.Windows.Controls.Button] -or $child -is [System.Windows.Controls.CheckBox]) {
            $lista += $child
        }
        if ($child -is [System.Windows.DependencyObject]) {
            $lista += Get-VisualControls $child
        }
    }
    return $lista
}

$relatorioLinhas = New-Object System.Collections.Generic.List[string]
$dataFormatada = Get-Date -Format "ddMMyyyy"
$versaoLog = if ($versaoAtual) { $versaoAtual } else { "DEV10" }

$relatorioLinhas.Add("================================================================================")
$relatorioLinhas.Add("JV OPTIMIZER - TECHNICAL DRY-RUN AUDIT & UI BENCHMARK REPORT")
$relatorioLinhas.Add("================================================================================")
$relatorioLinhas.Add("TIMESTAMP       : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
$relatorioLinhas.Add("BUILD_VERSION   : $versaoLog")
$relatorioLinhas.Add("OS_BUILD        : $([System.Environment]::OSVersion.VersionString)")
$relatorioLinhas.Add("IS_ADMIN_ACTUAL : $global:IsAdmin")
$relatorioLinhas.Add("BOOT_AND_LOAD_MS: $($swBoot.ElapsedMilliseconds) ms")
$relatorioLinhas.Add("")
$relatorioLinhas.Add("[1. MODULE_LOAD_STATUS]")

$abasParaAuditar = @(
    @{ Tab = "TabAuto";         Grid = "GridAuto";         Nome = "tab_auto.ps1" },
    @{ Tab = "TabOtimizar";     Grid = "GridOtimizar";     Nome = "tab_otimizar.ps1" },
    @{ Tab = "TabDesempenho";   Grid = "GridDesempenho";   Nome = "tab_desempenho.ps1" },
    @{ Tab = "TabEnergia";      Grid = "GridEnergia";      Nome = "tab_energia.ps1" },
    @{ Tab = "TabPersonalizar"; Grid = "GridPersonalizar"; Nome = "tab_personalizar.ps1" },
    @{ Tab = "TabApps";         Grid = "GridApps";         Nome = "tab_apps.ps1" },
    @{ Tab = "TabBloat";        Grid = "GridBloat";        Nome = "tab_bloat.ps1" },
    @{ Tab = "TabUpdates";      Grid = "GridUpdates";      Nome = "tab_updates.ps1" },
    @{ Tab = "TabFerramentas";  Grid = "GridFerramentas";  Nome = "tab_ferramentas.ps1" },
    @{ Tab = "TabInfo";         Grid = "GridInfo";         Nome = "tab_info.ps1" },
    @{ Tab = "TabSemAdmin";     Grid = "GridSemAdmin";     Nome = "tab_sem_admin.ps1" }
)

foreach ($m in $abasParaAuditar) {
    $g = $global:Window.FindName($m.Grid)
    $temErro = ($g.Children.Count -eq 1 -and $g.Children[0] -is [System.Windows.Controls.TextBlock] -and $g.Children[0].Text -like "ERRO:*")
    if ($g.Children.Count -gt 0 -and -not $temErro) {
        $relatorioLinhas.Add("  [OK]   $($m.Nome) -> Loaded successfully (Children=$($g.Children.Count))")
    } else {
        $msgErr = if ($temErro) { $g.Children[0].Text } else { "Empty Grid" }
        $relatorioLinhas.Add("  [FAIL] $($m.Nome) -> $msgErr")
    }
}
# 4. AUDITORIA AO VIVO DE SETTINGS, BARRA SUPERIOR, 11 ABAS E BARRA INFERIOR
Write-Host ""
Write-Host "[INICIO] Iniciando auditoria interativa ao vivo..." -ForegroundColor Cyan
$relatorioLinhas.Add("")
$relatorioLinhas.Add("[2. UI_SETTINGS_AND_TOPBAR]")

$ignorarBotoes = @("BtnClose", "BtnMin", "BtnMax", "BtnOptimize", "BtnUndo", "BtnPickExe", "BtnSaveProf", "BtnLoadProf", "BtnRestartExplorer", "BtnBrowseExe", "BtnImportPow", "BtnSelExe", "BtnImportarPow", "BtnAppInstall", "BtnAppUninstall", "BtnAppUpgradeAll", "BtnBloatRemove", "BtnBloatRestore")
$totalPass = 0
$totalFail = 0
$totalFreeze = 0

function Testar-Controle([System.Windows.DependencyObject]$ctrl, [string]$contexto) {
    if ($null -eq $ctrl) { return }
    $nomeCtrl = if ($ctrl.Name) { $ctrl.Name } else { "(Unnamed)" }
  if ($ignorarBotoes -contains $nomeCtrl -or $nomeCtrl -like "*Browse*" -or $nomeCtrl -like "*Import*" -or $nomeCtrl -like "*Export*" -or $nomeCtrl -like "*Pick*" -or $nomeCtrl -like "*Vfx*") { return }

    Write-Host "    -> Testando [$nomeCtrl]... " -NoNewline -ForegroundColor DarkGray
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        if ($ctrl -is [System.Windows.Controls.Button]) {
            $ctrl.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        } elseif ($ctrl -is [System.Windows.Controls.CheckBox]) {
            $orig = $ctrl.IsChecked
            $ctrl.IsChecked = (-not [bool]$orig)
            $ctrl.IsChecked = $orig
        }
        $sw.Stop()
        $ms = $sw.ElapsedMilliseconds
        if ($ms -gt 500) {
            $script:totalFreeze++
            Write-Host "LENTO (${ms}ms)" -ForegroundColor Yellow
            $relatorioLinhas.Add("  [FREEZE_WARN: ${ms}ms] [$contexto] $($ctrl.GetType().Name) -> $nomeCtrl")
        } else {
            $script:totalPass++
            Write-Host "OK (${ms}ms)" -ForegroundColor Green
            $relatorioLinhas.Add("  [PASS: ${ms}ms] [$contexto] $($ctrl.GetType().Name) -> $nomeCtrl")
        }
    } catch {
        $sw.Stop()
        $script:totalFail++
        Write-Host "ERRO!" -ForegroundColor Red
        $relatorioLinhas.Add("  [FAIL: $($sw.ElapsedMilliseconds)ms] [$contexto] $nomeCtrl -> EXCEPTION: $($_.Exception.Message)")
    }
}

Write-Host "[TOPBAR] Abrindo Engrenagem (Configuracoes)..." -ForegroundColor Yellow
Testar-Controle ($global:Window.FindName("BtnSettings")) "TopBar_Engrenagem"
Write-Host "[TOPBAR] Fechando Engrenagem (Configuracoes)..." -ForegroundColor Yellow
Testar-Controle ($global:Window.FindName("BtnCloseSettings")) "TopBar_Engrenagem"
Write-Host "[TOPBAR] Alternando idiomas (EN-US -> PT-BR)..." -ForegroundColor Yellow
Testar-Controle ($global:Window.FindName("BtnEN")) "TopBar_Idioma"
Testar-Controle ($global:Window.FindName("BtnPT")) "TopBar_Idioma"

$relatorioLinhas.Add("")
$relatorioLinhas.Add("[3. TABS_CONTROLS_AND_POWER_PLANS_BENCHMARK]")

$numAba = 0
$totalAbas = $abasParaAuditar.Count
foreach ($m in $abasParaAuditar) {
    $numAba++
    Write-Host "[ABA $numAba/$totalAbas] Verificando $($m.Nome)..." -ForegroundColor Cyan
    $tabItem = $global:Window.FindName($m.Tab)
    if ($tabItem) { $tabItem.IsSelected = $true }
    $g = $global:Window.FindName($m.Grid)
    $controles = Get-VisualControls $g
    foreach ($c in $controles) {
        Testar-Controle $c $m.Nome
    }
    Write-Host "[ABA $numAba/$totalAbas] $($m.Nome) VERIFICADA!" -ForegroundColor Green
}

Write-Host "[BARRA INFERIOR] Testando caixas do rodape (Ponto Restauracao / Remover Chave)..." -ForegroundColor Yellow
$relatorioLinhas.Add("")
$relatorioLinhas.Add("[4. BOTTOM_BAR_AND_BATCH_ENGINE]")
Testar-Controle ($global:Window.FindName("ChkRestore")) "BottomBar"
Testar-Controle ($global:Window.FindName("ChkDelKey")) "BottomBar"

Write-Host "[LOTE] Simulando botoes OTIMIZAR AGORA & REVERTER SELECIONADOS..." -ForegroundColor Yellow
try {
    $swBatch = [System.Diagnostics.Stopwatch]::StartNew()
    Executar-LoteAcoes $false
    Executar-LoteAcoes $true
    $swBatch.Stop()
    Write-Host "[LOTE] Simulacao concluida em $($swBatch.ElapsedMilliseconds)ms!" -ForegroundColor Green
    $relatorioLinhas.Add("  [PASS: $($swBatch.ElapsedMilliseconds)ms] Executar-LoteAcoes (Apply + Undo) executado sem excecoes.")
} catch {
    Write-Host "[LOTE] ERRO na simulacao!" -ForegroundColor Red
    $relatorioLinhas.Add("  [FAIL] Executar-LoteAcoes -> EXCEPTION: $($_.Exception.Message)")
}

$swTotal.Stop()
$global:Window.Close()

$relatorioLinhas.Add("")
$relatorioLinhas.Add("[5. MOCK_AUDIT_SUMMARY & TOTALS]")
$relatorioLinhas.Add("  TOTAL_DURATION_MS : $($swTotal.ElapsedMilliseconds) ms")
$relatorioLinhas.Add("  CONTROLS_PASSED   : $totalPass")
$relatorioLinhas.Add("  CONTROLS_FAILED   : $totalFail")
$relatorioLinhas.Add("  UI_FREEZE_WARNS   : $totalFreeze (>500ms)")
foreach ($k in $global:MockStats.Keys) {
    $relatorioLinhas.Add("  MOCK_INTERCEPTED [$k] : $($global:MockStats[$k]) calls")
}
$relatorioLinhas.Add("================================================================================")

$nomeArquivoLog = "Log${dataFormatada}I${versaoLog}.txt"
$caminhoLog = "$env:USERPROFILE\Desktop\$nomeArquivoLog"
if (-not (Test-Path "$env:USERPROFILE\Desktop")) { $caminhoLog = "$env:USERPROFILE\Downloads\$nomeArquivoLog" }
$relatorioLinhas.Add("")
$relatorioLinhas.Add("[6. FULL_CONSOLE_OUTPUT_AND_ERRORS]")
foreach ($cLine in $global:ConsoleLines) {
    if ($cLine -match "\[AVISO\]|\[ERRO\]|ERRO|FAIL|LENTO|Exception") {
        $relatorioLinhas.Add("  $cLine")
    }
}
if ($Error.Count -gt 0) {
    $relatorioLinhas.Add("  --- SILENT / UNHANDLED `$Error STREAM ---")
    foreach ($errItem in $Error) {
        $relatorioLinhas.Add("  [PS_ERR] $($errItem.InvocationInfo.ScriptName):$($errItem.InvocationInfo.ScriptLineNumber) -> $($errItem.Exception.Message)")
    }
}

$relatorioLinhas | Out-File -FilePath $caminhoLog -Encoding UTF8 -Force
Write-Host ""
Write-Host "[FIM] AUDITORIA CONCLUIDA COM SUCESSO!" -ForegroundColor Green
Write-Host "Relatorio tecnico salvo em: $caminhoLog" -ForegroundColor Cyan
[Environment]::Exit(0)
