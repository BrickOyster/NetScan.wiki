# Methodology

This page describes how NetScan collects and analyses data. For setup instructions see [Configuration](Configuration); for CLI usage see [Data Collection](Data-Collection) and [Analysis](Analysis).

---

## Overview

NetScan tracks malicious IP addresses across six public threat intelligence providers over a 1–2 month window. The ground truth comes from [TLScope](https://dl.acm.org/doi/10.1145/3589334.3645719), a machine-learning system that identifies malicious servers via active TLS fingerprinting.

The study produces two primary measurements per provider:

- **Detection lag** — how many days pass before a provider first flags a TLScope-identified IP
- **Indicator lifetime** — how long a provider keeps the IP classified as malicious once it detects it

---

## Data Collection

### Input groups

Each group consists of approximately 2,400 IP addresses classified as malicious by TLScope. Groups are stored in `group_wave_N/` directories and each contains a CSV with columns `IP`, `Port`, and `label`. Only rows where `label != benign` are processed.

### Collection schedule

Data collection runs every 3 days (`--day_diff 3` is the default in analysis). For each run, `runfetch.py` queries every configured provider for every IP in the group and writes a timestamped CSV to the wave folder.

### Provider queries

| Provider | Query type | Classification basis |
| --- | --- | --- |
| VirusTotal | POST rescan, then GET analysis | `malicious` / `suspicious` vote counts |
| Censys | GET host record | Presence of `c2` label on host or service |
| AbuseIPDB | GET check with 30-day window | `abuseConfidenceScore` threshold |
| Censys | GET host record | Presence of `c2` label on host or service |
| ThreatFox | POST IOC search (exact match) | `query_status != no_result` |
| Cinsscore | Download army list, local lookup | IP presence in list |
| OpenPhish | Download feed, DNS-resolve hostnames | IP presence in resolved list |

Cinsscore and OpenPhish are list-based: the full list is downloaded once at startup and all IPs are checked against it locally. The other four providers are queried per IP via their APIs.

### Rate limiting and quotas

VirusTotal has daily and hourly API quotas. A background `quota_worker` task monitors remaining quota every ~17 minutes and cancels all fetch tasks when the daily limit is reached. Between individual IP queries a configurable wait time (`WAITING_TIME = 32` seconds) is applied to stay within rate limits.

More info in [Vendors](Vendors) wiki page.

---

## Analysis

### Indicator lifetime

An indicator for a given (IP, provider) pair is considered **expired** after 2 consecutive non-detections (the `EXPIRED_AFTER = 2` constant in `runanalysis.py`). The lifetime is the cumulative number of days the IP was detected by that provider before expiry.

### Aggregate statistics

For each wave group `runanalysis.py` computes:

- **aggregate** — total malicious votes across all IPs per time step
- **percentage** — fraction of IPs with at least one malicious vote per time step
- **diff** — change in aggregate votes between consecutive time steps, split into positive (new detections) and negative (lost detections)

### Per-provider statistics

For the three providers with the highest peak detection percentage:

- Malicious percentage over time
- Malicious report counts over time
- Average indicator lifetime (days)

### Output files

All outputs land in `group_wave_N/group_analysis_out_dir/` by default:

| File | Content |
| --- | --- |
| `out_logs.txt` | Run arguments and summary statistics |
| `all_zero.csv` | IPs never detected by any provider |
| `non_zero.csv` | IPs detected by at least one provider |
| `figure_*.png` | Generated graphs |

More details on output content in the [Analysis](Analysis) wiki page.

---

## Limitations

- VirusTotal and Censys impose strict API quotas, limiting daily scan volume.
- Some providers introduce data delays that may distort detection timing.
- Data quality depends on community contributions and is not uniform across providers.
- The study covers IPv4 only; IPv6 malicious infrastructure is not tracked.
