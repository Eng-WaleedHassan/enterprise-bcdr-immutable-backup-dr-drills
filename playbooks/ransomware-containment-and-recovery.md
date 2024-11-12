# Ransomware Containment & Clean-Room Recovery Playbook
1. **Isolate Immediately (First 10 Minutes)**: Disconnect compromised VLANs at the Core Switch/FortiGate; disable VPN tunnels to prevent lateral spread across branches.
2. **Preserve Evidence**: Do NOT wipe encrypted VMs before taking memory/log snapshots for root-cause investigation.
3. **Reset Identity Plane**: Reset `krbtgt` twice (10 hours apart) and revoke all Entra ID refresh tokens once clean Domain Controllers are restored.
4. **Restore from Immutable Tier**: Restore Tier-0 (AD/DNS) and Tier-1 (SQL/ERP) into an isolated staging VLAN, run full Defender/AV scan, then cut back to production.
