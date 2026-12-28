# Data Recovery Vault

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207+-blue?logo=powershell)
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)
![Version](https://img.shields.io/badge/Version-2.0.0-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

Automated PowerShell generator **and** ready-to-clone Git template for an **Incident-Ready Data Recovery Vault (v2)** folder structure organized strictly in disaster recovery order (`00` -> `07`, with `99_Archive` pinned at the bottom).

## Overview

You can use this project in **two ways**:

1. **Run the PowerShell script** (`Data-Recovery-Vault.ps1`) to generate the `DATA RECOVERY VAULT` folder hierarchy, `README.md`, and `00_START_HERE/CHANGELOG.md` inside any target directory (with `-WhatIf` support, path safety guardrails, and optional `.gitkeep` files).
2. **Clone the repository directly** and copy `template/DATA RECOVERY VAULT/`, which already contains all 9 empty folders tracked with `.gitkeep` files, `README.md`, and `00_START_HERE/CHANGELOG.md`.

## Technical Architecture

```mermaid
flowchart TD
    A[Administrator] --> B[Data-Recovery-Vault.ps1]
    B --> C{Validate TargetPath & VaultName}
    C -->|Unsafe / Invalid| D[Throw Guardrail Error]
    C -->|Valid| E[Create Root Data Recovery Vault Folder]
    E --> F[Create 9 Numbered Subfolders]
    F --> G{IncludeGitKeep?}
    G -->|Yes| H[Create .gitkeep in Each Subfolder]
    G -->|No| I[Generate README.md & CHANGELOG.md]
    H --> I
    I --> J[Return PSCustomObject Summary]
```

```text
Data-Recovery-Vault/
├── Data-Recovery-Vault.ps1          # Main generator script (UTF-8 with BOM)
├── README.md                        # Project documentation
├── assets/                          # Screenshots, diagrams, and static assets
└── template/
    └── DATA RECOVERY VAULT/         # Ready-to-clone Incident-Ready structure (v2)
        ├── README.md
        ├── 00_START_HERE/
        │   └── CHANGELOG.md
        ├── 01_Secrets_and_Keys/
        ├── 02_Network_and_Security/
        ├── 03_Identity_and_Core/
        ├── 04_Servers_and_Apps/
        ├── 05_Licenses_and_Vendors/
        ├── 06_Tools_and_Installers/
        ├── 07_Verification_and_Tests/
        └── 99_Archive/
```

## Prerequisites

- Windows PowerShell **5.1** or PowerShell **7+**
- Write permissions to the target directory
- If downloaded from the internet, unblock the script before execution:

```powershell
Unblock-File -Path ".\Data-Recovery-Vault.ps1"
```

## Parameters

| Parameter | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `-TargetPath` | `string` | Yes* | — | Parent directory where the vault root folder will be created. |
| `-VaultName` | `string` | No | `DATA RECOVERY VAULT` | Custom name for the root vault directory. |
| `-IncludeGitKeep` | `switch` | No | `false` | Creates `.gitkeep` inside each subfolder so empty folders stay tracked in Git. |
| `-Force` | `switch` | No | `false` | Overwrites existing `README.md` and `00_START_HERE\CHANGELOG.md`. |
| `-WhatIf` | `switch` | No | `false` | Simulates execution without modifying the filesystem. |
| `-Confirm` | `switch` | No | `false` | Prompts for confirmation before creating or overwriting items. |
| `-Help` (`-h`) | `switch` | No | `false` | Displays the console help screen and exits cleanly. |

*\*Running the script with no parameters automatically displays the help menu and exits with code `0`.*

## Usage Examples

### 1. Create the default Incident-Ready `DATA RECOVERY VAULT`

```powershell
.\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups"
```

### 2. Create a custom-named vault ready for Git tracking

```powershell
.\Data-Recovery-Vault.ps1 -TargetPath "C:\Projects\Recovery" -VaultName "Company-DR-Vault" -IncludeGitKeep
```

### 3. Simulate execution (`-WhatIf`)

```powershell
.\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups" -WhatIf
```

### 4. Overwrite existing `README.md` and `CHANGELOG.md`

```powershell
.\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups" -Force
```

### 5. Clone the ready-to-use empty template

```powershell
git clone git@github.com:romanpindela/Security-Public.git
Copy-Item -Path ".\Security-Public\Data-Recovery-Vault\template\DATA RECOVERY VAULT" -Destination "D:\Backups\DATA RECOVERY VAULT" -Recurse
```

## Assets

Static assets (diagrams, screenshots) can be stored in `./assets/`.

## Troubleshooting

- **Protected system path error:** The script blocks execution directly against drive roots (e.g., `C:\`), `Windows`, `System32`, and `Program Files`. Choose a dedicated data or backup path.
- **Invalid `-VaultName`:** Avoid characters disallowed by Windows filenames (`\ / : * ? " < > |`).

## Changelog

### v2.0.0 (2026-12-28)
- Upgraded to the **Incident-Ready** numbered structure (`00_START_HERE` through `07_Verification_and_Tests`, plus `99_Archive`).
- Removed overlapping `Backups/` folder so every layer keeps a single source of truth.
- Added dedicated folders for `03_Identity_and_Core/`, `05_Licenses_and_Vendors/`, and `07_Verification_and_Tests/`.
- Added automated `00_START_HERE/CHANGELOG.md` generation and file naming conventions (`YYYY-MM-DD_<system>_<type>.<ext>`).

### v1.0.0 (2026-12-28)
- Initial release of `Data-Recovery-Vault.ps1` and `template/DR Vault/`.

## Author

- **Roman Pindela**
- Email: roman.pindela@gmail.com
- GitHub: [https://github.com/romanpindela](https://github.com/romanpindela)
