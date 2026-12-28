<#
.SYNOPSIS
    Creates an Incident-Ready Data Recovery Vault (DR Vault) directory structure with README and CHANGELOG.
.DESCRIPTION
    This script provisions a numbered, recovery-order-aligned Data Recovery Vault
    (v2 "Incident-Ready" layout) for IT disaster recovery documentation, configuration
    exports, identity/core backups, licensing, offline installers, verification logs,
    and encrypted credential containers.

    It safely validates target paths against critical Windows system directories,
    supports -WhatIf and -Confirm simulations via SupportsShouldProcess, optionally
    places .gitkeep files inside subfolders for Git tracking of empty directories,
    and generates both README.md (vault root) and CHANGELOG.md (00_START_HERE).
.PARAMETER TargetPath
    The parent directory path where the Data Recovery Vault root folder will be created.
.PARAMETER VaultName
    Optional custom name for the root vault folder. Defaults to 'Data Recovery Vault'.
.PARAMETER IncludeGitKeep
    When specified, creates a '.gitkeep' placeholder file in each vault subfolder so the
    empty directory structure can be committed and cloned via Git.
.PARAMETER Force
    Overwrites existing README.md and 00_START_HERE\CHANGELOG.md files inside the target vault folder.
.PARAMETER Help
    Displays detailed script documentation, parameters, and usage examples.
