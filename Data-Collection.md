# Data Collection

This page covers the full fetch pipeline: input format, directory layout, how to run `runfetch.py`, and what the output looks like. For provider details see [Vendors](Vendors); for configuration see [Configuration](Configuration).

---

## Input Format

Each wave folder (e.g. `group_wave_1/`) must contain one or more CSV files with at least these columns:

| Column | Description |
| --- | --- |
| `IP` | IPv4 address to query |
| `Port` | Port (stored in output but not used for queries) |
| `label` | TLScope classification; rows where `label == benign` are skipped |

Only non-benign rows are enqueued for processing. A typical group contains ~2,400 malicious IPs.

---

## Directory Layout

```text
group_wave_N/
  input.csv                        # TLScope output (input to runfetch.py)
  input/
    report_2024-01-01_12_00_00.csv   # First collection run
    report_2024-01-04_12_00_00.csv   # Second run (3 days later)
    ...
```

Each run creates a new timestamped report CSV inside the wave folder. The folder is created automatically if it does not exist.

---

## Running the Fetch

```bash
python runfetch.py -f <folder>
```

### CLI Options

| Flag | Default | Description |
| --- | --- | --- |
| `-f` / `--folder` | required | Folder containing input CSV files to process |
| `-w` / `--workers` | 2 | Number of concurrent async workers |
| `-q` / `--queue_size` | 4 | Async queue buffer size |
| `-sf` / `--start_from` | 0 | Skip first N rows of the first file (resume support) |
| `-dbg` / `--debug` | false | Enable per-IP progress logging |

### Example

```bash
# Collect with 3 workers, debug logging enabled
python runfetch.py -f group_wave_3/ -w 3 -dbg

# Resume from row 500 after a quota interruption
python runfetch.py -f group_wave_3/ --start_from 500
```

---

## Output Format

Each report CSV has the following columns:

| Column | Type | Description |
| --- | --- | --- |
| `IP` | string | IP address |
| `Port` | string | Port from input |
| `total_votes` | dict | Aggregate vote counts across all providers |
| `report` | dict | Per-provider classification (`malicious` / `suspicious` / `harmless`) |
| `vt_response` | dict | Raw VirusTotal analysis response |
| `cs_response` | dict | Raw Censys response |
| `ai_response` | dict | Raw AbuseIPDB response |
| `tf_response` | dict | Raw ThreatFox response |
| `cb_response` | int | Cinsscore hit count (0 or 1) |
| `op_response` | int | OpenPhish hit count (0 or 1) |

The `total_votes` dict contains keys like `malicious`, `suspicious`, `harmless`, `undetected` with integer counts. The `report` dict maps provider names to `{"category": "malicious"|"suspicious"|"harmless"}`.

---

## How the Pipeline Works

1. At startup, Cinsscore and OpenPhish lists are downloaded and held in memory.
2. For each input CSV in the folder, a new output file is created.
3. A pool of async workers pulls IPs from a queue.
4. Each worker queries all configured providers sequentially for the current IP, then writes one row.
5. A separate `quota_worker` background task monitors VirusTotal's daily quota and cancels all workers when the limit is reached.
6. Workers sleep 32 seconds between IPs to respect rate limits.

---

## Inspecting the CSV Schema

To print the full nested field structure of any report CSV:

```bash
python available_fields.py -f group_wave_N/ -o fields.json
```

This writes a JSON file with the complete field schema inferred from all report CSVs in the folder. Useful when API responses change structure over time.
