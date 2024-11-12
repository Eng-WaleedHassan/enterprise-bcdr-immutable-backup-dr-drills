# Business Continuity Plan (BCP) — RTO/RPO Classification

- **RPO (Recovery Point Objective)**: Maximum acceptable data loss measured in time.
- **RTO (Recovery Time Objective)**: Maximum acceptable downtime before business impact escalates.

All Tier-0 and Tier-1 backups follow the **3-2-1-1-0 Rule**:
- **3** copies of data
- **2** different media types (NVMe/SAN + NAS/Object)
- **1** offsite copy (DR site or Azure Recovery Services Vault)
- **1** immutable / air-gapped copy to survive ransomware
- **0** unverified backups (monthly automated restore drill)
