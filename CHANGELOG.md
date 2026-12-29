# 0.8.1 (Dec 29, 2026)
* Fixed the requests chart drawing misleading lines for 4xx and 5xx responses: minutes with no such responses are now reported as `0` instead of having no data.
* Upgraded Terraform providers.
* Use `aws_tags` instead of `tags`.

# 0.8.0 (Dec 15, 2026)
* Upgraded the default SSL policy to `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09`, which adds post-quantum key exchange. Supported protocols and ciphers are unchanged; the listener is updated in place on the next apply.
* Added `var.ssl_policy` to choose a different SSL policy. A warning is emitted if the policy lacks post-quantum key exchange or allows older protocols or ciphers.

# 0.7.1 (Jun 01, 2026)
* Added `var.manual_dns` to skip creating the subdomain alias record when the DNS record is managed manually (e.g. for unsupported routing policies like geolocation).

# 0.7.0 (Mar 21, 2026)
* Added optional `notification` connection to enable critical monitoring.

# 0.6.2 (Jan 21, 2026)
* Added `var.deregistration_delay` to configure allowance time for in-flight requests to complete before shutting down.

# 0.6.1 (Oct 02, 2025)
* Added an optional global accelerator to improve performance and availability for global applications.
* Fixed an "invalid attribute" warning in logs bucket configuration.

# 0.6.0 (Aug 11, 2025)
* Upgraded Load Balancer'sSSL policy to `ELBSecurityPolicy-TLS13-1-2-Res-2021-06`.

# 0.5.12 (Apr 06, 2025)
* Set load balancer to internal when not publicly accessible.

# 0.5.11 (Apr 06, 2025)
* Emit `private_urls` instead of `public_urls` from outputs when not publicly accessible.

# 0.5.10 (Apr 06, 2025)
* Added support for private load balancer via `var.is_publicly_accessible`.

# 0.5.8 (Apr 03, 2025)
* Added support for optional IP whitelist (`var.ip_whitelist`).

# 0.5.7 (Mar 31, 2025)
* Use SSL certificate from connected subdomain if it created one.

# 0.5.6 (Aug 27, 2024)
* Added load balancer name to metrics chart names.

# 0.5.5 (Apr 29, 2024)
* Added `idle_timeout` variable.

# 0.5.4 (Apr 03, 2024)
* Added vars for `desync_mitigation_mode` and `drop_invalid_header_fields`.

# 0.5.3 (Mar 19, 2024)
* Upgrade terraform providers and locked with `.terraform.lock.hcl`.

# 0.5.2 (Feb 06, 2024)
* Added initial metrics.

# 0.5.1 (Nov 30, 2023)
* Added support for sticky sessions.

# 0.5.0 (Aug 07, 2023)
* Create `README.md` with guidance and documentation.
