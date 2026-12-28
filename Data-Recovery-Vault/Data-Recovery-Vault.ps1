<#
.SYNOPSIS
    Creates a standardized Data Recovery Vault (DR Vault) directory structure with a README.
.DESCRIPTION
    This script automates the provisioning of an offline/cloud-ready Data Recovery Vault
    folder hierarchy designed for IT infrastructure disaster recovery documentation,
    configuration exports, remediation scripts, and encrypted secret containers.

    It safely validates target paths against critical Windows system directories,
    supports -WhatIf and -Confirm simulations via SupportsShouldProcess, optionally
    places .gitkeep files inside subfolders for Git tracking of empty directories,
    and generates a comprehensive README.md guide inside the vault root.
.PARAMETER TargetPath
    The parent directory path where the Data Recovery Vault root folder will be created.
.PARAMETER VaultName
    Optional custom name for the root vault folder. Defaults to 'DR Vault'.
.PARAMETER IncludeGitKeep
    When specified, creates a '.gitkeep' placeholder file in each vault subfolder so the
    empty directory structure can be committed and cloned via Git.
.PARAMETER Force
    Overwrites an existing README.md inside the target vault folder.
.PARAMETER Help
    Displays detailed script documentation, parameters, and usage examples.
.EXAMPLE
    .\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups"
    Creates 'D:\Backups\DR Vault' with all 7 standard subfolders and a README.md.
.EXAMPLE
    .\Data-Recovery-Vault.ps1 -TargetPath "C:\Projects\Recovery" -VaultName "Company-DR-Vault" -IncludeGitKeep
    Creates a custom-named vault with .gitkeep placeholders for Git repository tracking.
.EXAMPLE
    .\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups" -WhatIf
    Simulates vault creation without making any filesystem changes.
.EXAMPLE
    .\Data-Recovery-Vault.ps1 -Help
    Displays the console help manual.
.NOTES
    Author: Roman Pindela
    Email: roman.pindela@gmail.com
    GitHub: https://github.com/romanpindela
    Version: 1.0.0
    Last Modified: 2026-12-28
    License: MIT
