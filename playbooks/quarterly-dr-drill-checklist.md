# Quarterly Disaster Recovery Drill Checklist
- [ ] Boot restored AD DC + ERP App + SQL VM inside isolated DR sandbox VLAN.
- [ ] Measure actual RTO from ticket open to verified application login.
- [ ] Confirm SHA256 integrity of offsite Azure Recovery Services Vault recovery points.
- [ ] Sign off drill report with IT Unit Lead and update any stale IP/DNS records in runbooks.
