<div align="center">

# ⚡ JV Optimizer `DEV9`

**Modular Post-Install, Debloat & Low-Level System Tweaker para Windows 10/11**

![PowerShell](https://shields.io)
![UI](https://shields.io)
![Arquitetura](https://shields.io)
![Status](https://shields.io)

*Carregamento dinâmico via `Invoke-RestMethod` com anti-cache (`?t=Random`), sem necessidade de compilar `.exe`.*

</div>

---

## 🚀 Execução Rápida

1. Abra o **PowerShell como Administrador**.
2. Certifique-se de que sua chave `jv_auth.key` válida esteja em `Downloads`, `Desktop`, `OneDrive` ou na raiz de um pendrive.
3. Rode o loader direto da branch `main`:

```powershell
irm "https://githubusercontent.com" | iex
```

---

## 🧩 Arquitetura Modular (`10 Abas`)

| Módulo | Aba | Responsabilidade Técnica |
| :--- | :--- | :--- |
| `run.ps1` | **Core** | Engine principal, UI WPF *borderless*, motor `Apply`/`Undo`, *Read-Only Mode* sem UAC, anti-cache e hash SHA-256 (`jv_auth.key`). |
| `tab_auto.ps1` | **Auto** | Perfis de auto-marcação (*Safe*, *Balanced*, *Gamer*, *Laptop*) com detecção via `Win32_Battery`. |
| `tab_otimizar.ps1` | **Otimizar** | Limpeza (`%TEMP%`/`Prefetch`/`SoftwareDistribution`), `fsutil` (`ReTrim`), corte de telemetria (`DiagTrack`), Copilot/Recall, *Reserved Storage*, `WPBT` e serviços. |
| `tab_desempenho.ps1` | **Desempenho** | Hub unificado de FPS/latência: DNS (`1.1.1.1`/`8.8.8.8`), `HAGS`, `MPO Off`, `Game DVR Off`, `TCPNoDelay` (*Nagle*), `SvcHost` dinâmico (`>= 8 GB`), IFEO e GPU dedicada para emuladores. |
| `tab_energia.ps1` | **Energia** | Wrapper de `powercfg` para planos ocultos (*Ultimate Performance*), importação `.pow`, planos OEM e controle de *C-States*. |
| `tab_personalizar.ps1` | **Personalizar** | Tweaks de `HKCU`: `VisualFXSetting` (preservando `FontSmoothing=2`), *Dark Mode*, menu clássico Win11, mira 1:1 (`MouseSpeed=0`), `FolderType=NotSpecified` e `TaskbarEndTask=1`. |
| `tab_apps.ps1` | **Apps** | Frontend unificado **WinGet + Chocolatey** (com *auto-bootstrap*), fila silenciosa e filtro de instalados via `Uninstall` registry keys. |
| `tab_bloat.ps1` | **Bloat** | Remoção via `Remove-AppxPackage` / `ProvisionedPackage`, Edge `--force-uninstall`, `OneDriveSetup.exe` e *whitelist* (`Store`, `Terminal`, `VCLibs`, codecs). |
| `tab_updates.ps1` | **Atualizações** | Políticas `HKLM\...\WindowsUpdate` com backup `.reg` automático: bloqueio de drivers via WU, `NoAutoReboot`, *defer* 365/30 dias e pausa até 2050. |
| `tab_ferramentas.ps1` | **Ferramentas** | Wrappers de `sfc`, `DISM`, `chkdsk`, reset TCP/IP/Winsock e *fetch* oficial de `OOSU10.exe`, `DDU`, `Autoruns64` e `CrystalDiskInfo`. |
| `tab_info.ps1` | **Info** | Telemetria local via CIM/WMI e Registry: CPU, GPU, RAM, desgaste de bateria, *TPM 2.0* (3-step failsafe), *Secure Boot* e *VT-x/AMD-V*. |

---

## 🚦 Matriz de Risco (Semáforo)

| Cor | Nível | Critério Técnico |
| :--- | :--- | :--- |
| ⚪ **Branco** | `Normal` | Limpeza e ajustes 100% reversíveis sem impacto colateral. |
| 🟡 **Amarelo** | `Se necessário` | Desativa recursos nativos (hibernação, indexação, telemetria, updates de driver). |
| 🟠 **Laranja** | `PC vs Notebook` | Desliga economia de energia de rede / *C-States* (ótimo em desktop, drena bateria e esquenta em laptop). |
| 🔴 **Vermelho** | `Alto Impacto` | Altera *scheduler* de GPU (`HAGS`), compositor (`MPO`), pilha TCP (`Nagle`), IFEO e agrupamento de `svchost`. |
| 🟠🔴 **Híbrido** | `Duplo Aviso` | Impacto misto (ex.: *Game DVR* e *BitLocker*). |

---

<details>
<summary><b>🛡️ Safeguards & Failsaves Embutidos (Clique para expandir)</b></summary>
<br>

- **Busca Multi-Pasta da Chave:** Varre automaticamente `Downloads`, `Desktop`, `OneDrive`, `Documents`, `C:\` e unidades removíveis antes de negar acesso.
- **Modo Somente Leitura (Sem Admin):** Se executado sem elevação UAC, bloqueia botões destrutivos para evitar congelamento da thread UI.
- **Proteção de SSD vs HD:** Executa `ReTrim` apenas quando `Get-PhysicalDisk` confirma `MediaType -eq "SSD"`.
- **Safeguard `SvcHost`:** Só aplica agrupamento de processos se a RAM física detectada for `>= 8 GB`.
- **Whitelist Appx:** Impede remoção acidental da `Microsoft Store`, `Windows Terminal`, `App Installer` e extensões de vídeo/imagem.

</details>
