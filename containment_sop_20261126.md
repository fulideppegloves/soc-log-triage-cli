# Incident Containment & Hardening SOP — Web + SSH Compromise
1. **Contain (隔离止损):** Block confirmed malicious source IPs at the host/perimeter firewall and revoke compromised credentials (`admin` / exposed API keys in `.env` or `.bak`).
2. **Eradicate (清除隐患):** Remove unauthorized backup files (`*.bak`, `*.zip`) from web-accessible directories and verify no unknown SSH keys or backdoor processes exist.
3. **Hardening (长效加固):** Enforce SSH key-based authentication (`PasswordAuthentication no`), disable direct `root` SSH login, parameterize SQL queries, and add automated log alerts for `HTTP 200` on sensitive paths.
