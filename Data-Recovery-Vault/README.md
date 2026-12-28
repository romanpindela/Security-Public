# Data Recovery Vault

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207+-blue?logo=powershell)
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)
![Version](https://img.shields.io/badge/Version-1.0.0-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

Automated PowerShell generator **and** ready-to-clone Git template for a standardized **Data Recovery Vault (`DR Vault`)** folder structure designed for disaster recovery planning, infrastructure documentation, offline installers, and encrypted credential containers.

## Overview

You can use this project in **two ways**:

1. **Run the PowerShell script** (`Data-Recovery-Vault.ps1`) to generate the `DR Vault` folder hierarchy and `README.md` inside any target directory (with `-WhatIf` support, path safety guardrails, and optional `.gitkeep` files).
2. **Clone the repository directly** and copy `template/DR Vault/`, which already contains all empty folders tracked with `.gitkeep` files plus the operational `README.md`.

## Technical Architecture

```mermaid
flowchart TD
    A[Administrator] --> B[Data-Recovery-Vault.ps1]
    B --> C{Validate TargetPath & VaultName}
    C -->|Unsafe / Invalid| D[Throw Guardrail Error]
    C -->|Valid| E[Create Root DR Vault Folder]
    E --> F[Create 7 Standard Subfolders]
    F --> G{IncludeGitKeep?}
    G -->|Yes| H[Create .gitkeep in Each Subfolder]
    G -->|No| I[Generate README.md]
    H --> I
    I --> J[Return PSCustomObject Summary]
```

```text
Data-Recovery-Vault/
├── Data-Recovery-Vault.ps1      # Main generator script (UTF-8 with BOM)
├── README.md                    # Project documentation
├── assets/                      # Screenshots, diagrams, and static assets
└── template/
    └── DR Vault/                # Ready-to-clone empty folder structure
        ├── README.md
        ├── _Start Here/
        ├── Backups/
        ├── Network and Security/
        ├── Scripts and Installers/
        ├── Secrets and Keys/
        ├── Servers and Cloud/
        └── Archive/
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
| `-VaultName` | `string` | No | `DR Vault` | Custom name for the root vault directory. |
| `-IncludeGitKeep` | `switch` | No | `false` | Creates `.gitkeep` inside each subfolder so empty folders stay tracked in Git. |
| `-Force` | `switch` | No | `false` | Overwrites an existing `README.md` inside the target vault folder. |
| `-WhatIf` | `switch` | No | `false` | Simulates execution without modifying the filesystem. |
| `-Confirm` | `switch` | No | `false` | Prompts for confirmation before creating or overwriting items. |
| `-Help` (`-h`) | `switch` | No | `false` | Displays the console help screen and exits cleanly. |

*\*Running the script with no parameters automatically displays the help menu and exits with code `0`.*

## Usage Examples

### 1. Create the default `DR Vault` structure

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

### 4. Overwrite an existing vault `README.md`

```powershell
.\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups" -Force
```

### 5. Clone the ready-to-use empty template

```powershell
git clone git@github.com:romanpindela/Security.git
Copy-Item -Path ".\Security\Data-Recovery-Vault\template\DR Vault" -Destination "D:\Backups\DR Vault" -Recurse
```

## Assets

Static assets (diagrams, screenshots) can be stored in `./assets/`.

## Troubleshooting

- **Protected system path error:** The script blocks execution directly against drive roots (e.g., `C:\`), `Windows`, `System32`, and `Program Files`. Choose a dedicated data or backup path.
- **Invalid `-VaultName`:** Avoid characters disallowed by Windows filenames (`\ / : * ? " < > |`).

## Changelog

### v1.0.0 (2026-12-28)
- Initial release of `Data-Recovery-Vault.ps1` with `SupportsShouldProcess`, strict mode, `.gitkeep` option, and automated `README.md` generation.
- Added ready-to-clone `template/DR Vault/` directory hierarchy with `.gitkeep` placeholders.

## Author

- **Roman Pindela**
- Email: roman.pindela@gmail.com
- GitHub: [https://github.com/romanpindela](https://github.com/romanpindela)
