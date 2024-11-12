# Tier-1 Disaster Recovery Activation Runbook

## Strict Recovery Boot Order

Bringing servers up in the wrong order causes authentication storms and failed database mounts. Follow this sequence strictly:

1. **Network & Perimeter**: Verify DR FortiGate IPsec/BGP routing and core VLAN gateways (`10.10.20.1`).
2. **Identity & DNS (Tier 0)**: Confirm DR Domain Controller (`DC03`) is healthy; if Primary DC is lost permanently, seize FSMO roles via `ntdsutil` and perform metadata cleanup.
3. **Storage & Virtualization**: Mount DR SAN LUNs / verify Hyper-V Replica or vSphere Replication recovery points.
4. **Database Tier**: Bring up SQL Server / SQL Server primary instances and verify database integrity (`DBCC CHECKDB`).
5. **Application & ERP Tier**: Boot ERP application servers, IIS/Apache web tiers, and verify user login via pilot account before releasing to all branches.
6. **Communications**: Notify branch managers and update incident ticket with recovery timestamp.