#>

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param (
    [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$TargetPath,

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$VaultName = 'DR Vault',

    [Parameter(Mandatory = $false)]
    [switch]$IncludeGitKeep,

    [Parameter(Mandatory = $false)]
    [switch]$Force,

    [Parameter(Mandatory = $false)]
    [Alias('h')]
    [switch]$Help
)

begin {
    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'

    function Show-ScriptHelp {
    [CmdletBinding()]
    param ()

    Write-Host '=====================================================================' -ForegroundColor Cyan
    Write-Host '             DATA RECOVERY VAULT - STRUCTURE GENERATOR' -ForegroundColor Cyan
    Write-Host '=====================================================================' -ForegroundColor Cyan
    Write-Host 'Version : 1.0.0' -ForegroundColor Yellow
    Write-Host 'Author  : Roman Pindela (roman.pindela@gmail.com)' -ForegroundColor Yellow
    Write-Host 'GitHub  : https://github.com/romanpindela' -ForegroundColor Yellow
    Write-Host '---------------------------------------------------------------------'
    Write-Host 'DESCRIPTION:'
    Write-Host '  Creates a standardized Data Recovery Vault (DR Vault) folder tree'
    Write-Host '  with an operational README.md inside the specified parent directory.'
    Write-Host ''
    Write-Host 'FOLDERS CREATED:'
    Write-Host '  _Start Here             Runbook, ISP/vendor contacts, inventory'
    Write-Host '  Backups                 Config exports and critical data archives'
    Write-Host '  Network and Security    Firewalls, routers, VPN, DNS configs'
    Write-Host '  Scripts and Installers  Remediation scripts and offline installers'
    Write-Host '  Secrets and Keys        Encrypted container ONLY (KeePass/VeraCrypt/7z)'
    Write-Host '  Servers and Cloud       AD, GPO, Hyper-V, M365, Entra, DBs, ERP'
    Write-Host '  Archive                 Older snapshots after major changes'
    Write-Host ''
    Write-Host 'USAGE EXAMPLES:'
    Write-Host '  Create default DR Vault:'
    Write-Host '  .\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups"'
    Write-Host ''
    Write-Host '  Create custom-named vault with .gitkeep files:'
    Write-Host '  .\Data-Recovery-Vault.ps1 -TargetPath "C:\Temp" -VaultName "My-DR-Vault" -IncludeGitKeep'
    Write-Host ''
    Write-Host '  Simulate creation (WhatIf):'
    Write-Host '  .\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups" -WhatIf'
    Write-Host ''
    Write-Host '  Display this help menu:'
    Write-Host '  .\Data-Recovery-Vault.ps1 -Help'
    Write-Host '=====================================================================' -ForegroundColor Cyan
}

function Get-VaultFolderDefinition {
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param ()

    return @(
        [PSCustomObject]@{
            Name        = '_Start Here'
            Description = 'Recovery runbook (restore order), ISP/vendor contacts, asset inventory'
        }
        [PSCustomObject]@{
            Name        = 'Backups'
            Description = 'Configuration exports and critical data archives'
        }
        [PSCustomObject]@{
            Name        = 'Network and Security'
            Description = 'Firewall, router, switch, VPN, and DNS configurations'
        }
        [PSCustomObject]@{
            Name        = 'Scripts and Installers'
            Description = 'Remediation scripts and essential offline installers'
        }
        [PSCustomObject]@{
            Name        = 'Secrets and Keys'
            Description = 'Encrypted container ONLY (KeePass / VeraCrypt / 7z AES-256)'
        }
        [PSCustomObject]@{
            Name        = 'Servers and Cloud'
            Description = 'AD, GPO, Hyper-V, M365, Entra ID, databases, ERP'
        }
        [PSCustomObject]@{
            Name        = 'Archive'
            Description = 'Older versions preserved after major infrastructure changes'
        }
    )
}

function Get-VaultReadmeContent {
    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$RootName,

        [Parameter(Mandatory = $true)]
        [PSCustomObject[]]$Folders
    )

    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("# $RootName")
    $lines.Add('')
    $lines.Add('Centralized **Data Recovery Vault** structure for disaster recovery planning, offline restoration assets, and critical infrastructure documentation.')
    $lines.Add('')
    $lines.Add('## Directory Structure')
    $lines.Add('')
    $lines.Add('```text')
    $lines.Add("$RootName/")

    for ($i = 0; $i -lt $Folders.Count; $i++) {
        $folder = $Folders[$i]
        $prefix = if ($i -eq ($Folders.Count - 1)) { '└── ' } else { '├── ' }
        $paddedName = ("$($folder.Name)/").PadRight(26)
        $lines.Add("$prefix$paddedName# $($folder.Description)")
    }

    $lines.Add('```')
    $lines.Add('')
    $lines.Add('## Folder Guidelines')
    $lines.Add('')
    $lines.Add('| Folder | Purpose |')
    $lines.Add('| :--- | :--- |')

    foreach ($folder in $Folders) {
        $lines.Add("| ``$($folder.Name)/`` | $($folder.Description) |")
    }

    $lines.Add('')
    $lines.Add('## Security Notice')
    $lines.Add('')
    $lines.Add('> **CRITICAL:** Never store plaintext passwords, API keys, private certificates, or recovery codes inside this vault.')
    $lines.Add('> Place sensitive credentials exclusively inside an encrypted container (`KeePass .kdbx`, `VeraCrypt` volume, or `7z AES-256` archive with a strong passphrase) under `Secrets and Keys/`.')
    $lines.Add('')
    $lines.Add('## Maintenance Checklist')
    $lines.Add('')
    $lines.Add('- [ ] Keep the recovery runbook and restore order current in `_Start Here/`.')
    $lines.Add('- [ ] Verify ISP, hosting, and vendor emergency contacts quarterly.')
    $lines.Add('- [ ] Move superseded configuration snapshots into `Archive/` after major changes.')
    $lines.Add('- [ ] Test backup integrity and container decryption periodically on an isolated host.')
    $lines.Add('- [ ] Maintain an offline copy (encrypted USB/external drive) following the 3-2-1 backup rule.')

    return ($lines -join [Environment]::NewLine) + [Environment]::NewLine
}

function Test-IsUnsafePath {
    [CmdletBinding()]
    [OutputType([bool])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$CandidatePath
    )

    $normalized = [System.IO.Path]::GetFullPath($CandidatePath).TrimEnd('\')
    $driveRoot = [System.IO.Path]::GetPathRoot($normalized).TrimEnd('\')
    $systemRoot = [System.IO.Path]::GetFullPath($env:SystemRoot).TrimEnd('\')
    $programFiles = [System.IO.Path]::GetFullPath($env:ProgramFiles).TrimEnd('\')

    $blockedPaths = @($driveRoot, $systemRoot, (Join-Path -Path $systemRoot -ChildPath 'System32'), $programFiles)
    if (${env:ProgramFiles(x86)}) {
        $blockedPaths += [System.IO.Path]::GetFullPath(${env:ProgramFiles(x86)}).TrimEnd('\')
    }

    return ($blockedPaths -contains $normalized)
}

function Test-ValidVaultName {
    [CmdletBinding()]
    [OutputType([bool])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    if ([string]::IsNullOrWhiteSpace($Name) -or $Name -in @('.', '..')) {
        return $false
    }

    $invalidChars = [System.IO.Path]::GetInvalidFileNameChars()
    return ($Name.IndexOfAny($invalidChars) -lt 0)
}

    if ($Help -or ($PSBoundParameters.Count -eq 0)) {
        Show-ScriptHelp
        exit 0
    }

    if ([string]::IsNullOrWhiteSpace($TargetPath)) {
        Show-ScriptHelp
        exit 0
    }

    if (-not (Test-ValidVaultName -Name $VaultName)) {
        throw "Invalid -VaultName '$VaultName'. Avoid path separators and invalid filename characters."
    }

    $folderDefinitions = Get-VaultFolderDefinition
    $results = [System.Collections.Generic.List[PSCustomObject]]::new()
}

process {
    try {
        $sanitizedTarget = $TargetPath.Trim()
        if (Test-IsUnsafePath -CandidatePath $sanitizedTarget) {
            throw "CRITICAL: Target path '$sanitizedTarget' points to a protected system directory."
        }

        if (-not (Test-Path -Path $sanitizedTarget -PathType Container)) {
            if ($PSCmdlet.ShouldProcess($sanitizedTarget, 'Create parent target directory')) {
                New-Item -Path $sanitizedTarget -ItemType Directory -Force | Out-Null
                Write-Host "[+] Created parent directory: $sanitizedTarget" -ForegroundColor Green
            }
        }

        $vaultRoot = Join-Path -Path $sanitizedTarget -ChildPath $VaultName
        Write-Host "`n[*] Provisioning Data Recovery Vault at: $vaultRoot" -ForegroundColor Cyan

        if (-not (Test-Path -Path $vaultRoot -PathType Container)) {
            if ($PSCmdlet.ShouldProcess($vaultRoot, 'Create DR Vault root directory')) {
                New-Item -Path $vaultRoot -ItemType Directory -Force | Out-Null
                Write-Host "[+] Created root folder: $vaultRoot" -ForegroundColor Green
                $results.Add([PSCustomObject]@{
                    ItemType = 'Directory'
                    Path     = $vaultRoot
                    Action   = 'Created'
                })
            }
        }
        else {
            Write-Host "[=] Root folder already exists: $vaultRoot" -ForegroundColor Yellow
            $results.Add([PSCustomObject]@{
                ItemType = 'Directory'
                Path     = $vaultRoot
                Action   = 'Exists'
            })
        }

        foreach ($folder in $folderDefinitions) {
            $subfolderPath = Join-Path -Path $vaultRoot -ChildPath $folder.Name

            if (-not (Test-Path -Path $subfolderPath -PathType Container)) {
                if ($PSCmdlet.ShouldProcess($subfolderPath, "Create vault folder '$($folder.Name)'")) {
                    New-Item -Path $subfolderPath -ItemType Directory -Force | Out-Null
                    Write-Host "  [+] Created: $($folder.Name)/" -ForegroundColor Green
                    $results.Add([PSCustomObject]@{
                        ItemType = 'Directory'
                        Path     = $subfolderPath
                        Action   = 'Created'
                    })
                }
            }
            else {
                Write-Host "  [=] Exists : $($folder.Name)/" -ForegroundColor DarkGray
                $results.Add([PSCustomObject]@{
                    ItemType = 'Directory'
                    Path     = $subfolderPath
                    Action   = 'Exists'
                })
            }

            if ($IncludeGitKeep) {
                $gitKeepPath = Join-Path -Path $subfolderPath -ChildPath '.gitkeep'
                if (-not (Test-Path -Path $gitKeepPath -PathType Leaf)) {
                    if ($PSCmdlet.ShouldProcess($gitKeepPath, 'Create .gitkeep placeholder')) {
                        New-Item -Path $gitKeepPath -ItemType File -Force | Out-Null
                        Write-Host "      [+] Added .gitkeep" -ForegroundColor DarkCyan
                        $results.Add([PSCustomObject]@{
                            ItemType = 'File'
                            Path     = $gitKeepPath
                            Action   = 'Created'
                        })
                    }
                }
            }
        }

        $readmePath = Join-Path -Path $vaultRoot -ChildPath 'README.md'
        $readmeExists = Test-Path -Path $readmePath -PathType Leaf

        if ((-not $readmeExists) -or $Force) {
            $readmeContent = Get-VaultReadmeContent -RootName $VaultName -Folders $folderDefinitions
            $actionLabel = if ($readmeExists) { 'Overwrite README.md' } else { 'Create README.md' }

            if ($PSCmdlet.ShouldProcess($readmePath, $actionLabel)) {
                [System.IO.File]::WriteAllText($readmePath, $readmeContent, [System.Text.UTF8Encoding]::new($false))
                $statusText = if ($readmeExists) { 'Overwritten' } else { 'Created' }
                Write-Host "  [+] README.md ($statusText): $readmePath" -ForegroundColor Green
                $results.Add([PSCustomObject]@{
                    ItemType = 'File'
                    Path     = $readmePath
                    Action   = $statusText
                })
            }
        }
        else {
            Write-Host '  [=] README.md already exists (use -Force to overwrite).' -ForegroundColor Yellow
            $results.Add([PSCustomObject]@{
                ItemType = 'File'
                Path     = $readmePath
                Action   = 'Skipped'
            })
        }
    }
    catch {
        Write-Error "Failed to provision Data Recovery Vault: $_"
        throw
    }
}

end {
    if ($results.Count -gt 0) {
        Write-Host "`n[+] Data Recovery Vault provisioning completed." -ForegroundColor Green
        Write-Output $results
    }
}
