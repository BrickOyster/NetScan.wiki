# Configuration

This page explains how to configure API keys and environment variables for NetScan.

---

## Environment File

Copy the example file and fill in your keys:

```bash
cp .env_ex .env
```

The `.env` file is loaded automatically by `runfetch.py` via `python-dotenv`. Never commit `.env` — it is listed in `.gitignore`.

---

## Key Format

Each entry in `.env` follows this format:

```dotenv
SERVICE = "key::rate_limit"
```

For services that require both an API key and a secret (Censys):

```dotenv
CENSYS = "api_key||secret::rate_limit"
```

---

## Available Services

| Env Variable | Provider | Key type | Notes |
| --- | --- | --- | --- |
| `VIRUSTOTAL` | VirusTotal | `key` | Free tier: 500 req/day, 4 req/min (we use 2 accounts) |
| `ABUSEIPDB` | AbuseIPDB | `key` | Free tier: 1000 checks/day |
| `CENSYS` | Censys | `key\|\|secret` | Disabled by default; see [Vendors](Vendors) |
| `THREATFOX` | ThreatFox | `key` | Free community API |
| `CINSSCORE` | Cinsscore | `local` | No API key needed; list download only |
| `OPENPHIS` | OpenPhish | `local` | No API key needed; list download only |

For list-based services (Cinsscore, OpenPhish) the value `local::10000` signals that no remote API key is needed. The `10000` rate limit placeholder is ignored for these services.

---

## Example .env

```dotenv
VIRUSTOTAL = "your_vt_api_key::500"
CENSYS     = "your_censys_api_key||your_censys_secret::1000"
ABUSEIPDB  = "your_abuseipdb_key::1000"
THREATFOX  = "your_threatfox_key::10000"
CINSSCORE  = "local::10000"
OPENPHIS   = "local::10000"
```

---

## Adding a New Service

1. Add the API key variable to `.env`.
2. Implement `fetch_<abbr>` and `process_<abbr>_report` functions in `vendors.py`.
3. Add entries to the `services`, `fetch_from_service`, and `process_service_report` dicts in `runfetch.py`.
4. If the service uses a text list rather than a per-IP API, follow the Cinsscore/OpenPhish pattern: download at startup, store in memory, return a count from the lookup function.

---

## Rate Limits and Quotas

VirusTotal is the most constrained provider. The default free API allows 500 requests/day and 4 requests/minute. The background `quota_worker` in `runfetch.py` monitors remaining quota and stops all workers when the daily limit is hit.

The 32-second sleep between IPs (`WAITING_TIME = 32`) is sized to keep VirusTotal requests well within the per-minute limit when running 2 workers (default). Increase workers cautiously — each adds approximately 1 request per 32 seconds per IP to the VirusTotal request rate.
