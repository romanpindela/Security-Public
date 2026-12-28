# DR Vault

Centralized **Data Recovery Vault** structure for disaster recovery planning, offline restoration assets, and critical infrastructure documentation.

## Directory Structure

```text
DR Vault/
├── _Start Here/              # Recovery runbook (restore order), ISP/vendor contacts, asset inventory
├── Backups/                  # Configuration exports and critical data archives
├── Network and Security/     # Firewall, router, switch, VPN, and DNS configurations
├── Scripts and Installers/   # Remediation scripts and essential offline installers
├── Secrets and Keys/         # Encrypted container ONLY (KeePass / VeraCrypt / 7z AES-256)
├── Servers and Cloud/        # AD, GPO, Hyper-V, M365, Entra ID, databases, ERP
└── Archive/                  # Older versions preserved after major infrastructure changes
```

## Folder Guidelines

| Folder | Purpose |
| :--- | :--- |
| `_Start Here/` | Recovery runbook (restore order), ISP/vendor contacts, asset inventory |
| `Backups/` | Configuration exports and critical data archives |
| `Network and Security/` | Firewall, router, switch, VPN, and DNS configurations |
| `Scripts and Installers/` | Remediation scripts and essential offline installers |
| `Secrets and Keys/` | Encrypted container ONLY (KeePass / VeraCrypt / 7z AES-256) |
| `Servers and Cloud/` | AD, GPO, Hyper-V, M365, Entra ID, databases, ERP |
| `Archive/` | Older versions preserved after major infrastructure changes |

## Security Notice

> **CRITICAL:** Never store plaintext passwords, API keys, private certificates, or recovery codes inside this vault.
> Place sensitive credentials exclusively inside an encrypted container (`KeePass .kdbx`, `VeraCrypt` volume, or `7z AES-256` archive with a strong passphrase) under `Secrets and Keys/`.

## Maintenance Checklist

- [ ] Keep the recovery runbook and restore order current in `_Start Here/`.
- [ ] Verify ISP, hosting, and vendor emergency contacts quarterly.
- [ ] Move superseded configuration snapshots into `Archive/` after major changes.
- [ ] Test backup integrity and container decryption periodically on an isolated host.
- [ ] Maintain an offline copy (encrypted USB/external drive) following the 3-2-1 backup rule.
