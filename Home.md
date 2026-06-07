# NetScan

Tracking the Lifetime of Malicious Indicators in Public Threat Intelligence Feeds

NetScan is a research project that collects malicious IP addresses identified by [TLScope](https://dl.acm.org/doi/10.1145/3589334.3645719) and tracks each IP daily across six public threat intelligence providers over a 1–2 month window. The goal is to measure detection lag, provider coverage, and indicator persistence.

---

## Research Context

TLScope performs active internet-wide TLS scanning and classifies servers as malicious using machine learning. NetScan uses those classified IPs as ground truth and answers three questions:

- How quickly do public feeds detect what TLScope has already identified?
- How long do providers keep an indicator flagged once detected?
- Do providers agree on the same IPs, or does each cover a distinct subset?

Each group of ~2,400 malicious IPs comes from a single TLScope scan batch, stored under `group_wave_N/`. Data is collected every 3 days; analysis runs over the full observation window.

---

## Providers Tracked

| Provider | Classification Type | Data Method |
| --- | --- | --- |
| VirusTotal | Multi-engine antivirus aggregate | API rescan + polling |
| AbuseIPDB | Community abuse score | API check |
| Censys | Internet-wide scanner with C2 labels | API host lookup |
| ThreatFox | Malware IOC feed (abuse.ch) | API IOC search |
| Cinsscore | CINS Army List (daily blacklist) | List download |
| OpenPhish | Phishing URL feed | List download + DNS resolution |

---

## Repository Structure

| File | Purpose |
| --- | --- |
| `runfetch.py` | Async data collection from all providers |
| `runanalysis.py` | Analysis pipeline and graph generation |
| `vendors.py` | Provider API client functions and report processors |
| `available_fields.py` | Utility to inspect CSV output field schema |
| `.env_ex` | Example environment / API key configuration |

Input data lives under `group_wave_N/` directories. Each wave directory contains the TLScope output CSVs. Fetch output is written as `report_YYYY-MM-DD_HH_MM_SS.csv` inside each wave folder.

---

## Wiki Contents

| Page | Description |
| --- | --- |
| [Methodology](Methodology) | Research design, data collection strategy, analysis metrics |
| [Vendors](Vendors) | Per-provider API details, thresholds, and classification logic |
| [Data Collection](Data-Collection) | Input format, wave structure, fetch pipeline, CLI reference |
| [Analysis](Analysis) | Analysis pipeline, output files, graph descriptions, statistics |
| [Configuration](Configuration) | Environment setup, API key format, rate limits |
| [Related Work](Related-Work) | Annotated bibliography: relevance to TLScope and NetScan |

---

## Quick Start

### 1. Configure API keys

```bash
cp .env_ex .env
# Edit .env and fill in your API keys
```

See [Configuration](Configuration) for key format and available services.

### 2. Collect data for a group

```bash
python runfetch.py -f <group_folder>/
```

See [Data Collection](Data-Collection) for full CLI options and input format.

### 3. Analyse collected data

```bash
python runanalysis.py -f <group_folder>/
```

See [Analysis](Analysis) for output files and graph descriptions.

---

## Thesis

This project supports the thesis:

> Tracking the Lifetime of Malicious Indicators in Public Threat Intelligence Feeds

TLScope provides early detection of malicious infrastructure, potentially days to weeks before public feeds. This thesis quantifies that detection lag and characterises indicator persistence — independently validating TLScope detections and exposing the gap between specialised active scanning and public threat intelligence coverage.

### Introduction

The Internet is a fundamental tool for communication, information sharing and business activities worldwide. However, this widespread use has led to increased cyber threats such as malware, phishing and DDoS attacks. To combat these threats, public threat intelligence feeds have been developed, such as VirusTotal, Censys, and AbuseIPDB, ThreatFox, OpenPhish and Cinsscore which collect and share malicious indicators such as IP addresses, domains and file hashes.

The importance of these tools lies in their ability to provide free access to data that helps organizations and researchers identify and mitigate threats in real time. VirusTotal, for example, allows the analysis of files and URLs through multiple antivirus engines, while Censys scans the Internet for vulnerabilities in devices and services. AbuseIPDB records reports of IP address abuse, helping the community combat spam and attacks. ThreatFox, OpenPhish and Cinsscore provide public lists of IP addresses and domains associated with malicious activity.

However, there are disadvantages: Reliance on public data can lead to false positives, while delays in feed updates can leave security gaps. Additionally, data quality varies depending on community contributions, and there are concerns about privacy and misuse of information.

The purpose of this study is to investigate the lifetime of malicious indicators in these public threat intelligence feeds, and how long someone is vulnerable using such providers. In our research we collect data from the Tlscope tool and compare the results with other vendors to figure out how earlier Tlscope detects them. This analysis will contribute to a better understanding of the effectiveness of Threat Intelligence Feeds and the improvement of cybersecurity strategies as well as the development of more effective tools similar to those of public providers.
