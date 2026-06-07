# Vendors

This page documents each threat intelligence provider integrated in NetScan: the API used, how classification is determined, and notes on coverage and limitations. Implementation lives in `vendors.py`.

---

## VirusTotal

VirusTotal aggregates results from over 70 antivirus engines and website scanners. It allows users to submit files or URLs and returns detection results, file metadata, network activity, and community comments.

### VirusTotal API calls

1. **Trigger rescan**

   ```text
   POST https://www.virustotal.com/api/v3/ip_addresses/{IP}/analyse
   ```

   Returns an `analysis_id`.

2. **Retrieve results** (polled until `status == completed`)

   ```text
   GET https://www.virustotal.com/api/v3/analyses/{analysis_id}
   ```

### VirusTotal Classification

The response contains `attributes.stats` with counts per verdict category (`malicious`, `suspicious`, `harmless`, `undetected`). For aggregate analysis the sum of `malicious + suspicious` is used as the positive signal.

All individual engine results from `attributes.results` are also stored in the output CSV.

### Rate limiting

VirusTotal enforces hourly and daily quotas. A background worker checks remaining quota every ~17 minutes and cancels all tasks when the daily limit is reached. Between requests the worker sleeps 32 seconds (`WAITING_TIME`). On `Too Many Requests` the worker backs off for 64 seconds; on `QuotaExceededError` it backs off for 128 seconds.

---

## AbuseIPDB

AbuseIPDB is a community-driven database of IP addresses reported for abuse, spam, hacking attempts, and DDoS. Reports within a configurable age window are considered.

### AbuseIPDB API call

```text
GET https://api.abuseipdb.com/api/v2/check
    ?ipAddress={IP}&maxAgeInDays=30
```

### AbuseIPDB Classification

The response field `abuseConfidenceScore` (0–100) is compared against two thresholds:

| Score | Classification |
| --- | --- |
| > 25 | malicious |
| > 15 | suspicious |
| <= 15 | harmless |

Thresholds are defined by `MALICIOUS_CONFIDENSE_THRESHOLD = 0.25` and `SUSPICIOUS_CONFIDENSE_THRESHOLD = 0.15` in `vendors.py`.

---

## Censys

Censys continuously scans the entire public IPv4 address space and collects data on devices, certificates, and services. It provides per-host labels including `c2` for known command-and-control infrastructure.

### Censys API call

```text
GET https://api.platform.censys.io/v3/global/asset/host/{IP}
```

Requires a Bearer token from the Censys API (`CENSYS` env var stores `key||secret`).

### Censys Classification

The response is inspected for `c2` labels in two locations:

1. `result.resource.labels[]` — host-level labels
2. `result.services[].labels[]` — service-level labels

Any `c2` label found at either level → malicious. No `c2` label → harmless.

### Censys Notes

Censys is configured but commented out in the default `runfetch.py` service list. To enable it, uncomment the relevant import and add `"CENSYS": "cs"` to the `services` dict.

---

## ThreatFox

ThreatFox is a free community platform from abuse.ch for sharing indicators of compromise (IOCs) related to malware. It covers botnet C2 servers, malware delivery infrastructure, and phishing. IOCs older than 6 months are expired from the API but remain searchable in the web interface.

### ThreatFox API call

```text
POST https://threatfox-api.abuse.ch/api/v1/
Body: { "query": "search_ioc", "search_term": "{IP}", "exact_match": "true" }
```

### ThreatFox Classification

| `query_status` | Classification |
| --- | --- |
| `no_result` | harmless |
| anything else | malicious |

---

## Cinsscore

CINS (Collective Intelligence Network Security) collects attack data from a global network of Sentinel IPS devices and other trusted sources. The CINS Army List is a public text file updated continuously, intended for use in firewalls and IDS/IPS systems.

### Cinsscore Data source

```text
GET https://cinsscore.com/list/ci-badguys.txt
```

The full list is downloaded once at process startup and stored in memory. All IPs are checked against this in-memory list with no additional API calls.

### Cinsscore Classification

| IP found in list | Classification |
| --- | --- |
| Yes | malicious |
| No | harmless |

---

## OpenPhish

OpenPhish processes URLs daily to identify active phishing pages. The community feed is a plain-text list of phishing URLs updated every 12 hours.

### OpenPhish Data source

```text
GET https://raw.githubusercontent.com/openphish/public_feed/refs/heads/main/feed.txt
```

Because the feed contains URLs rather than IP addresses, hostnames are extracted and resolved to IPs via DNS (`socket.gethostbyname_ex`) at startup. Unresolvable hostnames are counted but skipped.

### OpenPhish Classification

| IP found in resolved list | Classification |
| --- | --- |
| Yes | malicious |
| No | harmless |

### OpenPhish Notes

DNS resolution at startup means the IP list is a snapshot. Domains that rotate IPs (fast-flux, CDN-backed phishing) may produce stale associations. See [Related Work](Related-Work) for a detailed discussion of DNS glue record issues affecting this step.

---

## SilentPush (disabled)

SilentPush provides an IPv4 risk score API. The integration (`fetch_silentpush`, `process_sp_report`) exists in `vendors.py` but is disabled in `runfetch.py`. It uses the same confidence thresholds as AbuseIPDB (25% / 15%).

To enable it, set `SILENTPUSH` in `.env` and add it to the `services` dict in `runfetch.py`.
