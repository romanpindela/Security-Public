# DATA RECOVERY VAULT

Centralized **Incident-Ready Data Recovery Vault (v2)** organized strictly in disaster recovery order (`00` -> `07`, with `99_Archive` pinned at the bottom).

## Directory Structure

```text
DATA RECOVERY VAULT/
├── 00_START_HERE/              # Step-by-step runbook, emergency contacts, network map, RTO/RPO matrix
├── 01_Secrets_and_Keys/        # Encrypted container ONLY (KeePass .kdbx / VeraCrypt / 7z AES-256)
├── 02_Network_and_Security/    # Firewall, router, switch, VPN, DNS configs and public certificates
├── 03_Identity_and_Core/       # AD, GPO, DNS/DHCP, Entra ID, M365, Conditional Access
├── 04_Servers_and_Apps/        # Hyper-V/VMware, databases, ERP, file servers, application exports
├── 05_Licenses_and_Vendors/    # License keys, invoices, SLA agreements, vendor and ISP support
├── 06_Tools_and_Installers/    # Offline installers, remediation scripts, ISO/WinPE images
├── 07_Verification_and_Tests/  # Restore test logs, SHA256 checksums, quarterly checklist
└── 99_Archive/                 # Superseded versions after major changes (YYYY-MM-DD_description/)
```

## Folder Guidelines

| Folder | Purpose |
| :--- | :--- |
| `00_START_HERE/` | Step-by-step runbook, emergency contacts, network map, RTO/RPO matrix |
| `01_Secrets_and_Keys/` | Encrypted container ONLY (KeePass .kdbx / VeraCrypt / 7z AES-256) |
| `02_Network_and_Security/` | Firewall, router, switch, VPN, DNS configs and public certificates |
| `03_Identity_and_Core/` | AD, GPO, DNS/DHCP, Entra ID, M365, Conditional Access |
| `04_Servers_and_Apps/` | Hyper-V/VMware, databases, ERP, file servers, application exports |
| `05_Licenses_and_Vendors/` | License keys, invoices, SLA agreements, vendor and ISP support |
| `06_Tools_and_Installers/` | Offline installers, remediation scripts, ISO/WinPE images |
| `07_Verification_and_Tests/` | Restore test logs, SHA256 checksums, quarterly checklist |
| `99_Archive/` | Superseded versions after major changes (YYYY-MM-DD_description/) |

## Security Notice

> **CRITICAL:** Never store plaintext passwords, API keys, private certificates, or recovery codes inside this vault.
> Place sensitive credentials exclusively inside an encrypted container (`KeePass .kdbx`, `VeraCrypt` volume, or `7z AES-256` archive with a strong passphrase) under `01_Secrets_and_Keys/`.

## Naming & Versioning Conventions

- **Exports & configs:** `YYYY-MM-DD_<system>_<type>.<ext>` (e.g., `2026-12-28_fw01_config.conf`)
- **Archived snapshots:** `99_Archive/YYYY-MM-DD_<change-summary>/`
- **Change log:** Track every major update and restore test in `00_START_HERE/CHANGELOG.md`.

## Maintenance Checklist

- [ ] Keep the step-by-step runbook and RTO/RPO matrix current in `00_START_HERE/`.
- [ ] Verify ISP, cloud, and vendor emergency contacts quarterly (`05_Licenses_and_Vendors/`).
- [ ] Record SHA256 checksums and restore test results in `07_Verification_and_Tests/`.
- [ ] Move superseded configuration snapshots into `99_Archive/YYYY-MM-DD_description/` after major changes.
- [ ] Maintain an offline encrypted copy following the **3-2-1** backup rule.
