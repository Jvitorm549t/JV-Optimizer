JV Optimizer [DEV9]

Script modular de pós-formatação, debloat e low-level tweaking para Windows 10/11, escrito em PowerShell 5.1+ com interface nativa em WPF/XAML.
Carrega os módulos dinamicamente direto da branch main via Invoke-RestMethod com cache-buster (?t=Random) e isolamento de escopo, sem precisar compilar .exe nem instalar dependências prévias.

Arquitetura Modular (10 Módulos)

• run.ps1 — Core engine, janela WPF borderless, motor de execução em lote (Apply / Undo), detector de elevação UAC (Read-Only Mode sem admin), cache-buster e verificação SHA-256 local (jv_auth.key).
• tab_auto.ps1 — Perfis de auto-marcação (Safe, Balanced, Gamer, Laptop) com detecção de bateria via Win32_Battery para travar tweaks agressivos em notebook.
• tab_otimizar.ps1 — Limpeza de %TEMP%/Prefetch/SoftwareDistribution, fsutil (disablelastaccess, disable8dot3, ReTrim), corte de telemetria (DiagTrack), bloqueio de Copilot/Recall, Reserved Storage (~7 GB), DisableWpbtExecution, ConsumerFeatures e serviços não-críticos.
• tab_desempenho.ps1 — Hub unificado de latência e frametime: troca rápida de DNS via Set-DnsClientServerAddress (1.1.1.1 / 8.8.8.8), HwSchMode (HAGS), OverlayTestMode=5 (MPO Off), GameDVR_Enabled=0, TCPNoDelay + TcpAckFrequency (Nagle), SvcHostSplitThresholdInKB dinâmico pela RAM física (>= 8 GB), CpuPriorityClass=3 via IFEO e GpuPreference=2 para emuladores (HD-Player, BlueStacks, LDPlayer).
• tab_energia.ps1 — Wrapper de powercfg para esquemas ocultos (Ultimate Performance), importação de .pow, detecção de planos OEM e controle de C-States.
• tab_personalizar.ps1 — Tweaks de UI/Explorer via HKCU: VisualFXSetting (preservando FontSmoothing=2), Dark Mode, CLSID do menu de contexto clássico do Win11, curva linear 1:1 de mouse (MouseSpeed=0), FolderType=NotSpecified e TaskbarEndTask=1.
• tab_apps.ps1 — Frontend unificado para WinGet e Chocolatey (com auto-bootstrap do choco e registro Appx do DesktopAppInstaller), instalador/desinstalador em fila silenciosa e filtro de pacotes já instalados via Uninstall registry keys.
• tab_bloat.ps1 — Remoção via Remove-AppxPackage / Remove-AppxProvisionedPackage, desinstalação system-level do Edge (--force-uninstall), limpeza do OneDriveSetup.exe e whitelist de proteção para WindowsStore, WindowsTerminal, VCLibs e codecs.
• tab_updates.ps1 — Políticas HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate com backup .reg automático em %ProgramData%: ExcludeWUDriversInQualityUpdate, NoAutoRebootWithLoggedOnUsers, defer de 365/30 dias e pausa até 2050 via UX\Settings.
• tab_ferramentas.ps1 — Wrappers de terminal para sfc /scannow, DISM /RestoreHealth, chkdsk /scan, reset completo de pilha TCP/IP/Winsock e fetch oficial de OOSU10.exe, DDU, Autoruns64 e CrystalDiskInfo.
• tab_info.ps1 — Leitura de hardware e segurança via CIM/WMI e Registry: CPU, GPU, RAM, saúde de bateria (DesignedCapacity vs FullChargedCapacity), TPM 2.0 (3-step failsafe), Secure Boot e VT-x/AMD-V.

Matriz de Risco (Semáforo)

• Branco (Normal): Limpeza e ajustes 100% reversíveis sem impacto colateral.
• Amarelo (Se necessário): Desativa recursos nativos (hibernação, indexação, telemetria, updates de driver).
• Laranja (PC vs Notebook): Desliga economia de energia de rede / C-States (ótimo em desktop, drena bateria e esquenta em laptop).
• Vermelho (Alto Impacto): Mexe em scheduler de GPU (HAGS), compositor (MPO), pilha TCP (Nagle), IFEO e agrupamento de svchost.
• Híbrido (Laranja + Vermelho): Duplo impacto (ex.: Game DVR e BitLocker).

Execução

1. Abra um terminal PowerShell (Admin).
2. Deixe a chave jv_auth.key válida em Downloads, Desktop, OneDrive ou raiz de drive removível.
3. Dispare o loader direto da branch main (com anti-cache):
powershell
irm "https://raw.githubusercontent.com/Jvitorm549t/JV-Optimizer/refs/heads/main/run.ps1?t=$(Get-Random)" | iex
Use o código com cuidado.