.EXAMPLE
    .\Data-Recovery-Vault.ps1 -TargetPath "D:\Backups"
    Creates 'D:\Backups\Data Recovery Vault' with all 9 Incident-Ready subfolders, README.md, and CHANGELOG.md.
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
    Version: 2.0.0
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
    [string]$VaultName = 'Data Recovery Vault',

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
        Write-Host '      DATA RECOVERY VAULT v2 - INCIDENT-READY STRUCTURE GENERATOR' -ForegroundColor Cyan
        Write-Host '=====================================================================' -ForegroundColor Cyan
        Write-Host 'Version : 2.0.0' -ForegroundColor Yellow
        Write-Host 'Author  : Roman Pindela (roman.pindela@gmail.com)' -ForegroundColor Yellow
        Write-Host 'GitHub  : https://github.com/romanpindela' -ForegroundColor Yellow
        Write-Host '---------------------------------------------------------------------'
        Write-Host 'DESCRIPTION:'
        Write-Host '  Creates a numbered, recovery-order-aligned Data Recovery Vault'
        Write-Host '  folder tree with README.md and 00_START_HERE\CHANGELOG.md.'
        Write-Host ''
        Write-Host 'FOLDERS CREATED (RECOVERY ORDER):'
        Write-Host '  00_START_HERE              Runbook, contacts, network map, RTO/RPO'
        Write-Host '  01_Secrets_and_Keys        Encrypted container ONLY (KeePass/VeraCrypt/7z)'
        Write-Host '  02_Network_and_Security    Firewalls, routers, switches, VPN, DNS, certs'
        Write-Host '  03_Identity_and_Core       AD, GPO, DNS/DHCP, Entra ID, M365, CA'
        Write-Host '  04_Servers_and_Apps        Hyper-V/VMware, DBs, ERP, file servers'
        Write-Host '  05_Licenses_and_Vendors    Licenses, invoices, SLA, ISP/vendor support'
        Write-Host '  06_Tools_and_Installers    Offline installers, scripts, ISO/WinPE'
        Write-Host '  07_Verification_and_Tests  Restore logs, SHA256 hashes, checklists'
        Write-Host '  99_Archive                 Older snapshots (YYYY-MM-DD_description/)'
        Write-Host ''
        Write-Host 'USAGE EXAMPLES:'
        Write-Host '  Create default Data Recovery Vault:'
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
                Name        = '00_START_HERE'
                Description = 'Step-by-step runbook, emergency contacts, network map, RTO/RPO matrix'
            }
            [PSCustomObject]@{
                Name        = '01_Secrets_and_Keys'
                Description = 'Encrypted container ONLY (KeePass .kdbx / VeraCrypt / 7z AES-256)'
            }
            [PSCustomObject]@{
                Name        = '02_Network_and_Security'
                Description = 'Firewall, router, switch, VPN, DNS configs and public certificates'
            }
            [PSCustomObject]@{
                Name        = '03_Identity_and_Core'
                Description = 'AD, GPO, DNS/DHCP, Entra ID, M365, Conditional Access'
            }
            [PSCustomObject]@{
                Name        = '04_Servers_and_Apps'
                Description = 'Hyper-V/VMware, databases, ERP, file servers, application exports'
            }
            [PSCustomObject]@{
                Name        = '05_Licenses_and_Vendors'
                Description = 'License keys, invoices, SLA agreements, vendor and ISP support'
            }
            [PSCustomObject]@{
                Name        = '06_Tools_and_Installers'
                Description = 'Offline installers, remediation scripts, ISO/WinPE images'
            }
            [PSCustomObject]@{
                Name        = '07_Verification_and_Tests'
                Description = 'Restore test logs, SHA256 checksums, quarterly checklist'
            }
            [PSCustomObject]@{
                Name        = '99_Archive'
                Description = 'Superseded versions after major changes (YYYY-MM-DD_description/)'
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
        $lines.Add('Centralized **Incident-Ready Data Recovery Vault (v2)** organized strictly in disaster recovery order (`00` -> `07`, with `99_Archive` pinned at the bottom).')
        $lines.Add('')
        $lines.Add('## Directory Structure')
        $lines.Add('')
        $lines.Add('```text')
        $lines.Add("$RootName/")

        for ($i = 0; $i -lt $Folders.Count; $i++) {
            $folder = $Folders[$i]
            $prefix = if ($i -eq ($Folders.Count - 1)) { '└── ' } else { '├── ' }
            $paddedName = ("$($folder.Name)/").PadRight(28)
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
        $lines.Add('> Place sensitive credentials exclusively inside an encrypted container (`KeePass .kdbx`, `VeraCrypt` volume, or `7z AES-256` archive with a strong passphrase) under `01_Secrets_and_Keys/`.')
        $lines.Add('')
        $lines.Add('## Naming & Versioning Conventions')
        $lines.Add('')
        $lines.Add('- **Exports & configs:** `YYYY-MM-DD_<system>_<type>.<ext>` (e.g., `2026-12-28_fw01_config.conf`)')
        $lines.Add('- **Archived snapshots:** `99_Archive/YYYY-MM-DD_<change-summary>/`')
        $lines.Add('- **Change log:** Track every major update and restore test in `00_START_HERE/CHANGELOG.md`.')
        $lines.Add('')
        $lines.Add('## Maintenance Checklist')
        $lines.Add('')
        $lines.Add('- [ ] Keep the step-by-step runbook and RTO/RPO matrix current in `00_START_HERE/`.')
        $lines.Add('- [ ] Verify ISP, cloud, and vendor emergency contacts quarterly (`05_Licenses_and_Vendors/`).')
        $lines.Add('- [ ] Record SHA256 checksums and restore test results in `07_Verification_and_Tests/`.')
        $lines.Add('- [ ] Move superseded configuration snapshots into `99_Archive/YYYY-MM-DD_description/` after major changes.')
        $lines.Add('- [ ] Maintain an offline encrypted copy following the **3-2-1** backup rule.')

        return ($lines -join [Environment]::NewLine) + [Environment]::NewLine
    }

    function Get-VaultChangelogContent {
        [CmdletBinding()]
        [OutputType([string])]
        param (
            [Parameter(Mandatory = $true)]
            [string]$RootName
        )

        $today = Get-Date -Format 'yyyy-MM-dd'
        $lines = @(
            "# $RootName - Change Log"
            ''
            'Record every vault update, configuration export refresh, and disaster recovery restore test below.'
            ''
            '| Date | Author | Scope / Folder | Summary | Verified (SHA256 / Restore Test) |'
            '| :--- | :--- | :--- | :--- | :--- |'
            "| $today | — | All | Initial Incident-Ready DR Vault (v2) created | Pending |"
            ''
        )
        return ($lines -join [Environment]::NewLine)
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
        Write-Host "`n[*] Provisioning Incident-Ready Data Recovery Vault (v2) at: $vaultRoot" -ForegroundColor Cyan

        if (-not (Test-Path -Path $vaultRoot -PathType Container)) {
            if ($PSCmdlet.ShouldProcess($vaultRoot, 'Create Data Recovery Vault root directory')) {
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
                        Write-Host '      [+] Added .gitkeep' -ForegroundColor DarkCyan
                        $results.Add([PSCustomObject]@{
                            ItemType = 'File'
                            Path     = $gitKeepPath
                            Action   = 'Created'
                        })
                    }
                }
            }
        }

        $utf8NoBom = [System.Text.UTF8Encoding]::new($false)

        $readmePath = Join-Path -Path $vaultRoot -ChildPath 'README.md'
        $readmeExists = Test-Path -Path $readmePath -PathType Leaf
        if ((-not $readmeExists) -or $Force) {
            $readmeContent = Get-VaultReadmeContent -RootName $VaultName -Folders $folderDefinitions
            $actionLabel = if ($readmeExists) { 'Overwrite README.md' } else { 'Create README.md' }

            if ($PSCmdlet.ShouldProcess($readmePath, $actionLabel)) {
                [System.IO.File]::WriteAllText($readmePath, $readmeContent, $utf8NoBom)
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

        $changelogPath = Join-Path -Path (Join-Path -Path $vaultRoot -ChildPath '00_START_HERE') -ChildPath 'CHANGELOG.md'
        $changelogExists = Test-Path -Path $changelogPath -PathType Leaf
        if ((-not $changelogExists) -or $Force) {
            $changelogContent = Get-VaultChangelogContent -RootName $VaultName
            $actionLabel = if ($changelogExists) { 'Overwrite CHANGELOG.md' } else { 'Create CHANGELOG.md' }

            if ($PSCmdlet.ShouldProcess($changelogPath, $actionLabel)) {
                [System.IO.File]::WriteAllText($changelogPath, $changelogContent, $utf8NoBom)
                $statusText = if ($changelogExists) { 'Overwritten' } else { 'Created' }
                Write-Host "  [+] 00_START_HERE\CHANGELOG.md ($statusText)" -ForegroundColor Green
                $results.Add([PSCustomObject]@{
                    ItemType = 'File'
                    Path     = $changelogPath
                    Action   = $statusText
                })
            }
        }
        else {
            Write-Host '  [=] 00_START_HERE\CHANGELOG.md already exists (use -Force to overwrite).' -ForegroundColor Yellow
            $results.Add([PSCustomObject]@{
                ItemType = 'File'
                Path     = $changelogPath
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
