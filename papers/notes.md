# Related Papers — Summary

Compiled from [Related-Work.md](../Related-Work.md). TLScope, the parent project this thesis
builds on, is introduced first on its own terms below. Every other entry is a related paper,
summarized by: purpose, dataset (size/split/origin), what they do with the data, how they do it,
the resulting outcome, and how the paper relates to TLScope.

Related-paper entries are grouped by their **relation to TLScope** (see legend at the bottom), in
this order: 🎯 Same target, different way · 🔧 Different target, same way · 🧬 Same ML problem,
different domain · 🧩 Complementary signal · ➖ Minimal overlap.

## Parent Project

**[TLScope — "Fingerprinting the Shadows: Unmasking Malicious Servers with ML-Powered TLS Analysis"](https://dl.acm.org/doi/10.1145/3589334.3645719)** *(WWW 2024; paywalled — not mirrored)*

TLScope is not a related paper being surveyed alongside the others below — it is the **parent
project** this thesis is built directly on top of, and every other entry in this document is
scored relative to it. TLScope is an active-scanning system: it initiates TLS handshakes with
internet-wide servers, sends exhaustively crafted, adversarially-varied `ClientHello` probes
(extending JARM-style fingerprinting from a single hash to a full per-probe feature vector), and
applies an ML pipeline to the resulting cipher/extension negotiation behavior, certificate
metadata, and adversarial-probe response patterns. It classifies servers as malicious/benign at
91% precision / 95% recall, and identifies botnet family at 99%/99%, without ever decrypting
payload content — necessary once >85% of malware (2022) moved to encrypted channels.

TLScope's output — groups of ~1,600–2,700 IP addresses per batch classified as malicious — is the
**ground truth this thesis tracks**, not a comparison point. The two projects answer different
halves of the same question:

| Question | Answered by |
| --- | --- |
| Is this server's TLS behavior indicative of malicious hosting? | TLScope |
| What botnet family does this server belong to? | TLScope |
| How quickly do public feeds detect what TLScope already found? | NetScan (this thesis) |
| How long do providers keep an indicator flagged once detected? | NetScan (this thesis) |
| Do providers agree on the same IPs, or cover distinct subsets? | NetScan (this thesis) |

Every entry below is a related paper, assessed only by its relation to TLScope (legend at the
bottom) — none of them stand in TLScope's place as ground truth.

## 🎯 Same target, different way

1. **[Low-Quality Training Data Only? (RAPIER)](RAPIER-Low-Quality-Training-Data-NDSS2024.pdf)** — NDSS 2024
   - **Purpose:** Detect encrypted malicious traffic when training data is scarce, mislabeled (up to 45% noise), imbalanced, and subject to distribution shift.
   - **Dataset size (split):** 1,000 training samples total across 2 public datasets (ISCXVPN2016, CIC-IDS) + 1 real-world enterprise capture, with up to 45% artificially injected label noise.
   - **Dataset origin:** Public encrypted-traffic datasets (ISCXVPN2016, CIC-IDS) plus a real-world enterprise network capture.
   - **What they do:** Exploit the observation that benign traffic clusters tightly in feature space while malicious traffic is scattered, to correct noisy labels and synthesize malicious samples in under-represented regions.
   - **How they do it:** Ensemble-based label-noise correction (per-sample confidence + k-NN neighborhood check) → k-NN/SMOTE-style density-based augmentation of low-density malicious regions → curriculum learning + reweighted, ensembled gradient-boosted training.
   - **Outcome:** F1 of 0.770–0.855 across datasets (+214–352% over baselines) despite 1,000 samples and 45% label noise; strongest relative gain under degraded data quality, not absolute state-of-the-art accuracy.
   - **Relation to TLScope:** 🎯 **Same target, different way** — closest paper in the survey to TLScope's actual data domain (encrypted traffic, TLS handshake metadata among its features), but it classifies from noisy-label statistical distribution shape rather than active adversarial handshake probing.

2. **[MANTIS](MANTIS-Zero-Day-Malicious-Domains-SP2025.pdf)** — IEEE S&P 2025
   - **Purpose:** Detect zero-day malicious domains *early*, content-agnostically, by exploiting attackers' reuse/rotation of low-reputation hosting infrastructure.
   - **Dataset size (split):** Daily blocklist generation (~19,000 new malicious domains/day at evaluation time); ground truth from multi-engine VirusTotal consensus (≥5 engines) + PhishTank + OpenPhish; benign set from Majestic Million top domains. (No fixed train/test split reported — continuous daily graph snapshots, with temporal train/future-period evaluation.)
   - **Dataset origin:** Multi-source threat-intel ground truth (VirusTotal, PhishTank, OpenPhish) plus Majestic Million for benign domains; infrastructure data from DNS registration, BGP/AS records, and historical abuse signals.
   - **What they do:** Build a heterogeneous graph (domains, IPs, ASNs, nameservers, registrars) and flag new domains that land on infrastructure already densely connected to known-malicious domains.
   - **How they do it:** Heterogeneous graph neural network (attention per edge type) scores domains daily using infrastructure-reputation node/edge features; never inspects domain content, avoiding cloaking/captcha evasion.
   - **Outcome:** 99.7% precision, 86.9% recall, 0.1% FPR; ~19K new malicious domains/day (5× VirusTotal's daily rate); predicts malicious domains days to weeks before they appear in popular blocklists.
   - **Relation to TLScope:** 🎯 **Same target, different way** — same overarching purpose (flag malicious internet infrastructure early) and even the same "beat the public feeds" framing as TLScope/NetScan, but via passive infrastructure-reuse graphs rather than active TLS probing.

3. **[NOTOS: Building a Dynamic Reputation System for DNS](NOTOS-Dynamic-DNS-Reputation-USENIXSec10.pdf)** — USENIX Security 2010
   - **Purpose:** Score domains *not yet* on any blacklist via a continuous, dynamic DNS-behavior-based reputation score, to catch fast-flux/DGA botnet domains that rotate infrastructure.
   - **Dataset size (split):** Passive DNS traffic from 1.4 million users at a large ISP; ground truth from spam/botnet/phishing blacklists; temporal split evaluation (train on earlier data, test on later).
   - **Dataset origin:** One large ISP's recursive-resolver passive DNS logs (single-ISP, proprietary access).
   - **What they do:** Compute per-domain reputation from two feature families — network properties (IP churn, ASN/geo diversity, TTL volatility) and zone properties (registration age, registrar reputation, name entropy).
   - **How they do it:** Two-step clustering builds malicious/benign prototype clusters in joint feature space; a new domain's score is its distance to each centroid (continuous, threshold-tunable output).
   - **Outcome:** 96.8% true-positive rate, 0.38% false-positive rate; detects malicious domains weeks to months before they reach blacklists — but is domain-level only, single-ISP, and cold-starts on freshly seen domains.
   - **Relation to TLScope:** 🎯 **Same target, different way** — same goal (flag malicious internet infrastructure ahead of blacklists) but scores domains from passive DNS query behavior, not active TLS handshakes, and at domain- rather than IP-granularity.

4. **[EXPOSURE: Finding Malicious Domains Using Passive DNS Analysis](EXPOSURE-Passive-DNS-Malicious-Domains-NDSS11.pdf)** — NDSS 2011 (extended: ACM TISSEC 2014)
   - **Purpose:** Automatically flag malicious domains (botnet C2, spam, phishing, drive-by) from passive DNS behavior alone, without content inspection, ahead of manual blacklist reporting.
   - **Dataset size (split):** Offline: 100 billion DNS requests from a large ISP's passive sensors; live deployment: 2-week operational ISP trial; 15 features (NDSS) reduced to 14 (TISSEC).
   - **Dataset origin:** Large ISP's passive DNS sensor data (proprietary); ground truth from existing spam/botnet/phishing/drive-by blacklists.
   - **What they do:** Extract 14–15 behavioral features across time-based, DNS-answer-based, TTL-based, and domain-name-based categories per domain.
   - **How they do it:** C4.5 decision-tree classifier (chosen for interpretability/auditability), trained via 10-fold cross-validation on labeled benign/malicious domains.
   - **Outcome:** ~98% classifier accuracy, ~0.1% FPR (offline); measured average malicious-domain lifespan of 1.2 days in live ISP deployment — highlighting how short-lived infrastructure evades time-window-dependent detectors.
   - **Relation to TLScope:** 🎯 **Same target, different way** — same goal as NOTOS/MANTIS (flag malicious infrastructure pre-blacklist) via passive DNS behavioral features rather than active TLS probing; also domain-level, not IP-level like TLScope.

## 🔧 Different target, same way

1. **[6Sense: Internet-Wide IPv6 Scanning](6Sense-IPv6-Scanning-USENIXSec24.pdf)** — USENIX Security 2024 (Fall)
   - **Purpose:** Make internet-wide IPv6 scanning tractable despite a 2^128 address space, beating prior generative (6Gen, Entropy/IP, 6GAN) address-sampling approaches.
   - **Dataset size (split):** Seed data from Rapid7 FDNS, BGP RouteViews/RIPE RIS tables, and Certificate Transparency logs (sizes not fixed — continuously updated public corpora); scan output: tens of millions of discovered IPv6 hosts.
   - **Dataset origin:** Public passive-measurement sources (Rapid7, RouteViews/RIPE RIS, CT logs) used to seed the RL agent; scanning itself is self-generated via ICMPv6 probing.
   - **What they do:** Frame IPv6 target selection as a sequential decision problem instead of static generative sampling.
   - **How they do it:** Deep Q-Network (RL) navigates a hierarchical state space (Allocation + SSID + interface ID), rewarded for discovering new hosts/end-sites; ICMPv6 echo probing at scale.
   - **Outcome:** 3.6× more hosts and 4× more end-site assignments than best prior generative method, with more diverse ASN coverage; enables TLS-cert, open-port, and CVE-correlation studies on IPv6 infrastructure.
   - **Relation to TLScope:** 🔧 **Different target, same way** — sibling active-scanning system (probes real hosts internet-wide, same as TLScope) but targets raw IPv6 host discovery rather than TLS-based malicious-server classification; a natural IPv6 extension point for TLScope.

## 🧬 Same ML problem, different domain

1. **[Density Boosts Everything](Density-Boosts-Everything-NDSS2025.pdf)** — NDSS 2025
   - **Purpose:** Show that feature **sparsity** is a root cause of poisoning attacks, evasion attacks, and concept drift in ML malware detectors, and fix it via density-aware compression + augmentation.
   - **Dataset size (split):** DREBIN (~130K Android samples), EMBER (~1M Windows PE samples), plus a private in-house dataset; temporal split 2017–2022 for sustainability testing.
   - **Dataset origin:** DREBIN and EMBER are public malware research datasets; third dataset is proprietary/in-house.
   - **What they do:** Measure per-dimension feature density (fraction of samples with non-zero value), compress out sparse/non-discriminative dimensions, then iteratively fill remaining sparse regions.
   - **How they do it:** PCA-style density compression + k-NN interpolation augmentation restricted to the malicious class + reweighted loss training; evaluated on LightGBM, random forests, and feedforward NNs.
   - **Outcome:** +15–25% robustness to poisoning, +10–18% accuracy under concept drift, and reduced annual performance decay (5–12%→lower) vs. baselines, consistent across all three base classifiers.
   - **Relation to TLScope:** 🧬 **Same ML problem, different domain** — same challenge TLScope's classifier faces (rare cipher/extension combos = sparse, evasion-prone regions), but validated on static PE features, not TLS metadata. Technique is transplantable, not directly reused.

2. **[Revisiting Concept Drift in Windows Malware Detection](Revisiting-Concept-Drift-Windows-Malware-NDSS2025.pdf)** — NDSS 2025
   - **Purpose:** Adapt malware classifiers to "drifted" malware variants using minimal newly labeled samples, while learning features that stay valid pre-/post-drift.
   - **Dataset size (split):** BODMAS: 57,293 Windows PE samples (timestamped Oct 2019–Sep 2020); secondary evaluation on VirusSign (daily-updated multi-vendor feed); active learning validated down to 10 labeled post-drift samples (ablated at 5/10/25/50).
   - **Dataset origin:** BODMAS is a public labeled Windows-PE malware corpus; VirusSign is a real-world, continuously updated commercial threat database.
   - **What they do:** Represent malware as control-flow graphs (CFGs) and learn structural features that remain stable across pre-/post-drift malware generations.
   - **How they do it:** Graph Neural Network (GCN) encoder + adversarial domain adaptation (DANN-style gradient reversal) to strip drift-specific features, plus active learning (uncertainty sampling, top-k=10) for minimal-label fine-tuning.
   - **Outcome:** 10–30%+ F1 improvement on drifted malware vs. standard retraining; effective with as few as 10 labeled post-drift samples; beats DANN, CORAL, and uncertainty/margin-sampling baselines.
   - **Relation to TLScope:** 🧬 **Same ML problem, different domain** — TLScope faces the same drift problem (TLS stacks/certs evolve) but this paper's CFG/GNN representation only exists for PE binaries, not TLS handshakes; the drift-invariance *concept* transfers, the *representation* doesn't.

## 🧩 Complementary signal

1. **[Learning with Semantics (BEAM)](BEAM-Semantics-Aware-Routing-Anomaly-USENIXSec24.pdf)** — USENIX Security 2024 (Fall), Distinguished Paper + Internet Defense Prize
   - **Purpose:** Detect BGP routing anomalies (hijacks, leaks, misconfigurations) with low false-alarm rate and interpretable output, unlike prior high-FP/uninterpretable ML approaches.
   - **Dataset size (split):** 18 real-world RouteViews datasets, >11 billion route-announcement records (~75,000 ASes); production ISP deployment over 1 month.
   - **Dataset origin:** RouteViews / RIPE RIS BGP monitoring collectors (public); one production ISP deployment (real-world).
   - **What they do:** Learn a "routing role" embedding per AS (provider/customer/peer, connectivity, stability, geography) and flag unexpected role changes as anomalies.
   - **How they do it:** Contrastive representation learning constrained by Gao-Rexford business-relationship semantics (valley-free routing) as hard constraints; Mahalanobis-distance threshold on role-vector drift triggers alerts.
   - **Outcome:** ≤5 false alarms per 180M announcements; in live ISP deployment, 497 true anomalies detected in one month at 1.65 false alarms/day — deemed production-ready.
   - **Relation to TLScope:** 🧩 **Complementary signal** — different target (AS routing behavior) and different method (graph role-embeddings), but AS-level context is a plausible extra feature to feed TLScope's classifier alongside TLS fingerprints.

2. **[CalcuLatency](CalcuLatency-Proxy-Abuse-Detection-USENIXSec24.pdf)** — USENIX Security 2024 (Fall)
    - **Purpose:** Detect proxy/VPN-enabled fraud in location-based reward platforms without client-side instrumentation or content inspection, preserving privacy.
    - **Dataset size (split):** Controlled testbed (same physical machines, direct vs. commercial VPN/proxy paths) for ground truth; live deployment evaluated on "thousands of real users" with known fraud/non-fraud status on a real bandwidth-sharing platform.
    - **Dataset origin:** Self-built lab testbed (NordVPN, ExpressVPN, SOCKS5) + a real production peer-to-peer bandwidth-sharing platform's user base.
    - **What they do:** Exploit the fact that a proxy hop is invisible at the application layer but leaves a measurable cross-layer latency signature.
    - **How they do it:** Four independent timing techniques (TCP handshake, DNS query timing, ICMP timestamping, application-layer HTTP HEAD probe) combined via a Random Forest classifier trained on per-session latency distributions.
    - **Outcome:** Reliably detects proxy use down to ~3–5ms latency deltas in controlled tests; validated as production-deployable fraud signal on a live platform (open-sourced, low privacy impact).
    - **Relation to TLScope:** 🧩 **Complementary signal** — different target (proxy/VPN fraud) and different method (cross-layer latency timing), but produces a side-channel signal orthogonal to TLS negotiation that could augment TLScope's server characterization.

3. **[Rethinking the Security Threats of Stale DNS Glue Records](Stale-DNS-Glue-Records-USENIXSec24.pdf)** — USENIX Security 2024 (Fall)
    - **Purpose:** Quantify how outdated DNS glue records enable domain hijacking, DoS, and MITM attacks at scale.
    - **Dataset size (split):** 1,096 TLDs' zone files scanned; 193,558 exploitable stale glue records found; >6 million at-risk domains identified; resolver survey of the 20,000 most-queried open DNS resolvers (via CAIDA data).
    - **Dataset origin:** Public TLD zone files (ICANN gTLDs + cooperating ccTLDs) and CAIDA-sourced list of most-queried open resolvers.
    - **What they do:** Cross-reference parent-zone glue IPs against each nameserver's own current authoritative A record to find mismatches, then test resolver validation behavior.
    - **How they do it:** Automated zone-file scanning + staleness classification (unallocated / unresponsive / hijacked-already) + crafted-query resolver survey + proof-of-concept hijack in a controlled environment.
    - **Outcome:** 23.18% of glue records stale across surveyed TLDs; 90% of open resolvers use unvalidated glue; responsible disclosure led to fixes acknowledged by Microsoft DNS, PowerDNS, OpenDNS, and Alibaba Cloud DNS.
    - **Relation to TLScope:** 🧩 **Complementary signal** — different target (DNS delegation integrity) and different method (zone-file auditing), but stale glue is a concrete data-quality hazard for TLScope's domain-to-IP attribution (wrong server fingerprinted for a given domain).

## ➖ Minimal overlap

1. **[ResolverFuzz](ResolverFuzz-DNS-Resolver-Fuzzing-USENIXSec24.pdf)** — USENIX Security 2024 (Summer)
    - **Purpose:** Automatically discover DNS resolver vulnerabilities (cache poisoning, crashes, resource exhaustion), including silent/non-crash bugs that prior fuzzers miss.
    - **Dataset size (split):** 6 mainstream DNS resolver implementations tested (BIND9, Microsoft DNS, PowerDNS, Unbound, Knot DNS, +1 other) across 4 operational modes each; grammar trained on RFC specs + CAIDA packet-capture traces (corpus size not fixed).
    - **Dataset origin:** RFC-specified DNS wire formats + real-world DNS traffic patterns from CAIDA packet captures; target resolvers are widely deployed open-source/commercial software.
    - **What they do:** Constrain fuzzing to short (2–5 message) query-response sequences — the length empirically shown to cause 89% of historical DNS CVEs — and compare resolver behavior differentially.
    - **How they do it:** Probabilistic Context-Free Grammar generates valid DNS messages, refined by byte-level mutation targeting known-problematic fields; differential testing across resolvers/cache states surfaces non-crash semantic bugs, clustered to dedupe root causes.
    - **Outcome:** 23 vulnerabilities found across 6 implementations/4 modes; 19 confirmed/fixed by vendors, 15 CVEs assigned — including cache-poisoning bugs in resolvers previously considered hardened.
    - **Relation to TLScope:** ➖ **Minimal overlap** — different target (resolver software bugs) and different method (differential fuzzing); only a loose, second-order tie to TLScope (a poisoned resolver could corrupt a domain-to-IP mapping used upstream of scanning).

2. **[Atropos](Atropos-Web-App-Fuzzing-USENIXSec24.pdf)** — USENIX Security 2024 (Summer)
    - **Purpose:** Fuzz PHP web applications for server-side vulnerabilities (SQLi, LFI/RFI, RCE, XXE, LDAP injection, auth bypass) that static analysis misses. *(Assessed as out-of-scope for TLScope/NetScan.)*
    - **Dataset size (split):** 10 real-world PHP applications (CMSs, e-commerce platforms, plugins), each fuzzed for 24-hour windows.
    - **Dataset origin:** Real-world open-source PHP applications selected by the authors for evaluation.
    - **What they do:** Rapidly reset application state between fuzz iterations without full server restarts, while preserving multi-step session/auth continuity.
    - **How they do it:** PHP-FPM memory snapshotting + session-state serialization/replay + automatic key-value input-structure inference + eight vulnerability-class-specific runtime bug oracles.
    - **Outcome:** 32%+ more bugs found than prior art with zero false positives on the evaluation set; 7 previously unknown, unauthenticated-exploitable real-world vulnerabilities. No direct relevance to TLScope/NetScan (code-vulnerability fuzzing vs. infrastructure/TI tracking).
    - **Relation to TLScope:** ➖ **Minimal overlap** — different target (application source-code vulnerabilities) and different method (stateful snapshot fuzzing); no shared data, feature, or threat-model surface with TLScope.

## Relation-to-TLScope legend

- **🎯 Same target, different way** — same end-goal (flag malicious internet infrastructure, ideally before public blacklists), but via a fundamentally different signal than active TLS fingerprinting (passive DNS behavior, infrastructure-reuse graphs, encrypted-traffic statistics). *(RAPIER, NOTOS, EXPOSURE; MANTIS → Future Work: automated provider profiling)*
- **🔧 Different target, same way** — same method (internet-wide active scanning) pointed at a different object than TLS-based malicious-server classification. *(6Sense → Future Work: IPv6 extension)*
- **🧬 Same ML problem, different domain** — same underlying ML challenge TLScope's classifier faces (sparsity/evasion, concept drift), solved on a non-TLS feature domain (static PE features, malware CFGs); the technique is portable, not directly reusable. *(Density Boosts Everything → Future Work: density-aware validation of the coverage gap; Revisiting Concept Drift → Future Work: indicator quality scoring)*
- **🧩 Complementary signal** — different target and different method, but produces a side-channel or contextual signal that could be fused into TLScope's classifier or used as a data-quality check. *(BEAM → Future Work: AS-level feature fusion; CalcuLatency → Future Work: latency-based infrastructure clustering; Stale DNS Glue Records → Future Work: DNS quality control)*
- **➖ Minimal overlap** — different target and different method; no meaningful methodological or data overlap with TLScope. *(ResolverFuzz, Atropos — neither maps to a Future Work item)*

## Notes on scope and lineage

- **TLScope** is the parent project (see above), not a peer entry in this survey: its ~1,600–2,700-IP-per-batch classified output (18,428 IPs across the eight waves collected so far) is the ground truth the NetScan thesis tracks, mostly every 3 days, across six public threat-intel feeds (VirusTotal, Censys, AbuseIPDB, ThreatFox, Cinsscore, OpenPhish) — see the thesis's own Methodology chapter for the per-wave cadence and provider-availability caveats (Censys was disabled after wave 4).
- **Atropos** is explicitly flagged in the source survey as out of scope for both TLScope and the NetScan thesis (application-layer code-vulnerability fuzzing vs. IP/domain infrastructure threat intelligence) and is included here only for completeness.
- The **→ Future Work** tags above trace each still-actionable paper to the thesis's `Future Work` chapter; a paper's absence from a tag (RAPIER, NOTOS, EXPOSURE, ResolverFuzz, Atropos) means it informs the thesis's *interpretation* of its results (Related Work / Discussion) without itself motivating a distinct next step.
- Full authorship, venue citations, BibTeX, limitations, and discussion questions for each paper are preserved in [Related-Work.md](../Related-Work.md).
