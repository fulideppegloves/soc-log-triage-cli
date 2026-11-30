# SOC L1 Triage Verdict - incident #01
- **Verdict:** True Positive (Compromised Credential + Sensitive Backup Access)
- **Attacker IP:** 203.0.113.45 (3 failed SSH attempts, followed by successful SSH login as admin and HTTP 200 download of /config.php.bak)
- **Benign Baseline:** 10.0.2.15 (internal SSH session as deploy and /healthz probe)
- **Immediate Action:** Block 203.0.113.45 at firewall, rotate admin credentials, and inspect /config.php.bak contents
