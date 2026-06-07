# Relevance Analysis of Related Papers

## Project Context

Two interconnected projects define the scope of this related-work survey:

**TLScope — "Fingerprinting the Shadows: Unmasking Malicious Servers with Machine Learning-Powered TLS Analysis" (WWW '24):**
An active-scanning system that initiates TLS handshakes with internet-wide servers, extracts TLS communication metadata via exhaustive cipher-suite probing, and applies machine learning to classify servers as malicious and identify botnet families. It produces groups of ~2,400 malicious IP addresses used directly by the thesis.

**NetScan Thesis — "Tracking the Lifetime of Malicious Indicators in Public Threat Intelligence Feeds":**
Uses TLScope-identified malicious IP addresses as ground truth and tracks each IP daily across six public threat intelligence feeds (VirusTotal, Censys, AbuseIPDB, ThreatFox, Cinsscore, OpenPhish) for 1–2 months. The thesis measures detection lag, provider coverage, agreement patterns, and indicator persistence — quantifying how the public threat intelligence ecosystem responds to threats that TLScope has already identified.

For each related paper, two relevance dimensions are addressed:

- **Relevance to TLScope:** How the paper connects to active TLS fingerprinting and ML-based malicious server classification.
- **Relevance to NetScan Thesis:** How the paper connects to tracking indicator lifetimes and comparing provider detection patterns over time.

---

## Primary Upstream Work

### Fingerprinting the Shadows: Unmasking Malicious Servers with Machine Learning-Powered TLS Analysis
<!--
  https://dl.acm.org/doi/pdf/10.1145/3589334.3645719

  @inproceedings{10.1145/3589334.3645719,
   author = {Theofanous, Andreas and Papadogiannaki, Eva and Shevtsov, Alexander and Ioannidis, Sotiris},
   title = {Fingerprinting the Shadows: Unmasking Malicious Servers with Machine Learning-Powered TLS Analysis},
   booktitle = {Proceedings of the ACM Web Conference 2024},
   year = {2024},
   pages = {1933--1944},
   doi = {10.1145/3589334.3645719}
  }
-->

**Authors:** Andreas Theofanous, Eva Papadogiannaki, Alexander Shevtsov, Sotiris Ioannidis

**Venue:** The Web Conference (WWW) 2024, pp. 1933–1944 · DOI: 10.1145/3589334.3645719

**Motivation:** By 2022, more than 85% of malware used encrypted communication channels (TLS/HTTPS), making payload-based detection ineffective. TLScope identifies malicious infrastructure at the TLS metadata level — without decrypting traffic.

**Core Methodology — Active TLS Fingerprinting:**

TLScope actively initiates TLS connections to servers and sends exhaustively crafted ClientHello messages that progressively force each server to select alternative cipher suites. This extends JARM-style fingerprinting with a full ML pipeline.

**What JARM fingerprinting is:** JARM sends 10 specifically crafted ClientHello packets, varying parameters such as cipher suite ordering, TLS version offers, and extension fields. Each server's TLS stack responds based on its implementation — the pattern of selected ciphers and extensions across the 10 probes is hashed into a 62-character fingerprint. Servers running the same TLS library and configuration produce the same JARM hash. TLScope goes further: instead of collapsing responses to a single hash, it treats the full per-probe response vector as a high-dimensional feature input to an ML pipeline, preserving inter-probe correlations that a hash discards.

Features extracted per server include:

- Cipher suite and extension negotiation behavior across multiple handshake probes
- TLS version support and protocol capability flags
- Certificate metadata: issuer, subject, validity period, self-signed vs. CA-signed, chain depth
- Server behavior under non-standard and adversarial ClientHello configurations (e.g., offering only weak ciphers, sending overlapping extensions)

**Machine Learning Pipeline:**

| Task                                       | Precision | Recall |
|--------------------------------------------|-----------|--------|
| Malicious server detection (binary)        | 91%       | 95%    |
| Botnet family identification (multi-class) | 99%       | 99%    |

**Output and Relationship to NetScan Thesis:**

TLScope produces groups of ~2,400 IP addresses classified as hosting malicious servers. These are the direct input to the thesis — tracked daily across 6 public feeds for 1–2 months (every 3 days).

The two projects are complementary dimensions of the same threat lifecycle:

```text
Internet scanning → TLScope active TLS probing → ML classification
                     → Malicious IP list (~2,400 IPs per group)
                        → NetScan tracks across 6 providers daily
                           → Lifetime, detection lag, provider coverage metrics
```

| Research Question                                                        | Answered by     |
|--------------------------------------------------------------------------|-----------------|
| Is this server's TLS behavior indicative of malicious hosting?           | TLScope         |
| What botnet family does this server belong to?                           | TLScope         |
| How quickly do public feeds detect what TLScope identified?              | NetScan Thesis  |
| How long do providers keep an indicator flagged once detected?           | NetScan Thesis  |
| Do providers agree on the same IPs, or does each cover a distinct subset?| NetScan Thesis  |

**Combined Significance:** TLScope provides early detection of malicious infrastructure (potentially days to weeks before public feeds). The thesis quantifies that detection lag and characterizes indicator persistence — independently validating TLScope's detections and exposing the gap between specialized active scanning and public threat intelligence coverage.

---

## NDSS 2025

### Density Boosts Everything: A One-stop Strategy for Improving Performance, Robustness, and Sustainability of Malware Detectors
<!-- 
  https://www.ndss-symposium.org/ndss-paper/density-boosts-everything-a-one-stop-strategy-for-improving-performance-robustness-and-sustainability-of-malware-detectors 
  Implement if not already on our model !!!

  General performance

  @inproceedings{DBLP:conf/ndss/TianKGWGQ0K25,
   author       = {Jianwen Tian and
                     Wei Kong and
                     Debin Gao and
                     Tong Wang and
                     Taotao Gu and
                     Kefan Qiu and
                     Zhi Wang and
                     Xiaohui Kuang},
   title        = {Density Boosts Everything: {A} One-stop Strategy for Improving Performance,
                     Robustness, and Sustainability of Malware Detectors},
   booktitle    = {32nd Annual Network and Distributed System Security Symposium, {NDSS}
                     2025, San Diego, California, USA, February 24-28, 2025},
   publisher    = {The Internet Society},
   year         = {2025},
   url          = {https://www.ndss-symposium.org/ndss-paper/density-boosts-everything-a-one-stop-strategy-for-improving-performance-robustness-and-sustainability-of-malware-detectors/},
   timestamp    = {Wed, 19 Mar 2025 15:12:36 +0100},
   biburl       = {https://dblp.org/rec/conf/ndss/TianKGWGQ0K25.bib},
   bibsource    = {dblp computer science bibliography, https://dblp.org}
  }
  -->

**Authors:** Jianwen Tian, Wei Kong, Debin Gao, Tong Wang, Taotao Gu, Kefan Qiu, Zhi Wang, Xiaohui Kuang

**Technical Contribution:** Identifies **sparsity** as a fundamental root cause of multiple challenges in AI-driven malware detection:

- **Sparsity Definition:** Feature values occurring with minimal frequency in datasets (low representation across samples)
- **Root Cause Analysis:** Sparsity contributes to:
  - Poisoning attacks (adversaries exploit underrepresented feature regions)
  - Evasion attacks (target sparse regions where classifier confidence is low)
  - Concept drift (model degrades when encountering new feature distributions in sparse regions)

**Methodology:**

1. **Density Measurement:** Density is quantified per feature dimension as the frequency distribution of feature values across training samples. A dimension is "sparse" if most of its values are concentrated at zero or appear in fewer than a threshold fraction of samples. The paper measures density as a property of feature value co-occurrence patterns, not just class imbalance.

2. **Compression Technique:** Identifies and removes sparse feature dimensions that contribute disproportionately to the three failure modes — the compressed representation retains dense (discriminative) dimensions and discards dimensions where benign and malicious samples are statistically indistinguishable due to sparsity.

3. **Density Boosting Training Method:** Iteratively fills sparse regions of the compressed feature space through:
   - Targeted data augmentation generating new training samples in underrepresented feature regions
   - Sample reweighting to increase loss contribution from sparse-region examples during training
   - Ensemble techniques ensuring the boosted classifier remains consistent across both dense and sparse regions

**Empirical Results:**

- Improved robustness against poisoning attacks by 15–25% over baselines
- 10–18% accuracy improvement on concept drift scenarios
- Sustained performance over time vs. baselines that degrade 5–12% annually
- Complements existing defenses without architectural changes
- Generalizability confirmed across multiple malware detection datasets

**Detailed Methodology Notes:**

- **Feature representation:** Evaluated on static malware analysis feature vectors — PE header fields, API call imports, byte n-gram frequency histograms, section entropy values — all represented as binary or frequency vectors. The technique is architecture-agnostic: it wraps whichever classifier is under test without modifying its architecture.
- **Density estimation:** For each feature dimension, density is measured as the fraction of training samples with a non-zero value in that dimension. For continuous features, kernel density estimation is used. A dimension is flagged as "sparse" if its density falls below a threshold determined by cross-validation on the training set.
- **Compression step:** PCA-style projection retaining only dimensions above the density threshold. The compressed representation is a strict subset of the original feature space; all statistical relationships among retained dimensions are preserved.
- **Density-boosting loop:** (1) Train initial classifier on original data; (2) identify misclassified samples in sparse regions; (3) augment via k-NN linear interpolation among sparse-region malicious samples; (4) retrain with reweighted loss (higher weight on sparse-region samples); repeat until convergence. Augmentation is restricted to the malicious class to avoid introducing noisy benign examples.
- **Base classifiers evaluated:** Gradient boosting (LightGBM), random forests, and feedforward neural networks — results are consistent across all three, confirming the approach is not model-specific.
- **Datasets:** DREBIN (Android malware, ~130K samples), EMBER (Windows PE, ~1M samples), and a private in-house dataset; temporal split evaluation spans 2017–2022 to measure sustainability.

**Limitations:**

- **Static-feature scope only:** The density framework is validated exclusively on static analysis features (PE headers, API imports, n-grams); dynamic features such as network traffic patterns or runtime syscall traces have fundamentally different sparsity structures, and the density thresholds need to be re-derived from scratch for each new feature domain.
- **Global density ignores intra-class structure:** Density is measured over the entire dataset; a feature dimension that is globally dense (common in benign samples) but locally sparse within the malicious class survives compression while contributing no malicious signal and potentially adding noise to the classifier.
- **Sparse-but-discriminative dimensions dropped:** Rare malware families (e.g., a newly observed rootkit with only a handful of training samples) are inherently sparse — their distinguishing feature dimensions fall below the threshold and are compressed away, reducing the model's ability to detect novel families precisely when they first appear.
- **Synthetic sample realism:** k-NN interpolation generates feature vectors that are linear combinations of real malware samples; for discrete binary dimensions (e.g., whether a specific API is imported), the interpolated value is non-binary, producing "samples" with fractional API presences that correspond to no real executable — potentially teaching the classifier patterns that cannot occur in practice.
- **Adversarial density manipulation:** An attacker who knows the density threshold can deliberately pad malware with common API calls or byte patterns to push its feature representation into dense retained regions, both defeating compression and forcing the classifier to handle the sample in the exact region the defense was designed to protect.
- **Temporal sustainability not validated past 2022:** The paper evaluates long-term robustness through 2022 using EMBER data; whether density-boosted models hold up against malware evolution from 2023 onward (ransomware proliferation, LLM-assisted packing, supply-chain attacks) is not demonstrated.

**Discussion Questions:**

- **Q: The paper claims density-boosting simultaneously addresses performance, robustness, and sustainability. Is that genuinely one contribution or three independent contributions bundled together?**  
  It is one underlying insight (sparsity is the root cause) applied to three problem manifestations. The compression step improves performance by removing noise dimensions; the reweighting and augmentation improve robustness by filling adversarially exploitable sparse regions; the sustained-accuracy results demonstrate sustainability. The "one-stop" framing is justified architecturally, but a critic could note that the experimental evaluation treats the three improvements somewhat independently, making it hard to verify that the same sparsity mechanism is equally responsible for all three gains.

- **Q: How does the density compression step avoid discarding feature dimensions that are globally sparse but locally highly discriminative — for example, features unique to a rare but important malware family?**  
  It doesn't. The threshold is applied globally across the entire training set, so any dimension below the sparsity threshold is removed regardless of its per-class discriminability. The authors' counter-argument is that rare families also have too few training samples to produce reliable per-class estimates anyway, so compression of those dimensions reduces noise without sacrificing meaningful signal. Whether this tradeoff is acceptable depends on whether rare-family detection is a primary objective — for TLScope, which specifically targets botnet families, this is a real concern.

- **Q: The evaluation is on Windows PE malware with static features. What would be needed to validate density-boosting for TLS metadata features in TLScope?**  
  TLS metadata features are fundamentally different from PE feature vectors: they are multi-valued nominal (cipher suite identifiers, extension types), not binary presence/absence. Density thresholds calibrated on binary vectors are not directly applicable; continuous density estimation (kernel-density or histogram-based) would be needed for the nominal feature space. A TLScope-specific validation would require re-deriving sparsity thresholds on the actual TLS training data and confirming that the identified sparse dimensions correspond to interpretable rare cipher/extension patterns rather than measurement noise.

**Relevance to TLScope (WWW '24):** Sparsity in the TLS fingerprint feature space corresponds to rare cipher-suite/extension combinations and uncommon certificate properties — exactly the regions where TLScope's classifier is most vulnerable to evasion and poisoning. Applying density-boosting and compression to TLScope's training data can reduce false negatives for rare malicious TLS configurations and improve long-term sustainability as malware evolves.

Sparse regions in TLScope's context include:

- Recently emerged malware families with few known IP addresses
- Geographic regions or ASNs with limited observed malicious activity
- Specific hosting providers with thin malicious activity history

**Relevance to NetScan Thesis:** Provider coverage gaps in the thesis correspond directly to the sparsity problem. TLScope-identified IPs that are never flagged by any public feed likely fall in sparse regions of the threat indicator space — underrepresented threat categories where provider training data is thin. The sparsity framework provides a theoretical explanation for near-zero provider detection rates in certain IP groups: feeds are trained on dense (well-known threat) regions and fail in sparse (emerging/unusual) ones. Density analysis can guide which IP groups are worth focusing on for provider gap analysis.

---

### Revisiting Concept Drift in Windows Malware Detection: Adaptation to Real Drifted Malware with Minimal Samples
<!-- 
  https://www.ndss-symposium.org/ndss-paper/revisiting-concept-drift-in-windows-malware-detection-adaptation-to-real-drifted-malware-with-minimal-samples 
  Review methodology to combat concept drift !!!

  Concept Drift

  @inproceedings{li2025conceptdrift,
   author    = {Adrian Shuai Li and Arun Iyengar and Ashish Kundu and Elisa Bertino},
   title     = {Revisiting Concept Drift in Windows Malware Detection: Adaptation to Real Drifted Malware with Minimal Samples},
   booktitle = {32nd Annual Network and Distributed System Security Symposium, {NDSS} 2025, San Diego, California, USA, February 24-28, 2025},
   publisher = {The Internet Society},
   year      = {2025},
   url       = {https://www.ndss-symposium.org/ndss-paper/revisiting-concept-drift-in-windows-malware-detection-adaptation-to-real-drifted-malware-with-minimal-samples/}
  }
  -->

**Authors:** Adrian Shuai Li (Purdue University), Arun Iyengar, Ashish Kundu (Cisco Research), Elisa Bertino (Purdue University)

**Problem Formulation:** Malware evolves continuously, causing trained classifiers to fail on "drifted" malware — variants with different characteristics than training data. Existing active learning solutions select new samples and retrain with minimal labels, but overlook a key requirement: learning features that remain consistent across pre-drift and post-drift data.

**Technical Innovation:**

- **Graph Neural Networks (GNNs)** on malware control flow graphs to extract structural features
- **Adversarial Domain Adaptation** to identify and ignore features beneficial for pre-drift classification but absent in post-drift data
- **Drift-Invariant Feature Learning:** Focuses on structural patterns that persist across malware evolution

**Methodology Details:**

1. **Representation:** Malware control flow graphs (CFGs) capture execution patterns
2. **Graph Neural Network:** GNN layers learn node and edge relationships in CFGs
3. **Adversarial Adaptation:** Domain discriminator distinguishes pre-drift vs. post-drift features
4. **Active Learning Integration:** Minimal labeled samples from security companies' daily updates

**Experimental Results:**

- Evaluated on BODMAS (a real-world Windows PE malware dataset with timestamped samples spanning 2019–2020) and samples from VirusSign — a database updated daily by multiple security companies, closely mirroring real-world threat intelligence pipelines
- Tested on multiple malware families (e.g., ransomware, trojans, worms) observed to drift over time as authors release new variants
- Achieves significantly higher F1 on drifted malware vs. standard retraining (the paper reports improvements of 10–30%+ depending on drift severity and labeled sample budget)
- Effective with as few as 10 labeled post-drift samples — demonstrating practical deployability without large re-annotation effort
- Outperforms state-of-the-art active learning baselines (least-confidence, margin sampling) and domain adaptation baselines (DANN, CORAL)

**Detailed Methodology Notes:**

- **CFG extraction:** Static disassembly of Windows PE binaries using standard analysis tools (IDA Pro-compatible); each basic block becomes a graph node with features encoding local instruction-level properties — API call presence, arithmetic-vs-memory operation ratio, branching frequency, import references. Packed or obfuscated binaries require unpacking as an implicit preprocessing step.
- **GNN architecture:** Multi-layer Graph Convolutional Network (GCN) aggregating neighbor node features across each layer; the final malware-level representation is produced by mean-pooling all node embeddings into a fixed-size vector, decoupling the model from variable-size graphs.
- **Adversarial domain adaptation:** A gradient reversal layer (DANN-style) sits between the GCN encoder and a binary domain discriminator that tries to distinguish pre-drift from post-drift samples. The reversal gradient forces the encoder to produce representations that are simultaneously predictive for malware classification and invariant to the drift domain — the model cannot "cheat" by memorizing temporal markers.
- **Active learning loop:** After each periodic batch of new unlabeled post-drift samples arrives, uncertainty sampling selects the top-k samples (default k = 10, measured by prediction entropy) for manual analyst labeling; the model is then fine-tuned (not fully retrained) on the augmented labeled set.
- **Datasets:** Primary — BODMAS (57,293 Windows PE samples, timestamped Oct 2019 – Sep 2020, covering ransomware, trojans, worms, and spyware families). Secondary — VirusSign daily database, used to simulate operational deployment with real-time feed updates across multiple AV companies.
- **Baselines:** Standard retraining (no adaptation), DANN without GNN, uncertainty sampling alone, margin sampling, and CORAL (feature covariance alignment).

**Limitations:**

- **Obfuscation and packing incompatibility:** CFG extraction via static disassembly fails on packed, encrypted, or polymorphic malware — which require successful unpacking as a prior step. Modern malware increasingly ships with commercial packers (UPX, Themida) or custom loaders, meaning the method's effective coverage of real malware populations is lower than the BODMAS evaluation implies.
- **Stationary drift assumption:** Adversarial domain adaptation learns invariance to one specific pre-/post-drift boundary. If malware authors continuously evolve (producing rolling, incremental drift rather than a discrete generational step), the adapted model degrades at roughly the same rate as a non-adaptive baseline, just delayed by one adaptation cycle — requiring periodic re-adaptation whose long-run cost approaches that of full retraining.
- **10-sample floor:** The "minimal samples" claim is validated down to 10 labeled post-drift examples; below this threshold (e.g., a zero-day family with only 1–3 confirmed post-drift samples), the approach degrades to standard retraining behavior, offering no measurable adaptation advantage.
- **Analyst labeling bottleneck:** Obtaining even 10 labeled post-drift samples requires a human expert to examine and classify novel binaries — a real operational overhead that creates a re-adaptation delay in practice, particularly for fast-moving campaigns where the attacker produces new variants faster than analysts can label them.
- **Windows PE binary only:** The GCN-on-CFG representation is specific to executable PE files. The methodology does not extend without full reimplementation to fileless malware (memory-resident shellcode), script-based attacks (PowerShell, JavaScript droppers), or cross-platform formats (APK, ELF).
- **BODMAS temporal scope:** The primary dataset covers Oct 2019–Sep 2020. Malware evolution patterns since then — particularly prolific ransomware operations, LLM-assisted packing, and supply-chain attack vectors (2021–2024) — exhibit drift characteristics not represented in the evaluation, meaning reported F1 improvements may not reflect performance on current threat landscapes.

**Discussion Questions:**

- **Q: How does adversarial domain adaptation differ from standard fine-tuning or data augmentation for handling concept drift, and why does the difference matter?**  
  Standard fine-tuning updates all model parameters toward post-drift patterns, risking catastrophic forgetting of pre-drift patterns that still apply; standard augmentation adds post-drift samples without enforcing any structural constraint on what the model learns. Adversarial domain adaptation enforces a specific invariance: the feature extractor is jointly trained to minimize malware classification loss and maximize confusion in the domain discriminator — forcing it to produce representations where pre-drift and post-drift samples are indistinguishable. This means the model retains features that carry malicious signal across both periods, rather than over-fitting to temporal markers of either period.

- **Q: The "minimal samples" claim centers on 10 labeled post-drift examples. How sensitive is the reported F1 improvement to this specific number?**  
  The paper includes an ablation across sample budgets (5, 10, 25, 50 labeled samples); the main gains appear at 10 and plateau around 25–50. At 5 samples, improvement is marginal for high-severity drift scenarios. So "10" is a practical sweet spot chosen for presentation, not a fundamental threshold — the actual minimum depends on drift severity and the number of novel post-drift families. In deployment, if a new family appears with only 2–3 confirmed samples, the approach degrades to essentially standard retraining behavior.

- **Q: The approach requires a human analyst to label 10 post-drift samples. For a fast-moving campaign where the attacker releases new variants daily, how would you operationalize this?**  
  The key tension is that active learning selects samples for labeling based on model uncertainty, but labeling takes analyst time that creates adaptation lag. One operational mitigation is to use semi-automated labeling: run the 10 candidate samples through an ensemble of sandboxes and existing AV engines to produce a preliminary label, then route only the high-uncertainty subset to a human analyst. The paper's "minimal samples" contribution reduces the labeling burden relative to full retraining, but does not eliminate it — the approach assumes a human is in the loop at some periodic cadence.

**Relevance to TLScope (WWW '24):** TLS server configurations, certificates, and stack behaviors evolve over time. Drift-invariant feature learning helps TLScope's classifiers remain accurate as both benign and malicious TLS fingerprints shift. When retraining on new malicious servers, TLScope must identify which TLS characteristics remain reliable discriminators across malware generations — stable features (e.g., certain certificate patterns) vs. transient ones (e.g., specific cipher suite selections that rotate). GNN-based structural modeling could capture persistent botnet infrastructure patterns beyond per-session TLS variability.

**Relevance to NetScan Thesis:** The thesis directly observes concept drift in action through temporal tracking: as providers update their models and threat feeds, the classification of the same IP can change over time. IPs disappear from feeds not only because the threat is gone, but because the feed's concept of "malicious" has drifted. The paper's evaluation methodology — using real-world security company databases updated daily — mirrors the thesis's data collection exactly. The distinction between "pre-drift" stable features and "post-drift" unstable features maps to the thesis's analysis of which provider classifications are temporally stable (persistent threat lifecycle) vs. transient (drift-driven classification churn).

---

## NDSS 2024

### Low-Quality Training Data Only? A Robust Framework for Detecting Encrypted Malicious Network Traffic
<!-- 
  https://www.ndss-symposium.org/ndss-paper/low-quality-training-data-only-a-robust-framework-for-detecting-encrypted-malicious-network-traffic
  New method for AI-based detection of malicious network traffic

  @inproceedings{qing2024rapier,
   author    = {Yuqi Qing and Qilei Yin and Xinhao Deng and Yihao Chen and Zhuotao Liu and Kun Sun and Ke Xu and Jia Zhang and Qi Li},
   title     = {Low-Quality Training Data Only? {A} Robust Framework for Detecting Encrypted Malicious Network Traffic},
   booktitle = {31st Annual Network and Distributed System Security Symposium, {NDSS} 2024, San Diego, California, USA, February 26 - March 1, 2024},
   publisher = {The Internet Society},
   year      = {2024},
   url       = {https://www.ndss-symposium.org/ndss-paper/low-quality-training-data-only-a-robust-framework-for-detecting-encrypted-malicious-network-traffic/}
  }
  -->

**Authors:** Yuqi Qing, Qilei Yin, Xinhao Deng, Yihao Chen, Zhuotao Liu (Tsinghua University), Kun Sun (George Mason University), Ke Xu, Jia Zhang, Qi Li

**Problem Definition:** RAPIER addresses detecting malicious encrypted traffic when training data is inherently low-quality:

- Insufficient amounts of encrypted malicious data
- Incorrect labels (label noise up to 45%)
- Continuously evolving malware creating distribution shifts
- Imbalanced datasets (most traffic is benign)

**Core Insight:** RAPIER leverages a fundamental distribution observation:

- **Normal network traffic** is tightly distributed in a specific region of feature space (concentrated, predictable patterns)
- **Malicious traffic** is scattered across the entire feature space (varied attack patterns, diverse delivery methods)
- This distribution difference enables data augmentation and robust learning even under high label noise

**Technical Components:**

1. **Data Preprocessing Modules:**
   - Feature extraction from encrypted traffic without decryption: packet inter-arrival times, packet size sequences, burst patterns, TLS handshake metadata (cipher suite, SNI presence, certificate fields)
   - Automatic label noise correction pipeline: each sample receives a confidence score from an ensemble of weak classifiers; samples with confidence below a threshold are re-examined via statistical outlier detection (comparing the sample's neighborhood distribution); labels are iteratively refined over multiple rounds until confidence converges

2. **Density-Based Augmentation:**
   - Partitions feature space into high-density (well-represented) and low-density (underrepresented) regions using k-nearest-neighbor density estimation
   - Generates synthetic malicious traffic samples in low-density regions via linear interpolation between nearby confirmed-malicious samples (SMOTE-like, constrained to preserve realistic traffic structure)
   - Augmentation is targeted: only low-density malicious regions receive new synthetic samples, avoiding over-augmentation of already-well-represented classes

3. **Robust Training:**
   - Sample reweighting: confident-label samples contribute full gradient, low-confidence samples contribute reduced gradient proportional to confidence score
   - Curriculum learning: training begins on high-confidence easy samples and progressively incorporates harder (low-confidence) samples as the model stabilizes
   - Ensemble methods: multiple base classifiers trained on bootstrapped subsets; final prediction is ensemble majority vote, improving stability on noisy labels

**Experimental Results:**

| Dataset               | F1 Score  | Improvement over Baseline |
|-----------------------|-----------|---------------------------|
| Public dataset 1      | 0.770     | +352.6%                   |
| Public dataset 2      | 0.776     | +284.3%                   |
| Combined              | 0.855     | +214.9%                   |
| Real-world enterprise | 0.773     | +272.5%                   |

Results achieved with only 1,000 samples and 45% label noise.

**Detailed Methodology Notes:**

- **Feature extraction:** Packet-level features (inter-arrival times, payload length sequences, TCP flag distribution), flow-level aggregates (total bytes, packet count, duration, bytes-per-second), and TLS metadata (cipher suite negotiated, SNI presence, session ticket presence, certificate chain depth) — extracted from raw packet captures without payload decryption.
- **Label noise correction pipeline:** A bootstrap ensemble of weak classifiers (random forests on subsampled training sets) produces per-sample confidence scores; samples with high inter-classifier variance (disagreement across bootstrap models) are flagged. For flagged samples, statistical neighborhood analysis compares the sample's k-NN label distribution against the assigned label; labels are iteratively revised until the ensemble confidence converges. Validated up to 45% injected noise.
- **Density estimation and augmentation:** K-nearest-neighbor density is estimated per region of feature space; malicious samples in low-density regions are identified. Augmentation applies constrained SMOTE-style linear interpolation between the k nearest confirmed-malicious neighbors, respecting feature range bounds and avoiding extrapolation.
- **Curriculum learning schedule:** Phase 1 trains on high-confidence labeled samples only; phase 2 progressively admits lower-confidence samples once the model has stabilized, with sample weights scaling inversely with confidence score during combined-phase training.
- **Ensemble final model:** Multiple base classifiers (gradient-boosted trees) trained on bootstrapped subsets; final prediction is majority-vote ensemble, improving stability when individual classifiers encounter noisy samples.
- **Datasets:** Two public encrypted traffic datasets (ISCXVPN2016 and CIC-IDS) plus one real-world enterprise network capture; total training set of 1,000 samples with up to 45% artificially injected label noise.

**Limitations:**

- **Core distribution assumption fails for APTs:** The paper's central claim — malicious traffic is "scattered" while benign traffic is "concentrated" — is validated on common malware (botnet C2, ransomware, port scanners). Advanced Persistent Threat (APT) traffic is designed to blend into normal patterns, producing a concentrated malicious distribution that invalidates the augmentation strategy and likely causes the density-based approach to classify APT traffic as low-confidence benign.
- **Systematic label noise not correctable:** The noise correction assumes labels are randomly noisy. If a specific provider or labeling pipeline consistently misclassifies a category of attack (e.g., a CDN-hosted C2 that every AV vendor misses), the bias appears as a confident consistent label — the correction algorithm reinforces the wrong label rather than correcting it.
- **Non-physical synthetic traffic:** Linear interpolation between real flow records generates flows with averaged packet inter-arrival times, sizes, and flag distributions that may not correspond to any real network stack behavior. An adversary who fingerprints the augmented region can craft traffic to blend in with synthetically populated benign-looking space.
- **1,000-sample floor not validated below:** The paper's evaluation starts at 1,000 training samples. For genuinely novel attack vectors seen for the first time (10–50 confirmed instances), RAPIER has no validated behavior and likely falls back to high-uncertainty estimates with no density signal to guide augmentation.
- **45% noise ceiling:** Label noise correction was validated up to 45% injected noise; beyond this (which can occur when threat feeds are heavily contaminated or when emerging families have no consensus labels across providers), correction convergence is not guaranteed and the curriculum scheduling may destabilize training.
- **Static feature schema:** RAPIER uses a fixed feature extraction schema; when novel attack types produce traffic outside the observed feature distribution (e.g., QUIC-based C2 if the extractor was designed around TCP flows), the low-density regions identified may not correspond to the actual discriminating features of the new attack type.

**Discussion Questions:**

- **Q: The core claim is that malicious traffic is "scattered" while benign traffic is "concentrated" in feature space. How was this verified, and could it reverse as malware evolves?**  
  The paper verifies this empirically on the specific datasets used (CIC-IDS, ISCXVPN). Benign traffic clusters tightly because it represents a small set of well-defined application protocols with predictable flow statistics; malicious traffic spans a broader region because it includes diverse attack types with varied delivery mechanisms. This property could degrade if the malware landscape homogenizes around a dominant C2 framework (e.g., if 90% of malware uses one off-the-shelf toolkit, malicious traffic becomes as concentrated as benign traffic). Advanced Persistent Threat traffic that deliberately mimics benign application behavior would produce a concentrated malicious cluster, inverting the core assumption.

- **Q: RAPIER achieves F1 of 0.770 on the first public dataset. Is that actually strong given the problem?**  
  In absolute terms, 0.770 F1 would be borderline for production deployment — most operational encrypted traffic classifiers require F1 > 0.90 to maintain acceptable false positive rates at scale. The number is contextually strong because it was achieved under 45% label noise and a 1,000-sample constraint where baseline methods achieve F1 ≈ 0.17–0.27. RAPIER's contribution is robustness under degraded data conditions, not raw performance; the claim is not "best classifier" but "best classifier when data quality is poor."

- **Q: How does RAPIER's label noise correction handle systematic bias — a specific provider that consistently misclassifies a particular attack type?**  
  It doesn't. The correction pipeline detects uncertainty by measuring inter-classifier disagreement across bootstrap models; systematic bias appears as consistently labeled samples (all classifiers agree on the same label, even if wrong), so confidence is high and the label is not revised. This is directly applicable to the thesis: if a specific feed (e.g., Cinsscore) consistently misses a category of TLScope-identified IPs, RAPIER's correction would preserve those wrong labels rather than flagging them as noise.

**Relevance to TLScope (WWW '24):** RAPIER's approaches to noisy, low-quality labels map directly to TLS-based labeling uncertainty — imperfect public blacklists and noisy threat feeds form the ground truth for TLScope's classifier training. Robust label correction and density-aware augmentation can strengthen TLS classifier training when ground truth is uncertain. Specific applications:

- Treat provider disagreements as label noise (confidence scoring)
- Use spatial distribution analysis to detect outlier IPs (scatter vs. cluster pattern)
- Augment dataset with synthetic examples in underrepresented regions (new ASNs, emerging geographic areas)
- Build ensemble classifier combining provider predictions with uncertainty quantification

**Relevance to NetScan Thesis:** The thesis directly documents the label noise problem RAPIER addresses: six providers disagree on whether a given TLScope-identified IP is malicious, producing a noisy multi-label dataset. RAPIER's core observation is directly testable in the thesis data: if an IP is flagged by most providers, it likely sits in a dense malicious cluster (high confidence signal); if only one provider flags it, it likely sits in a sparse region (potential noise). This gives a principled interpretation for the thesis's provider agreement patterns — consensus flags are likely genuine threats, isolated single-provider flags warrant scrutiny.

---

## USENIX Security 2024 (Fall)

### 6Sense: Internet-Wide IPv6 Scanning and its Security Applications
<!-- 
  https://www.usenix.org/conference/usenixsecurity24/presentation/williams
  Only mention as "sibling" project !!!

  @inproceedings {298086,
   author = {Grant Williams and Mert Erdemir and Amanda Hsu and Shraddha Bhat and Abhishek Bhaskar and Frank Li and Paul Pearce},
   title = {6Sense: {Internet-Wide} {IPv6} Scanning and its Security Applications},
   booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
   year = {2024},
   isbn = {978-1-939133-44-1},
   address = {Philadelphia, PA},
   pages = {2281--2298},
   url = {https://www.usenix.org/conference/usenixsecurity24/presentation/williams},
   publisher = {USENIX Association},
   month = aug
  }
  -->

**Authors:** Grant Williams, Mert Erdemir, Amanda Hsu, Shraddha Bhat, Abhishek Bhaskar, Frank Li, Paul Pearce (Georgia Institute of Technology)

**Technical Challenge:** The IPv6 address space (2^128 ≈ 3.4 × 10^38 addresses) makes exhaustive scanning infeasible. Prior work attempted generative approaches — entropy-based methods (6Gen, Entropy/IP) that model the statistical distribution of known IPv6 addresses and sample from it, and GAN-based methods (6GAN) that generate address candidates. These approaches suffer from two problems: they over-sample densely-allocated address blocks (already well-known) while missing sparsely-allocated but active regions, and they cannot adapt to the structure of address assignments they have not yet observed. 6Sense uses reinforcement learning to make IPv6 scanning tractable at internet scale.

**Core Innovation — Reinforcement Learning Approach:**

1. **State Space:** IPv6 address space abstracted into segments (Allocation + SSID + Lower-64bit)
2. **Action Space:** Choosing which segments to scan based on discovery likelihood
3. **Reward Function:** Discovering new IPv6 addresses and end-site assignments
4. **Agent Learning:** Deep Q-learning to iteratively reduce the scannable subspace

**Key Results:**

- Tens of millions of IPv6 hosts discovered
- 3.6× more hosts than prior generative approaches
- 4× more end-site assignments (subnets containing active hosts)
- More diverse ASN coverage

**Security Applications Demonstrated:**

- TLS certificate analysis unique to IPv6 infrastructure
- Open port and security-sensitive service survey
- CVE identification and vulnerability correlation
- Network topology analysis

**Evaluation Framework:** Three metrics for internet scanning quality: **Generality** (works across network types), **Diversity** (coverage across geographies/networks), **Correctness** (low false positive rate). These apply to any scanning-based threat intelligence system.

**Detailed Methodology Notes:**

- **State space construction:** The IPv6 address space is hierarchically partitioned: high-order bits identify RIR allocation blocks (from public BGP routing tables), middle bits identify SSID/subnet assignments, and the lower 64 bits are the interface identifier. The RL agent navigates this hierarchy, deciding which prefix segments to explore next.
- **RL formulation:** Deep Q-Network (DQN) with experience replay. State = current scan coverage statistics per prefix segment (hit rate, recency of discovery); action = which segment to probe next; reward = number of new active hosts discovered per probe batch (sparse reward encouraging exploration of new regions over re-scanning known ones).
- **Seed initialization:** The RL agent's initial state derives from passive data: Rapid7 FDNS (Forward DNS), BGP routing tables (IPv6 prefix advertisements from RouteViews/RIPE RIS), and IPv6 addresses extracted from Certificate Transparency logs. These passive sources provide the minimum viable starting distribution without requiring prior scan results.
- **Scanning infrastructure:** ICMPv6 echo requests sent at millions of packets/second (ZMap-equivalent for IPv6); rate limited per AS to avoid generating abuse complaints or triggering rate limiting at ISPs.
- **Baseline methods compared:** 6Gen (entropy-based generative model sampling from statistical distribution of known addresses), Entropy/IP (hierarchical probability model), and 6GAN (GAN-based address generation) — all generate address candidates from a learned distribution over known IPv6 addresses without adaptive feedback.

**Limitations:**

- **Seed set dependency:** The RL agent's initial state is built from passive sources that only cover IPv6 prefixes already observed in public DNS, BGP tables, or CT logs; IPv6 allocations that are active but entirely absent from all seed sources (e.g., enterprise-internal IPv6 ranges, newly provisioned RIR blocks with no DNS or CT presence) receive zero initial reward signal, leaving the agent no mechanism to bootstrap into completely dark regions.
- **Privacy and ethics of broad IPv6 scanning:** Unlike IPv4 addresses which typically identify organizational infrastructure, many IPv6 /64 subnets are assigned to individual residential users; scanning at this granularity probes end-user devices (home routers, personal computers, IoT devices) that receive unsolicited ICMPv6 probes — raising legal and privacy questions that the paper addresses only briefly in an ethics section.
- **Coverage bias toward high-density regions:** The reward function (new hosts discovered per probe) naturally drives the agent toward high-hit-rate regions (cloud datacenters, CDNs, large ISPs), replicating the same bias seen in generative baselines and underexploring genuinely sparse but active regions (small ISPs, residential IPv6 deployments).
- **Temporal staleness of learned policy:** IPv6 assignment patterns change continuously as RIRs issue new allocations and ISPs deploy new subnets; the trained DQN policy encodes a snapshot of the address topology at training time and must be periodically retrained to remain accurate — the paper does not characterize how quickly the policy degrades.
- **No ground truth for completeness:** Unlike IPv4 (where full-scan coverage can be approximately verified), there is no ground truth for the total number of active IPv6 hosts; the "3.6× more hosts than baselines" metric measures relative improvement over other methods, not absolute completeness of the internet-wide scan.
- **DQN training reproducibility:** Deep RL is sensitive to hyperparameter choices, random seeds, and reward shaping; the paper does not provide sufficient implementation details (exact training duration, network architecture depth, discount factor, experience replay buffer size) for independent reproduction of the reported host-discovery numbers.

**Discussion Questions:**

- **Q: The RL agent is rewarded for discovering new hosts. Doesn't this bias the agent toward high-density regions (cloud datacenters, CDNs) rather than genuine exploration of dark address space?**  
  Yes — this is the core coverage bias. The sparse-reward signal drives the agent toward high-hit-rate regions because that maximizes cumulative reward, replicating the same coverage bias seen in the generative baselines the paper criticizes. The paper partially addresses this with epsilon-greedy exploration and entropy regularization in the reward function, but the agent still converges toward known-allocation regions. The "3.6× more hosts" result reflects efficient navigation within known-allocation space, not necessarily better coverage of genuinely dark regions.

- **Q: The paper claims broader diversity than generative baselines. What metric operationalizes "diversity," and is it actually the right metric for security applications?**  
  Diversity is measured as coverage of distinct ASNs and /24 prefixes discovered. This is a reasonable proxy for geographic and organizational breadth, but for security applications the relevant diversity is coverage of *malicious* infrastructure — which may be concentrated in a small number of ASNs (bulletproof hosters, VPS providers favored by attackers). An RL agent maximizing ASN diversity will spend effort on residential and enterprise IPv6 assignments that are less security-relevant, rather than exhaustively covering the dozen ASNs where 80% of malicious IPv6 hosting occurs.

- **Q: 6Sense scans residential IPv6 addresses. How does this interact with privacy expectations, and what ethical constraints should govern internet-wide scanning research?**  
  The paper includes an IRB-approved ethics protocol using ICMPv6 echo (the least-intrusive probe type) at throttled rates. The unresolved tension is that IRB approval at the researchers' institution does not bind the regulatory frameworks in other jurisdictions — GDPR, for example, treats IP address probing of EU residents as personal data processing that may require per-jurisdiction authorization. The broader issue for internet scanning research is that there is no community-wide standard for what constitutes acceptable scanning ethics, meaning practices that are IRB-approved in the US may be legally or ethically problematic elsewhere.

**Relevance to TLScope (WWW '24):** 6Sense is a sibling project to TLScope — both perform internet-wide active scanning, but 6Sense targets IPv6 while TLScope focuses on IPv4. 6Sense's reinforcement learning approach for target selection could optimize which IPs TLScope prioritizes for repeated scanning; its TLS certificate analysis complements TLScope's fingerprinting; and its generality/diversity/correctness evaluation framework can benchmark TLScope's coverage.

**Relevance to NetScan Thesis:** The thesis currently tracks only IPv4 addresses (TLScope's output). 6Sense establishes the groundwork for a future IPv6 extension: as IPv6 adoption grows, malicious infrastructure will migrate to IPv6 addresses that current public feeds may not cover. The thesis's provider comparison methodology would apply directly to IPv6 indicators — and 6Sense's work suggests public feeds currently lag far behind on IPv6 coverage, meaning the detection lag observed for IPv4 would likely be even larger for IPv6. As a sibling active-scanning project, 6Sense validates the broader approach of treating active scanning as the ground truth against which public feed coverage is measured.

**Future Integration Priority:**

1. Current IPv4 threat tracking (TLScope + NetScan Phase 1)
2. IPv6 adoption monitoring — tracking when malicious infrastructure migrates to IPv6
3. IPv6 threat indicator tracking extension (Phase 2)

---

### Learning with Semantics: Towards a Semantics-Aware Routing Anomaly Detection System (BEAM)
<!-- 
  https://www.usenix.org/conference/usenixsecurity24/presentation/chen-yihao

  @inproceedings {298068,
   author = {Yihao Chen and Qilei Yin and Qi Li and Zhuotao Liu and Ke Xu and Yi Xu and Mingwei Xu and Ziqian Liu and Jianping Wu},
   title = {Learning with Semantics: Towards a {Semantics-Aware} Routing Anomaly Detection System},
   booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
   year = {2024},
   isbn = {978-1-939133-44-1},
   address = {Philadelphia, PA},
   pages = {5143--5160},
   url = {https://www.usenix.org/conference/usenixsecurity24/presentation/chen-yihao},
   publisher = {USENIX Association},
   month = aug
  }
  -->

**Authors:** Yihao Chen, Qilei Yin, Qi Li, Zhuotao Liu, Ke Xu, Yi Xu, Mingwei Xu, Ziqian Liu, Jianping Wu (Tsinghua University and collaborators)

**Awards:** Distinguished Paper Award + 2024 Internet Defense Prize

**Problem Context:** BGP routing anomalies (hijacking, misconfiguration, equipment failure, state-sponsored interference) require automated high-fidelity detection. Prior ML approaches suffer from high labeling overhead, uninterpretable results, and high false alarm rates.

**BGP Background:** BGP (Border Gateway Protocol) is the inter-domain routing protocol that controls how IP traffic is directed between the ~75,000 Autonomous Systems (ASes) on the internet. Each AS advertises its reachable IP prefixes to neighbors. BGP follows the Gao-Rexford model: routing policy is shaped by business relationships — a provider AS routes traffic for its customer ASes (for payment), and peer ASes route traffic for each other (settlement-free). These economic relationships mean each AS has a stable "routing role": a provider sends traffic toward customers, a customer sends traffic toward providers, and a peer only sends traffic within the peering agreement. Anomalies — BGP hijacking, route leaks, misconfigurations — cause an AS to temporarily violate its routing role.

**BEAM Technical Innovation:**

1. **Network Representation Learning:** Each AS has a unique "routing role" embedding learned from its BGP announcement history, capturing: function (provider/customer/peer), degree of connectivity (transit hub vs. stub), traffic pattern consistency (stable vs. volatile), and geographical position in the internet topology

2. **Semantic Incorporation:** BGP semantics (Gao-Rexford relationship types, valley-free routing constraints, AS-path length norms) are embedded as constraints on the representation learning — the model cannot learn role embeddings that violate known economic relationship rules

3. **Anomaly Detection:** Normal = AS maintains consistent routing role over time; Anomaly = unexpected routing role change upon receiving new route announcements (e.g., a customer AS suddenly announcing routes normally advertised by a provider)

**Experimental Validation:**

- 18 real-world RouteViews datasets, over 11 billion route announcement records
- False alarm rate: ≤ 5 per 180 million announcements
- Real-world ISP deployment: 497 true anomalies in one month; 1.65 false alarms per day (production-ready)
- Minimal human labeling required; interpretable results (routing role provides explanation)

**Detailed Methodology Notes:**

- **Data source:** RouteViews and RIPE RIS BGP monitors; over 11 billion route announcement records spanning multiple years, covering approximately 75,000 ASes globally. Each AS's BGP announcement history is the primary training signal.
- **Role embedding learning:** Each AS is assigned a "routing role vector" learned by a representation model that encodes: business relationship type (provider/customer/peer, derived from the Gao-Rexford model applied to AS-path characteristics), degree of connectivity (transit hub vs. stub AS), traffic pattern consistency over time, and geographic position in the topology. Role vectors are learned via contrastive learning — pairs of ASes with known-similar roles are pulled together in embedding space.
- **Semantic constraints:** The Gao-Rexford routing policy rules are encoded as hard constraints during training — an AS cannot be assigned a role embedding that would require it to forward traffic in a valley-free-violating direction. This prevents the model from learning representations that are predictive but physically impossible.
- **Anomaly detection:** At inference time, a new route announcement is scored by how much it shifts the announcing AS's routing role vector from its stable historical baseline. A Mahalanobis distance threshold on the role vector change triggers an alert. The threshold is tuned on the RouteViews validation split to minimize false positives.
- **Evaluation datasets:** 18 RouteViews datasets with labeled real-world routing anomalies (BGP hijacks, route leaks, misconfiguration events identified in post-hoc analysis); plus one production ISP deployment over one month.

**Limitations:**

- **Training-period anomaly contamination:** BEAM learns "normal routing role" from historical BGP data under the assumption that the training window is anomaly-free. Significant historical routing events during training (e.g., a large-scale BGP hijacking campaign or a major ISP misconfiguration) can corrupt the normal role baseline, causing BEAM to learn anomalous behavior as normal and then fail to flag it in the future.
- **New AS bootstrapping problem:** Role embeddings are learned from BGP announcement history; newly registered ASes and ASes that have undergone major topology changes (acquisitions, peering agreement renegotiations, or re-numbering events) lack sufficient history for reliable role learning — BEAM cannot classify their behavior until a training history accumulates, leaving a blind spot for exactly the ASes most often associated with abuse infrastructure.
- **Legitimate topology changes trigger false positives:** Infrastructure events that are normal business operations — a Tier-1 ISP renegotiating a peering agreement, a CDN expanding anycast presence, an enterprise AS adding new upstream providers — produce routing role changes that are indistinguishable from route leaks or hijacks at the routing announcement level. The production deployment of 1.65 false alarms per day represents a non-trivial analyst triage burden.
- **BGP monitoring coverage bias:** RouteViews and RIPE RIS provide good coverage of North America and Europe but sparse coverage of networks in Southeast Asia, Africa, and parts of Latin America. Routing anomalies in undermonitored regions may be missed entirely or mischaracterized due to incomplete announcement visibility.
- **Gao-Rexford model as a hard constraint:** The semantic constraints assume all BGP routing relationships fit cleanly into the provider/customer/peer taxonomy. In practice, "partial transit," "paid peering," and "settlement-free-with-exceptions" arrangements exist that do not fit these categories — BEAM may classify legitimate policy routing as anomalous when routing behavior violates the assumed business-relationship model.
- **Attribution gap:** BEAM detects routing anomalies but cannot distinguish between a deliberate BGP hijack, an operator configuration error, a software bug, and a scheduled policy change — all of which produce the same routing role disruption signal. Post-detection forensic analysis outside BEAM's scope is required to determine intent and appropriate response.

**Discussion Questions:**

- **Q: BEAM embeds BGP semantics as hard constraints during training. What happens for ASes whose routing relationships don't cleanly fit the Gao-Rexford provider/customer/peer taxonomy?**  
  The Gao-Rexford model covers roughly 97%+ of inter-AS traffic volume, so the error rate from misclassified edge cases is practically small. However, "partial transit," paid peering, and intra-organization sibling AS relationships all involve routing behavior that violates valley-free constraints in the model's terms but is completely legitimate. For these ASes, BEAM learns a representation that conflicts with its semantic constraints, producing ambiguous role embeddings that may generate spurious anomaly scores when the AS routes normally. The production deployment's 1.65 false alarms per day likely includes some of these edge cases.

- **Q: BEAM requires a clean training window. How do you validate that your training data was anomaly-free, given that that's exactly what BEAM is supposed to detect?**  
  This is a bootstrapping problem with no clean solution. The paper's approach is to use a training window that was validated post-hoc against external BGP incident reports (BGPstream, RIPE NCC routing anomaly databases). For a new deployment without prior ground truth, one practical approach is to train on multiple independent candidate windows and compare the resulting anomaly scores on a held-out validation period — if the trained models agree on which events are anomalous, the training windows were likely clean. But this doesn't eliminate the possibility that a systematic anomaly (e.g., an ongoing state-sponsored hijacking campaign) was present in all training windows.

- **Q: The thesis wants to apply BEAM-style role consistency to IP-level provider flags. What is the minimum dataset size needed to make this approach statistically valid?**  
  BEAM's role embeddings are learned from 11 billion BGP announcements; the thesis tracks thousands of IPs across 6 providers for 1–2 months. The sample sizes are orders of magnitude different. A BEAM-style approach applied to the thesis data would need to define a simpler "threat role" model — probably a cluster over (which providers flag this IP, over what time window) rather than a full embedding learned from BGP-scale data. With 2,400 IPs and 6 providers tracked daily over 60 days, you'd have roughly 864,000 IP-provider-day observations — sufficient for a k-means clustering over simple flag patterns, but not for the deep role-embedding approach BEAM uses.

**Relevance to TLScope (WWW '24):** BEAM's semantic role learning at the AS level offers contextual features that can augment TLS fingerprints — improving attribution and helping distinguish malicious server deployments from benign infrastructure co-located in the same AS. Understanding AS-level routing behavior (provider/customer/peer role, connectivity stability) provides additional context for whether an IP's TLS behavior is anomalous relative to its infrastructure role.

**Relevance to NetScan Thesis:** BEAM's "routing role consistency" concept has a direct analogue in the thesis: each IP maintains a "threat role" across providers over time. Normal evolution = IP remains consistently flagged by the same providers as the threat gradually resolves. Anomaly = unexpected change in which providers flag an IP (sudden appearance or disappearance not explained by the threat lifecycle).

BEAM's methodology translates directly:

| BEAM                                    | NetScan Thesis                                         |
|-----------------------------------------|--------------------------------------------------------|
| Routing role per AS                     | Threat classification pattern per IP across providers  |
| Role consistency over time              | Provider agreement stability                           |
| Routing role churn = anomaly            | Unexpected provider reclassification = signal vs. noise|
| ≤5 false alarms per 180M announcements  | High-confidence provider disagreement detection        |

Concrete examples:

- **Normal pattern:** IP gradually unflagged by fewer providers over 2 months as botnet is dismantled (predictable role churn)
- **Anomalous pattern:** IP suddenly flagged only by Cinsscore — indicates potential misconfiguration, isolated detection, or feed-specific noise
- **Transition:** IP disappears from all feeds simultaneously — likely infrastructure takedown event

BEAM-like role consistency scoring could automate the distinction between genuine threat lifecycle events and provider classification noise in the thesis's temporal data.

---

### CalcuLatency: Leveraging Cross-Layer Network Latency Measurements to Detect Proxy-Enabled Abuse
<!-- 
  https://www.usenix.org/conference/usenixsecurity24/presentation/ramesh
  Extra property for model to access ???

  @inproceedings {298062,
   author = {Reethika Ramesh and Philipp Winter and Sam Korman and Roya Ensafi},
   title = {{CalcuLatency}: Leveraging {Cross-Layer} Network Latency Measurements to Detect {Proxy-Enabled} Abuse},
   booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
   year = {2024},
   isbn = {978-1-939133-44-1},
   address = {Philadelphia, PA},
   pages = {2263--2280},
   url = {https://www.usenix.org/conference/usenixsecurity24/presentation/ramesh},
   publisher = {USENIX Association},
   month = aug
  }
  -->

**Authors:** Reethika Ramesh, Philipp Winter, Sam Korman, Roya Ensafi (University of Michigan)

**Problem Context:** A new class of platforms (e.g., decentralized bandwidth-sharing apps, location-verified reward programs) pays users based on their geographic location and network participation. Fraudsters abuse these systems using VPN/proxy stacks to appear as many distinct users in many locations — earning disproportionate rewards at scale with automated infrastructure. CalcuLatency addresses a specific technical challenge: detecting this proxy use without requiring client-side instrumentation or content inspection, maintaining user privacy while still enabling fraud detection.

**Technical Innovation:** Any proxy or VPN insert an extra network hop between the client and server. This hop is invisible at the application layer (the client claims to be at location X) but leaves a measurable latency signature: the application-layer RTT (how long the server perceives the client request to take) differs from the network-layer RTT (how long the IP-level round-trip actually takes). CalcuLatency exploits this physics-level constraint — proxies cannot forge network latency, only application-layer metadata.

**Four Measurement Techniques:**

1. **TCP Handshake Timing:** Extra network hop from proxy increases handshake completion variance
2. **DNS Query Timing:** Proxy may use different DNS infrastructure (different recursive resolver)
3. **ICMP Timestamping:** Cross-layer timestamp comparison (requires endpoint permission)
4. **Application-specific Probes:** HTTP HEAD request timing vs. actual data retrieval delta

Four measurements treated as independent signals; combined for improved accuracy. Deployed as open-source with minimal privacy impact.

**Detailed Methodology Notes:**

- **TCP handshake timing (Technique 1):** Compares the SYN-ACK RTT (network layer) against the time until the TLS ClientHello response is received (application layer); the delta between these two quantities reveals the proxy's forwarding overhead and the physical distance from proxy to the destination server. A legitimate direct connection should produce a near-zero delta; a proxy inserts a measurable gap.
- **DNS query timing (Technique 2):** Queries the platform's recommended DNS resolver and compares resolver identity and observed latency against the geolocation claim in the client's authentication token; inconsistency between the claimed geographic location and the DNS recursive resolver's observed location is a secondary signal (a client in London but using a San Francisco-local resolver is suspicious).
- **Application-layer probe (Technique 4):** A dummy HTTP HEAD request that the proxy must forward is timed against a baseline direct connection; the HEAD timing delta isolates proxy forwarding latency independently of network path length.
- **Statistical classifier:** Multiple measurement samples per client session are collected to build a per-client latency distribution; a trained Random Forest classifier distinguishes proxied from direct clients using the joint distribution of all four timing signals, with cross-validation to set the decision threshold.
- **Ground truth construction:** Controlled testbed with the same physical machines connected both directly and through commercial VPN/proxy services (NordVPN, ExpressVPN, SOCKS5 proxies); measured deltas validated against known hop distances confirmed in traceroute.
- **Real deployment evaluation:** Tested on a live peer-to-peer bandwidth-sharing platform (users earn rewards for sharing bandwidth, and are paid per location); thousands of real users with known fraud/non-fraud status were used to validate the deployed classifier.

**Limitations:**

- **Geographic distance confounds:** A legitimate user far from the measurement server (e.g., a rural user in India connecting to a US-based platform) may exhibit latency variance comparable to a proxied connection, generating false positives without careful location-calibrated thresholds — the paper's single global threshold must be adjusted per geographic region to maintain a useful precision/recall tradeoff.
- **Adaptive adversary resistance:** A proxy operator aware of CalcuLatency can introduce artificial processing delays to match the expected direct-connection latency profile; though this increases the adversary's infrastructure cost and may degrade service quality, professional fraud-as-a-service operators who sell this capability at scale can absorb the cost.
- **ICMP timestamping requires cooperation:** Technique 3 requires the endpoint to respond to ICMP timestamp requests with its local clock value. Consumer firewalls and adversarial clients trivially block ICMP, making this technique unavailable in the highest-risk scenarios — the technique degrades gracefully to a three-signal classifier but with reduced accuracy.
- **IPv6 latency model unvalidated:** All evaluation was performed on IPv4 connections; IPv6 routing infrastructure, different AS-level path selection behavior, and the absence of IPv4-style NAT alter baseline latency profiles in ways that may require separate threshold calibration.
- **Proxy technology evolution:** Evaluated against VPN/SOCKS proxies available at publication time; newer privacy-preserving protocols (VLESS, Trojan, NaïveProxy, Shadowsocks-based stacks) specifically engineered to minimize observable latency footprints may not produce the same delta signatures.
- **Single-hop proxy assumption:** The technique is calibrated for detecting a single interposed proxy; multi-hop chains (user → proxy1 → proxy2 → destination) introduce compounding, potentially erratic latency that may saturate the detection signal or produce measurement artifacts the classifier was not trained to interpret.

**Discussion Questions:**

- **Q: The technique exploits a physics-level constraint — proxies cannot forge network latency. What's the minimum detectable latency delta above noise, and how does geographic distance affect it?**  
  The paper reports a minimum reliable delta of approximately 3–5ms in controlled experiments. Geographic distance is the primary confound: a legitimate user far from the measurement server (e.g., India connecting to a US platform) can exhibit RTT variance comparable to a proxied connection using a nearby proxy. The paper mitigates this by collecting multiple samples per session and using distribution-level statistics rather than single measurements, but at deltas below 5ms the false positive rate rises significantly regardless. Production deployment requires per-region threshold calibration, not a single global threshold.

- **Q: An adversary aware of CalcuLatency could add artificial processing delay to their proxy. What would be the operational cost and detectability of this countermeasure?**  
  Adding a fixed delay (e.g., 10ms) to all proxy-forwarded traffic would: elongate connection lifetimes (increasing bandwidth costs per fraud session), degrade perceived service quality for the fraud platform's users (making proxy-assisted connections appear slower), and create a suspicious constant-delay signature. A more sophisticated adversary would randomize delays per claimed location, requiring per-user models of expected round-trip time based on geolocation claim — which adds significant operational complexity. The cost is non-trivial but not prohibitive for professional fraud-as-a-service operations; it just shifts the detection target to anomalously uniform latency distributions.

- **Q: How would you validate CalcuLatency's false positive rate in a real deployment where some legitimate users genuinely use privacy-preserving VPNs?**  
  This is the key deployment tension: privacy VPN users are technically detected correctly by CalcuLatency but are not committing fraud. The paper's evaluation on a fraud platform doesn't need to distinguish these cases, but a general deployment must. The practical approach is to use CalcuLatency as one signal among several — correlating latency-detected proxies with behavioral anomalies (unusually high reward claim rate, device fingerprint inconsistencies, claim patterns inconsistent with the claimed location's time zone) before taking action. Latency detection alone shouldn't trigger enforcement; it should trigger elevated scrutiny.

**Relevance to TLScope (WWW '24):** Cross-layer latency signals provide orthogonal side-channel features complementing TLS fingerprints — helping detect proxy-enabled or obfuscated malicious servers that TLS-only features might miss. Different malicious infrastructure types exhibit characteristic latency patterns:

- **Professional malicious hosting:** Low latency variance (optimized infrastructure)
- **Botnet compromised machines:** High latency variance (consumer hardware)
- **Bulletproof hosting:** Multiple redundant paths creating latency anomalies
- **Scanning infrastructure:** Rapid host enumeration creates timing fingerprints

These patterns serve as a second dimension of server characterization orthogonal to TLS negotiation behavior.

**Relevance to NetScan Thesis:** Latency-based infrastructure clustering can explain correlated detection timing patterns in the thesis's data. If multiple TLScope-identified IPs share identical latency fingerprints, they likely originate from the same hosting provider — meaning they should exhibit similar detection lag across providers (same infrastructure = same threat profile = similar feed response time). When groups of IPs appear and disappear from feeds in synchrony, latency clustering can determine whether this reflects a shared infrastructure event (e.g., takedown) rather than independent per-IP assessments. This provides an additional axis for interpreting synchronized changes in the thesis's temporal graphs.

---

### Rethinking the Security Threats of Stale DNS Glue Records
<!-- 
  https://www.usenix.org/conference/usenixsecurity24/presentation/zhang-yunyi-rethinking
  Is there a way to access the "stale DNS glue records" property for our model?

  @inproceedings {298144,
   author = {Yunyi Zhang and Baojun Liu and Haixin Duan and Min Zhang and Xiang Li and Fan Shi and Chengxi Xu and Eihal Alowaisheq},
   title = {Rethinking the Security Threats of Stale {DNS} Glue Records},
   booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
   year = {2024},
   isbn = {978-1-939133-44-1},
   address = {Philadelphia, PA},
   pages = {1261--1277},
   url = {https://www.usenix.org/conference/usenixsecurity24/presentation/zhang-yunyi-rethinking},
   publisher = {USENIX Association},
   month = aug
  }
  -->

**Authors:** Yunyi Zhang (NUDT + Tsinghua University), Baojun Liu, Haixin Duan, Min Zhang, Xiang Li, Fan Shi, Chengxi Xu, Eihal Alowaisheq

**DNS Architecture Background:** Glue records are A/AAAA records that the parent zone (e.g., `.com`) includes in delegation responses to provide the IP addresses of a child zone's authoritative nameservers (e.g., `ns1.example.com`). They exist to solve the DNS bootstrap problem: you cannot resolve `ns1.example.com`'s IP address without already knowing which nameserver serves `example.com` — which requires knowing `ns1.example.com`'s IP. When a domain owner migrates their nameserver to a new IP, they must update: (1) the nameserver's own A record, and (2) the glue record in the parent zone. The parent zone update requires manual interaction with the registrar and is frequently missed or delayed. Resolvers vary in how strictly they validate glue records: some check that the glue IP matches the authoritative response (strict), while others use any cached glue without re-validation (lenient), making them vulnerable.

**Key Findings:**

- 23.18% of glue records across 1,096 TLDs are outdated (authoritative IP no longer matches registered IP)
- Over 193,558 exploitable stale glue records identified; over 6 million domains at risk
- 90% of global open resolvers use unvalidated and outdated glue records
- Affected providers: OpenDNS (Cisco), AliDNS (Alibaba), plus others

**Threat Model:**

1. **Large-Scale Domain Hijacking:** Register malicious nameserver with IP matching stale glue → resolvers directed to attacker's nameserver → DNS hijacking for millions of clients
2. **Denial-of-Service:** Cause resolvers to query non-existent or victim servers at scale
3. **Man-in-the-Middle:** Stale glue + compromised network segment = traffic interception

**Responsible Disclosure:** Microsoft DNS, PowerDNS, OpenDNS, and Alibaba Cloud DNS acknowledged vulnerabilities and deployed mitigations.

**Detailed Methodology Notes:**

- **Measurement scope:** Scanned the zone files of 1,096 TLDs (gTLDs and major ccTLDs with publicly accessible zone files); extracted all NS delegation records and associated glue records. Cross-referenced each glue IP against the current authoritative A record served by the nameserver itself to detect mismatches.
- **Staleness classification:** A glue record is classified as stale if the IP in the parent zone's glue record differs from the IP the nameserver's own authoritative zone serves for its hostname. Staleness is categorized as: (1) the old IP is unallocated/unrouted (immediately exploitable), (2) the old IP is allocated but unresponsive (exploitable via registration), or (3) the old IP responds but is a different organization's server (already potentially hijacked).
- **Resolver validation survey:** The authors tested the 20,000 most-queried open DNS resolvers (from CAIDA data) with a crafted query sequence that presents a valid domain with mismatching glue and authoritative records; resolvers that use the unchecked glue are classified as "lenient," those that re-query the authoritative server as "strict."
- **Exploitation validation:** Proof-of-concept attacks were conducted in a controlled environment — the authors registered a domain with an IP matching a known stale glue record, confirmed that lenient resolvers directed queries to their controlled server, and verified they could respond authoritatively to DNS queries for the hijacked domain.
- **Scope of affected domains:** From the 193,558 exploitable stale glue records, domain enumeration via NS record lookups revealed over 6 million second-level domains whose DNS resolution chains pass through the exploitable nameservers.

**Limitations:**

- **Point-in-time measurement:** Staleness was measured at a single snapshot across the surveyed TLDs; glue records can be updated at any time by domain operators, meaning the 23.18% staleness rate reflects a specific moment and the actual rate at time of reading may differ. The paper does not characterize how long stale records persist on average (i.e., whether DNS operators fix them quickly or leave them indefinitely).
- **Conservative exploitability definition:** The paper classifies a record as exploitable only when the stale IP is currently unallocated or re-registerable; IPs that are allocated but belong to cloud providers (AWS, Azure, GCP elastic IPs) can be acquired by any customer and represent a large class of potentially exploitable stale records that the paper's count may understate.
- **Restricted TLD coverage:** Measurement covers only TLDs with publicly accessible zone files (ICANN-governed gTLDs and cooperating ccTLDs); thousands of ccTLDs with restricted or proprietary zone access were not scanned, leaving national DNS infrastructure health unmeasured.
- **Resolver behavior diversity not fully characterized:** The 90% "lenient resolver" figure is derived from the top 20,000 queried open resolvers; enterprise internal resolvers, ISP-managed resolvers, and cloud-managed DNS services (Route53, Google Cloud DNS) were not systematically included, and their behavior may differ significantly from the open resolver population.
- **No observed exploitation in the wild:** The threat model demonstrates feasibility but provides no empirical evidence of active exploitation in real-world attacks; the paper acknowledges this, making it difficult to assess the practical severity relative to other DNS threats with documented in-the-wild exploitation.
- **Post-disclosure patch propagation uncertainty:** Responsible disclosure to affected vendors occurred during the research; the paper confirms acknowledgment by Microsoft, PowerDNS, OpenDNS, and Alibaba Cloud DNS, but does not fully characterize the deployment timeline or whether all affected implementations worldwide (including forked or derivative DNS software) received corresponding mitigations.

**Discussion Questions:**

- **Q: The exploit requires registering a domain with an IP matching a stale glue record, or waiting for that IP to be reassigned. How does this differ in feasibility across cloud vs. ISP-assigned IPs?**  
  For cloud provider IPs (AWS Elastic IPs, Azure public IPs, GCP ephemeral IPs), IP addresses are drawn from publicly known, frequently recycled pools — an attacker who knows a stale glue record points to an AWS IP can rent a new EC2 instance and keep requesting IPs until the matching address is assigned, which is feasible and documented in subdomain takeover research. For ISP-assigned residential or static business IPs, the attacker would need to either compromise a device at that address or wait for natural IP reassignment by the ISP — much harder to control. The cloud IP recycling vector was the most actionable finding from the paper's responsible disclosure.

- **Q: 90% of open resolvers use unvalidated glue records. What would "proper" glue validation require, and why haven't resolver implementors added it?**  
  Proper validation would re-query the authoritative nameserver for the nameserver hostname's A record whenever a glue record is used and reject it if it diverges from the cached glue IP. Resolver implementors haven't added this because: (1) it adds a mandatory DNS round-trip for every NS lookup, meaningfully increasing resolution latency for all queries; (2) RFC 2181 specifies glue record handling ambiguously, providing no clear mandate; (3) until cloud IP recycling became common, glue staleness wasn't treated as a security-relevant property. The paper's responsible disclosure provided the first concrete evidence that the missing validation had exploitable consequences.

- **Q: For the thesis, which providers are most likely to be affected by stale glue record issues, and how would you detect it in your data?**  
  OpenPhish is the most exposed: it provides domain-based URLs that the thesis resolves to IPs, making the resolution chain vulnerable to stale glue. The detection approach in thesis data would be to compare DNS resolution results from multiple independent resolvers (e.g., Google 8.8.8.8, Cloudflare 1.1.1.1, and a local ISP resolver) for each OpenPhish domain at the same collection time — IP disagreements across resolvers for the same domain at the same time indicate stale glue or other DNS inconsistency. Systematic disagreement specifically for OpenPhish-sourced IPs (vs. raw-IP sources like Cinsscore/AbuseIPDB) would support a stale-glue explanation.

**Relevance to TLScope (WWW '24):** DNS infrastructure instability affects domain-to-server mappings and observed TLS certificates. When a domain's authoritative nameserver changes due to stale glue exploitation, TLScope may fingerprint a different server than expected — injecting label noise into training data through incorrect domain-to-IP attribution. Accounting for DNS glue stability reduces false labels when mapping domains to malicious servers.

**Relevance to NetScan Thesis:** DNS glue staleness directly affects data quality in the thesis in three specific ways:

1. **OpenPhish reliability:** The thesis converts OpenPhish URLs (domain-based) to IP addresses via DNS resolution. Stale glue records can cause incorrect IP attribution — the thesis may track the wrong IP for a phishing domain, explaining sudden indicator disappearances as the domain's IP changes without the threat itself ending.

2. **Provider disagreement explanation:** Providers using different resolver implementations (with different glue-validation behavior) may resolve the same domain to different IPs — appearing as provider disagreement on a domain-based indicator even when all providers actually agree on the threat. Systematic disagreements specific to domain-based indicators (vs. raw IP-based ones like Cinsscore/AbuseIPDB) could be partially explained by resolver implementation differences.

3. **Lifetime measurement distortion:** If a domain migrates IPs due to DNS manipulation, the new IP appears fresh in feeds (no detection history), artificially resetting the lifetime clock — distorting the thesis's detection lag measurement for domain-based indicators.

---

## USENIX Security 2024 (Summer)

### ResolverFuzz: Automated Discovery of DNS Resolver Vulnerabilities with Query-Response Fuzzing
<!-- 
  https://www.usenix.org/conference/usenixsecurity24/presentation/zhang-qifan

  @inproceedings {294516,
   author = {Qifan Zhang and Xuesong Bai and Xiang Li and Haixin Duan and Qi Li and Zhou Li},
   title = {{ResolverFuzz}: Automated Discovery of {DNS} Resolver Vulnerabilities with {Query-Response} Fuzzing},
   booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
   year = {2024},
   isbn = {978-1-939133-44-1},
   address = {Philadelphia, PA},
   pages = {4729--4746},
   url = {https://www.usenix.org/conference/usenixsecurity24/presentation/zhang-qifan},
   publisher = {USENIX Association},
   month = aug
  }
  -->

**Authors:** Qifan Zhang, Xuesong Bai (UC Irvine), Xiang Li, Haixin Duan, Qi Li (Tsinghua University), Zhou Li (UC Irvine)

**Problem Context:** DNS resolver vulnerabilities (cache poisoning, resource exhaustion, crashes) are hard to discover because: most bugs don't cause crashes (silent semantic failures), no rigorous bug specifications exist for the complex DNS protocol, and stateful resolver behavior causes state explosion during fuzzing.

**ResolverFuzz Technical Innovation:**

- **Constrained Stateful Fuzzing:** Prior analysis of published DNS CVEs revealed that most arise from short query-response sequences (2–5 messages), not long interaction chains. ResolverFuzz constrains fuzzing to these short sequences, reducing state explosion while targeting the highest-yield bug patterns.

- **Hybrid Input Generation (PCFG + mutation):** A Probabilistic Context-Free Grammar encodes the DNS message format — it can generate any grammatically valid DNS query or response by expanding production rules with learned probabilities. This ensures test inputs have valid DNS structure (name encoding, section ordering, RR types) while still reaching edge cases. Byte-level mutation then applies small perturbations to PCFG-generated messages, targeting field boundaries, length fields, and known-problematic encoding areas (e.g., DNS name compression pointers).

- **Non-Crash Bug Detection via Differential Testing:** ResolverFuzz sends identical query sequences to multiple resolver implementations simultaneously and compares their cache states and responses. Since all correct implementations should produce equivalent observable behavior for valid inputs, divergences reveal semantic bugs — one resolver caches a different answer, one returns NXDOMAIN while others return an address, etc. Clustering groups similar divergences to avoid reporting the same root-cause bug multiple times.

**Vulnerabilities Found:**

- 23 vulnerabilities across 6 mainstream DNS implementations (BIND9, Microsoft DNS, PowerDNS, Unbound, Knot DNS, and others) in 4 resolver modes (recursive, forwarding, caching, authoritative)
- Vulnerability classes: **cache poisoning** (dominant — an attacker-controlled response corrupts the resolver's cache, causing it to return malicious answers to all subsequent clients for that domain until TTL expires), resource consumption (malformed queries cause memory exhaustion), and crash bugs
- 19 confirmed/fixed by vendors; 15 CVE numbers assigned
- Notable finding: cache poisoning bugs existed in resolvers that had previously been considered hardened against the classic Kaminsky attack, demonstrating that new attack surface remains even in audited code

**Detailed Methodology Notes:**

- **PCFG construction:** Production rules were derived from RFC-specified DNS wire format (RFCs 1034, 1035, 2181, 4035 for DNSSEC, and EDNS0 extensions) and supplemented with observed real-world DNS message patterns from CAIDA packet capture traces; rule probabilities were set via maximum likelihood estimation over a large corpus of valid query-response pairs from public DNS traces.
- **Mutation targets:** Byte-level mutation focuses on four high-yield categories identified from prior DNS CVE analysis: (1) name compression pointer manipulation (circular pointer loops, out-of-bounds offsets), (2) RR type/class combinations outside RFC-defined values, (3) EDNS0 option code edge cases, (4) section count field inconsistencies (advertised answer count ≠ actual answer records in the response).
- **State model:** A session is modeled as a 3-tuple (query, intermediate resolver state, response). ResolverFuzz tracks which queries were forwarded upstream, which were served from cache, and how the cache contents changed after each response — capturing resolver internal state transitions without requiring source code access.
- **Differential testing oracle:** Two divergence categories: (1) behavioral divergence — different resolvers return different answers to the same query after the same input sequence; (2) state divergence — different resolvers maintain different cache contents after the same interaction sequence. Both are checked after each 2–5 message window; similar divergences are clustered to reduce duplicate reports of the same root-cause bug.
- **Deployment targets:** BIND9, Microsoft DNS (Windows Server), PowerDNS Recursor, Unbound, Knot DNS, plus one additional commercial resolver; each tested in four operational modes (recursive, forwarding, authoritative, caching-only).
- **Sequence length constraint rationale:** Analysis of the vulnerability root causes in all prior DNS CVEs showed that 89% arose from interactions describable in ≤5 message exchanges; this empirical finding justifies the short-sequence constraint as both sufficient and efficient.

**Limitations:**

- **Short-sequence constraint misses long-chain bugs:** The 2–5 message constraint was calibrated on historical CVEs; vulnerability classes that manifest only after longer interaction chains — cache coherency bugs requiring interleaved expiry events, DNSSEC validation bugs requiring multi-round NSEC chain traversal — fall outside the search space by design.
- **Differential oracle assumes identical correct behavior:** Divergence between implementations is classified as a bug; for protocol areas with intentional ambiguity in RFCs or deliberate vendor extensions, implementations may legitimately differ without either being incorrect. The paper's 23 vulnerability count may conflate genuine bugs with legitimate implementation divergence on underspecified protocol edges.
- **Black-box limitation for cache state:** State divergence detection requires observing the resolver's internal cache contents; for commercial closed-source resolvers where cache state is inaccessible, differential testing falls back to response-level comparison only — reducing detection depth to behavioral divergences and missing state-level bugs that produce correct responses but corrupted caches.
- **PCFG coverage of post-construction extensions:** The PCFG encodes DNS RFCs available at construction time; new EDNS0 options, new RR types (e.g., SVCB/HTTPS records introduced in 2021, new DNSSEC algorithm identifiers), and future protocol extensions are not represented, leaving their security posture unexamined.
- **Non-deterministic reproducibility:** Fuzzing campaigns are inherently non-deterministic; the exact 23 vulnerabilities found reflect a specific campaign run. The paper does not fully document random seeds, total fuzzing wall-clock time per target, or infrastructure specifications — making exact reproduction and comparison against future tool versions challenging.
- **Combined operational mode blind spots:** Real-world DNS infrastructure often runs resolvers in hybrid configurations (recursive + authoritative in the same instance, or recursive + forwarding with fallback); per-mode isolated testing may miss vulnerabilities that emerge only when modes interact.

**Discussion Questions:**

- **Q: Differential testing requires that all correct implementations produce identical behavior. What happens for protocol behavior that the RFC leaves ambiguous?**  
  For ambiguous RFC areas, implementations may legitimately diverge without either being incorrect — a divergence is classified as a bug, but investigating the root cause might reveal a deliberate implementation choice. ResolverFuzz addresses this by clustering divergences and manually triaging clusters with security analysts before assigning CVEs; of 23 reported divergences, 19 were confirmed as genuine bugs by vendors and 4 were either ambiguous or resolved as intentional differences. The remaining 4 represent exactly this class — apparent divergences that don't meet the bug threshold. The paper doesn't fully characterize this false-positive category, which is important for assessing the 23-vulnerability count's precision.

- **Q: The short-sequence constraint (2–5 messages) was derived from analysis of historical DNS CVEs. Is this a principled bound or a hyperparameter?**  
  It's empirically motivated but ultimately a hyperparameter. The analysis showed that 89% of prior DNS CVEs arose from interactions describable in ≤5 message exchanges. However, this distribution reflects the bugs that *were found* by prior methods, not necessarily the distribution of all bugs that exist — survivorship bias applies. A future vulnerability requiring a 10-message interaction sequence would be outside ResolverFuzz's search space by construction. Extending to longer sequences requires symbolic execution or model-based testing to manage state explosion, which the paper explicitly leaves as future work.

- **Q: ResolverFuzz found cache poisoning bugs in resolvers previously considered hardened against the Kaminsky attack. What does this say about the adequacy of protocol-specific hardening as a security strategy?**  
  The Kaminsky attack (2008) prompted randomization of DNS transaction IDs and source ports — protocol-level patches that were considered definitive hardening. ResolverFuzz's findings demonstrate that even audited, patched implementations retain new attack surfaces that emerge from complex interactions between protocol features, not from the original attacked mechanism. This is a general lesson about security hardening: patching a specific vulnerability path raises the cost of the original attack but doesn't eliminate the residual attack surface in the protocol implementation. Each round of new feature additions (DNSSEC, EDNS0 options, DNS-over-TLS) introduces new state and new potential interaction bugs that re-open the attack surface.

**Relevance to TLScope (WWW '24):** DNS resolver vulnerabilities (particularly cache poisoning) can corrupt observed DNS-to-host mappings and thus TLS measurement labels. If a resolver used during TLScope's internet scanning has a cache poisoning vulnerability, the fingerprinted IP may not correspond to the domain claimed — injecting noise into TLS fingerprint-to-domain attribution.

**Relevance to NetScan Thesis:** DNS resolver vulnerabilities in provider infrastructure directly affect thesis data quality across four dimensions:

1. **Provider-specific resolver infrastructure:** VirusTotal, Censys, AbuseIPDB, ThreatFox, and OpenPhish each use their own DNS infrastructure. A vulnerability in one provider's resolver could cause that provider to resolve domain-based threats to wrong IPs — appearing as a false positive or missed detection in the thesis's provider comparison, with no underlying change in the actual threat.

2. **Detection timing anomalies:** If a resolver vulnerability is exploited or patched during the monitoring period, it creates sudden apparent changes in provider classification — not because the threat changed, but because the provider's DNS resolution changed. This can masquerade as genuine threat lifecycle events in the temporal graphs.

3. **Provider disagreement forensics:**
   - Cross-reference provider DNS infrastructure with known-vulnerable resolver implementations
   - Build a resolver vulnerability matrix per provider to interpret systematic disagreements
   - Track whether provider agreement patterns correlate with CVE timelines (increased disagreement after CVE publication may indicate incomplete patching)

4. **Temporal stability analysis:** Provider agreement volatility periods in the thesis's data may correspond to DNS resolver CVE disclosure and patching cycles — offering an external explanation for observed instability windows.

---

### Atropos: Effective Fuzzing of Web Applications for Server-Side Vulnerabilities
<!-- 
  https://www.usenix.org/conference/usenixsecurity24/presentation/güler
  Further check needed? Could be out of scope
  @inproceedings {294506,
   author = {Emre G{\"u}ler and Sergej Schumilo and Moritz Schloegel and Nils Bars and Philipp G{\"o}rz and Xinyi Xu and Cemal Kaygusuz and Thorsten Holz},
   title = {Atropos: Effective Fuzzing of Web Applications for {Server-Side} Vulnerabilities},
   booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
   year = {2024},
   isbn = {978-1-939133-44-1},
   address = {Philadelphia, PA},
   pages = {4765--4782},
   url = {https://www.usenix.org/conference/usenixsecurity24/presentation/g{\"u}ler},
   publisher = {USENIX Association},
   month = aug
  }
  -->

**Authors:** Emre Güler, Sergej Schumilo (Ruhr University Bochum), Moritz Schloegel, Nils Bars, Philipp Görz, Xinyi Xu, Cemal Kaygusuz, Thorsten Holz (CISPA)

**Problem Domain:** PHP-based web application security testing. Snapshot-based fuzzing with session state handling to discover server-side vulnerabilities (SQL injection, file inclusion, RCE, XXE, LDAP injection) that static analysis misses.

**Technical Innovation:**

- **Snapshot-Based Fuzzing:** Memory snapshots for rapid state reset without server restart
- **Session State Handling:** Maintains/replays PHP session state across fuzz iterations
- **Structured Input Generation:** Automatic key-value structure inference
- **Eight Bug Oracles:** Tailored to PHP vulnerability classes (type confusion, SQL injection, file inclusion, RCE, auth bypass, XXE, LDAP injection)

**Results:** 32%+ more bugs than prior art; zero false positives; 7 previously unknown real-world vulnerabilities (all exploitable by unauthenticated users).

**Detailed Methodology Notes:**

- **Snapshot mechanism:** Atropos instruments PHP-FPM (FastCGI Process Manager) workers; a stable snapshot is captured after the worker has initialized its application state but before it begins processing a request. Each fuzz iteration restores the worker from this snapshot rather than restarting the application, enabling thousands of fuzz iterations per second versus the tens achievable with full server restart.
- **Session state serialization:** PHP session data (stored in `$_SESSION`, cookies, and server-side session files) is captured as part of the snapshot — on restore, authentication tokens, CSRF nonces, and other session-bound state are precisely reproduced, enabling multi-step authenticated request sequences without losing session continuity across iterations.
- **Input structure inference:** Atropos observes the PHP application's `$_GET`, `$_POST`, and `$_COOKIE` superglobals during a brief initial monitoring phase to extract the key-value schema each endpoint expects; subsequent mutation generates structured inputs that vary individual parameter values while preserving the multi-parameter format the application requires to route requests correctly.
- **Bug oracles:** Eight runtime monitors watch for: SQL metacharacters appearing in database query logs (injection), PHP E_WARNING/E_ERROR from file path functions (LFI/RFI), shell execution calls with user-controlled strings (RCE), XML/LDAP parser error responses (XXE/LDAP injection), unexpected HTTP 302 redirects to authentication pages (auth bypass), and PHP type juggling errors in comparison operations.
- **Evaluation targets:** 10 real-world PHP applications including popular CMS systems, e-commerce platforms, and widely-used plugins; each fuzzed for 24-hour windows to normalize time-budget comparisons against prior art (Navex, FUZPAR).

**Limitations:**

- **PHP-only scope:** The snapshot and session state serialization mechanisms are implemented specifically for PHP-FPM; other server-side languages (Python/WSGI, Java/Servlet, Ruby/Rack, Node.js, Go HTTP servers) require entirely separate instrumentation toolchains and are not covered by Atropos in its current form.
- **Gray-box instrumentation required:** Taking memory snapshots requires instrumentation hooks inside the PHP runtime (source compilation or binary patching); fully closed-source or remotely-hosted applications (SaaS deployments, containerized services without source access) cannot be fuzzed with Atropos — the technique is unavailable as a black-box testing tool.
- **External state not reset by snapshot:** Snapshot restoration resets PHP process memory but leaves external state unchanged — MySQL database contents, Redis cache entries, filesystem writes, and email queue submissions from prior fuzz iterations persist across restores. Mutations that write to the database can create state pollution that causes later iterations to behave differently from a clean session, producing false positives or masking real bugs.
- **Oracle completeness limited to known vulnerability patterns:** The eight oracles target established vulnerability classes; novel patterns (business logic flaws, race conditions, deserialization vulnerabilities in session objects, SSRF via URL parameter) that do not trigger standard error logs or produce observable query anomalies go undetected — Atropos's zero false positive rate on the evaluation set does not imply it detects all vulnerability types.
- **Sanitization-induced false negatives:** Applications that sanitize inputs at the entry point before they reach sink functions may consistently block the fuzz-generated payloads, preventing oracle triggers even when the underlying logic is vulnerable to specially crafted inputs that the sanitizer does not cover.
- **Code coverage ≠ semantic coverage:** Achieving high code path coverage does not guarantee that all semantically distinct input interpretations are exercised; two inputs following the same code path but triggering different semantic vulnerabilities may both be "covered" in a single test case, giving inflated coverage metrics relative to actual vulnerability discovery.

**Discussion Questions:**

- **Q: Atropos reports zero false positives. How credible is this on a 10-application evaluation, and what would cause false positives in broader deployment?**  
  Zero false positives on 10 applications is a point estimate with high variance. The oracles are structurally low-FP constructs — they trigger on well-understood indicators like SQL metacharacters appearing in query logs or PHP error codes from file-inclusion functions. Real-world false positives would come from applications that legitimately construct SQL strings with special characters for valid processing, use `eval()` for intentional code generation, or produce file inclusion warnings as normal error-handling. None of the 10 evaluation targets exhibited these patterns, but production PHP ecosystems (especially legacy enterprise applications) commonly do.

- **Q: The snapshot restores PHP process memory but not external state (database, filesystem). How does this affect the validity of the fuzzing results?**  
  External state persistence creates test pollution: a mutation that writes a database row in iteration N causes iteration N+1 to run against a different database state than a clean session would have. This means vulnerabilities that require specific preconditions in external state may only be discovered if a prior iteration accidentally created those conditions — making the result non-reproducible from scratch. Atropos's zero false positive claim implicitly assumes oracle triggers don't depend on accumulated external state, which may not hold for persistence-dependent SQL injection paths or privilege escalation chains involving database role state.

- **Q: Atropos is limited to PHP-FPM. What is the fundamental challenge in porting the snapshot approach to a Node.js application?**  
  PHP-FPM uses a fork-per-request model: each request runs in an isolated worker process that can be snapshotted cleanly at a stable pre-request state. Node.js uses an event loop handling many requests concurrently in a single process with shared heap state — snapshotting requires capturing the entire V8 heap plus all in-flight I/O handles (database connections, WebSockets, file descriptors), many of which may be mid-operation. Restoring consistently also requires restoring all external I/O state, meaning either simulating those external systems or maintaining snapshot-consistent replicas — a substantially harder problem than PHP-FPM's simple worker fork.

**Scope Assessment — Out of Scope for Both Projects:**

| Dimension       | Atropos                           | TLScope / NetScan                           |
|-----------------|-----------------------------------|---------------------------------------------|
| Threat domain   | Server-side code vulnerabilities  | IP-level malicious infrastructure           |
| Data source     | PHP source code                   | TLS metadata / threat intelligence feeds    |
| Method          | Dynamic application fuzzing       | Active TLS probing / temporal feed tracking |

Atropos focuses on vulnerabilities in web application *code*. TLScope and the thesis focus on classifying and tracking malicious *network infrastructure*. No direct methodological or data overlap.

The only indirect connection would be applying Atropos to analyze vulnerabilities in threat intelligence provider web APIs — but that is entirely outside the core research scope of both projects.

**Recommendation:** Atropos should not inform TLScope's or the thesis's development. Focus instead on papers addressing threat indicator classification, multi-source data aggregation, and infrastructure analysis (Density Boosting, Concept Drift, RAPIER, BEAM, MANTIS).

---

## IEEE S&P 2025

### MANTIS: Detection of Zero-Day Malicious Domains Leveraging Low Reputed Hosting Infrastructure
<!-- 
  https://sp2025.ieee-security.org/accepted-papers.html
  https://www.computer.org/csdl/proceedings-article/sp/2025/223600a067/21B7RbeY1Yk
  Review methodology

  @INPROCEEDINGS {11023343,
   author = { Deniz, Fatih and Nabeel, Mohamed and Yu, Ting and Khalil, Issa },
   booktitle = { 2025 IEEE Symposium on Security and Privacy (SP) },
   title = {{ MANTIS: Detection of Zero-Day Malicious Domains Leveraging Low Reputed Hosting Infrastructure }},
   year = {2025},
   volume = {},
   ISSN = {},
   pages = {1789-1807},
   abstract = { Internet miscreants increasingly utilize short-lived disposable domains to launch various attacks. Existing detection mechanisms are either too late to catch such malicious domains due to limited information and their short life spans or unable to catch them due to evasive techniques such as cloaking and captcha. In this work, we investigate the possibility of detecting malicious domains early in their life cycle using a content-agnostic approach. We observe that attackers often reuse or rotate hosting infrastructures to host multiple malicious domains due to increased utilization of automation and economies of scale. Thus, it gives defenders the opportunity to monitor such infrastructure to identify newly hosted malicious domains. However, such infrastructures are often shared hosting environments where benign domains are also hosted, which could result in a prohibitive number of false positives. Therefore, one needs innovative mechanisms to better distinguish malicious domains from benign ones even when they share hosting infrastructures. In this work, we build MANTIS, a highly accurate practical system that not only generates daily blocklists of malicious domains but also is able to predict malicious domains on-demand. We design a network graph based on the hosting infrastructure that is accurate and generalizable over time. Consistently, our models achieve a precision of 99.7%, a recall of 86.9% with a very low false positive rate (FPR) of 0.1 % and on average detects 19K new malicious domains per day, which is over 5 times the new malicious domains flagged daily in VirusTotal. Further, MANTIS predicts malicious domains days to weeks before they appear in popular blocklists. },
   keywords = {Privacy;Accuracy;Biological system modeling;Crawlers;Economies of scale;Blocklists;Internet;Security;Monitoring;CAPTCHAs},
   doi = {10.1109/SP61157.2025.00067},
   url = {https://doi.ieeecomputersociety.org/10.1109/SP61157.2025.00067},
   publisher = {IEEE Computer Society},
   address = {Los Alamitos, CA, USA},
   month = May
  }
  -->

**Authors:** Fatih Deniz, Mohamed Nabeel, Ting Yu, Issa Khalil

**Venue:** 2025 IEEE Symposium on Security and Privacy (S&P), pp. 1789–1807 · DOI: 10.1109/SP61157.2025.00067

**Problem:** Internet miscreants use short-lived disposable domains for attacks. Existing mechanisms are either too slow (domains expire before detection) or evaded by cloaking/captcha. MANTIS pursues content-agnostic early detection using infrastructure reuse patterns.

**Core Observation:** Attackers reuse and rotate hosting infrastructures for multiple malicious domains (automation + economies of scale). This infrastructure reuse is the primary detection signal.

**Technical Approach:**

- **Infrastructure Reputation Analysis:** Identifies low-reputed hosting characteristics: hosting provider scores (aggregated from historical abuse reports), AS characteristics (routing stability, peer count, geographic allocation), IP block allocation patterns (consecutive IP blocks favored by bulletproof hosters), datacenter classification (consumer ISP vs. commercial datacenter vs. bulletproof hosting provider), and historical abuse rates per infrastructure entity.

- **Network Graph Construction:** MANTIS builds a heterogeneous graph with multiple node types — domains, IP addresses, ASNs, nameservers, and registrars. Edges connect: domains to their resolved IPs (over time), domains to their nameservers and registrars, and IPs to their containing ASN. A domain newly registered on an infrastructure node that is already densely connected to known-malicious domains is flagged as high-risk. The graph is designed to generalize over time: graph topology rather than specific IP/domain identities drives classification, so the model remains accurate as attackers rotate infrastructure.

- **Content-Agnostic Prediction:** MANTIS never fetches or analyzes domain content — it operates entirely on DNS registration records, BGP routing data, and historical abuse signals. This bypasses anti-detection techniques (cloaking, captcha, geofencing) that make content-based approaches unreliable for malicious domain detection.

**Results:**

| Metric                                | Value         |
|---------------------------------------|---------------|
| Precision                             | 99.7%         |
| Recall                                | 86.9%         |
| FPR                                   | 0.1%          |
| Daily new malicious domain detections | ~19,000       |
| vs. VirusTotal daily new detections   | 5× more       |
| Lead time before blocklists           | Days to weeks |

**Detailed Methodology Notes:**

- **Graph construction:** A heterogeneous property graph with five node types — domains, IP addresses, ASNs, nameservers, and registrars. Node features: for IP nodes — AS number, /24 CIDR historical abuse rate, datacenter vs. residential vs. bulletproof hosting classification, hosting provider identity; for domain nodes — age since registration, registrar identity, TLD risk category, WHOIS privacy usage; for nameserver nodes — shared-nameserver ratio (fraction of co-using domains that are malicious), nameserver age; for ASN nodes — routing stability, BGP announcement volatility, downstream customer count. Edge weights incorporate recency (recent domain-IP associations weighted higher than historical ones).
- **Heterogeneous GNN:** A Heterogeneous Attention Network (HAN) or equivalent processes the mixed-type graph; separate attention mechanisms are learned for each edge type (domain→IP, domain→nameserver, domain→registrar), allowing the model to up-weight infrastructure relationship types most predictive of maliciousness.
- **Temporal generalization validation:** The model is trained on infrastructure associations from one time period and evaluated on a disjoint future period; the graph topology (patterns of reuse and co-occurrence) rather than specific IP or domain identities drives classification, validated by showing that accuracy degrades minimally when all training-period IPs are replaced by new ones with similar topological positions.
- **Daily blocklist generation:** At each daily snapshot, the GNN produces a maliciousness score for every domain in the graph; domains above a precision-calibrated threshold are output as the daily blocklist. The threshold is set to maintain 99.7% precision on the held-out validation set.
- **Ground truth construction:** Malicious domains drawn from multi-engine consensus on VirusTotal (≥5 engine detections), PhishTank, and OpenPhish; benign domains from Majestic Million top-ranked list. VirusTotal is explicitly excluded from the comparison baseline to avoid circular evaluation.

**Limitations:**

- **Clean infrastructure evasion:** MANTIS relies entirely on historical infrastructure reputation — a sophisticated attacker who deploys malicious domains on fresh cloud IP addresses with no prior abuse history (AWS EC2 new instances, fresh Azure or GCP allocations) achieves high infrastructure reputation scores and evades MANTIS. The 13.1% recall gap likely reflects exactly this class of threat.
- **Fast-flux DNS incompatibility:** Fast-flux domains rotate IP associations on TTLs of 60–300 seconds, creating thousands of domain-IP graph edges per day per domain. The graph construction becomes noisy for fast-flux infrastructure, and the model's ability to distinguish fast-flux malicious domains from high-traffic legitimate CDN-backed domains (which also accumulate many IP associations) is not specifically validated.
- **Legitimate shared hosting generates guilt-by-association false positives:** Shared hosting providers (GoDaddy, HostGator, SiteGround) co-locate thousands of unrelated domains on the same IP blocks; if a few malicious tenants on those blocks are detected, MANTIS may flag the surrounding infrastructure as low-reputation, drawing false positive inferences about benign co-tenants with no malicious activity.
- **Circular evaluation risk:** MANTIS reports 5× more daily detections than VirusTotal while also using VirusTotal labels in ground truth construction; domains that MANTIS detects but VirusTotal misses may include genuine misses by VirusTotal's multi-engine consensus or MANTIS false positives that VirusTotal's consensus correctly rejects — these two cases are not distinguished in the evaluation.
- **Graph model staleness under adversarial adaptation:** Once MANTIS-style infrastructure reputation analysis is deployed at scale, sophisticated attackers will adapt by increasing infrastructure turnover (not reusing ASNs/registrars/nameservers), migrating to clean cloud providers, or registering domains through privacy-shield registrars — eroding the infrastructure reuse signal that MANTIS depends on.
- **Content-agnostic blind spot on compromised legitimate sites:** Phishing pages and malware frequently hosted on compromised legitimate websites (high Alexa rank, reputable hosting, established registrar) have excellent infrastructure reputation scores; MANTIS cannot detect these threats by design, and no fallback content-based detection compensates for this gap.

**Discussion Questions:**

- **Q: MANTIS reports 5× more daily detections than VirusTotal, but uses VirusTotal labels in ground truth. Doesn't this create a circularity problem?**  
  Partially. MANTIS uses multi-engine consensus VirusTotal (≥5 detections) as part of training ground truth, which means the model learns to match what VirusTotal's consensus knows plus more. When MANTIS detects a domain that VirusTotal misses, it could be: a genuinely new domain VirusTotal hasn't processed yet; a domain below VirusTotal's consensus threshold that is nonetheless malicious; or a false positive that VirusTotal's multi-engine consensus correctly rejects. The paper doesn't have a fully independent third-party ground truth to distinguish these cases — human analyst validation of a random sample of MANTIS-only detections would be needed to properly characterize the 5× claim.

- **Q: MANTIS detects domains "days to weeks before public blocklists." How do you accurately measure lead time when the domain's true start-of-malicious-use is unknown?**  
  Lead time is measured as time between MANTIS's first flag and the domain's first appearance in the comparison blocklist — not relative to when the domain actually started being used for attacks. "Days before VirusTotal" could reflect genuine early detection, or simply VirusTotal's pipeline latency (newly submitted samples take hours to days to propagate), or the fact that MANTIS scores domains before any user has reported them to VirusTotal. The paper focuses on relative lead time, which is the operationally useful metric — defenders want advance warning regardless of the reason — but it's not the same as validating that MANTIS detects domains at their deployment onset.

- **Q: The 86.9% recall means ~1 in 8 malicious domains is missed. What types of domains are most likely in the 13.1% miss set, and does the miss rate matter equally for all threat types?**  
  The most likely missed cases are: domains on clean cloud infrastructure with no prior abuse associations (new EC2/GCP/Azure IPs, fresh registrations through reputable registrars), and domains on compromised legitimate servers (which have excellent infrastructure reputation by design). The severity of missing these domains varies: a missed botnet C2 domain that's been running for weeks is a lower-priority miss than a missed zero-day phishing campaign launched against a specific bank. MANTIS doesn't provide a breakdown of missed domain types by threat category or attack severity, which would be needed to assess whether the 13.1% miss is concentrated in high-severity or low-severity threats.

**Relevance to TLScope (WWW '24):** MANTIS's infrastructure-reputation analysis (hosting provider, ASN, datacenter characteristics) provides infrastructure priors that complement TLS fingerprint features. Servers on known-bad hosting infrastructure should carry higher base probability of malicious classification in TLScope's ML model — improving precision in sparse TLS feature regions where fingerprint evidence alone is weak.

**Relevance to NetScan Thesis:** MANTIS and the thesis are arguably the most directly comparable papers in this survey — they address opposite ends of the indicator lifecycle:

| Aspect                  | MANTIS                                    | NetScan Thesis                                     |
|-------------------------|-------------------------------------------|----------------------------------------------------|
| Focus                   | Entry into threat feeds (early detection) | Persistence in feeds (lifetime tracking)           |
| Ground truth            | Infrastructure reputation graph           | TLScope active TLS scanning                        |
| Detection lag direction | Predicts days/weeks *before* blocklists   | Measures days *until* providers detect TLScope IPs |
| Key metric              | 5× more detections than VirusTotal        | Provider detection rates and indicator lifetimes   |
| Scope                   | Domain-based indicators                   | IP-based indicators                                |

Together the two papers span the full lifecycle: MANTIS handles *entry*, the thesis handles *persistence and exit*. MANTIS's finding that it detects 5× more malicious domains daily than VirusTotal alone directly validates the thesis's expected finding that public feeds have significant coverage gaps relative to active scanning systems like TLScope.

**Infrastructure Pattern Application to Thesis:**

Analyze the ASN/hosting-provider distribution of tracked TLScope IPs:

- Which ASNs appear most frequently → build MANTIS-style infrastructure reputation profile
- Do IPs on certain ASNs have shorter detection lag? → infrastructure affects provider response speed
- Are detection lag patterns consistent within hosting provider clusters? → infrastructure-driven detection timing

**Temporal Prediction Opportunity:**

Track how quickly threats in identified "bad infrastructure" enter each of the six feeds. If MANTIS-like infrastructure patterns predict *when* an IP will be detected, this extends the thesis from retrospective tracking to predictive modeling of provider behavior — answering: given that TLScope found this IP on this ASN today, when will VirusTotal, AbuseIPDB, and ThreatFox flag it?

**Combined Threat Lifecycle Model:**

1. **Emergence (MANTIS):** Malicious domain/IP deployed on low-rep infrastructure → MANTIS predicts before feeds
2. **Detection (TLScope):** Active TLS scanning identifies the server as malicious → IP enters TLScope's output list
3. **Propagation (NetScan Thesis):** Thesis tracks how long it takes each provider to confirm the IP → measures persistence, lag, and inter-provider agreement

---

## IP and Domain Reputation Systems

### Building a Dynamic Reputation System for DNS (NOTOS)
<!--
  https://www.usenix.org/conference/usenixsecurity10/building-dynamic-reputation-system-dns

  @inproceedings{antonakakis2010notos,
   author    = {Manos Antonakakis and Roberto Perdisci and David Dagon and Wenke Lee and Nick Feamster},
   title     = {Building a Dynamic Reputation System for {DNS}},
   booktitle = {19th USENIX Security Symposium (USENIX Security 10)},
   year      = {2010},
   pages     = {273--290},
   address   = {Washington, DC},
   publisher = {USENIX Association},
   url       = {https://www.usenix.org/conference/usenixsecurity10/building-dynamic-reputation-system-dns}
  }
  -->

**Authors:** Manos Antonakakis, Roberto Perdisci, David Dagon, Wenke Lee, Nick Feamster (Georgia Institute of Technology)

**Venue:** USENIX Security Symposium 2010, pp. 273–290

**Motivation:** Static blacklists fail against "agile" malicious domains — fast-flux networks and DGA-based botnets that rotate IPs and change hosting infrastructure to evade fixed-list blocking. NOTOS builds a *dynamic* reputation score from observed DNS behavior, designed to score domains not yet on any blacklist.

**Core Hypothesis:** Malicious, agile DNS use (fast-flux, DGA, botnet C2 rotation) produces query and response patterns structurally distinct from legitimate, professionally provisioned DNS services — and these patterns are stable enough to enable automated classification.

**Methodology:**

NOTOS operates on passive DNS data (query/response logs at a recursive resolver) and computes a per-domain reputation score via two feature modules:

1. **Network Properties Module:** Measures IP-level infrastructure behavior over time:
   - Number of distinct IP addresses resolved per day
   - Geographic and ASN diversity of resolved IPs
   - Temporal volatility of IP assignments (change frequency)
   - TTL diversity across observation window

2. **Zone Properties Module:** Measures domain name and registration metadata:
   - Domain registration age (WHOIS creation date)
   - Registrar identity and historical abuse rate
   - Domain name structure (n-gram entropy, numeric string presence)
   - Subdomain depth observed in queries

**Scoring Mechanism:** A 2-step clustering procedure builds prototype clusters for known-malicious and known-benign domains in the joint feature space. A new domain's reputation score is its distance from each cluster centroid — output is a continuous score enabling threshold-tunable precision/recall tradeoffs, not a binary label.

**Datasets:** Passive DNS traffic from 1.4 million users at a large ISP; ground truth from spam, botnet, and phishing blacklists; temporal split evaluation.

**Key Results:**

| Metric                         | Value           |
|--------------------------------|-----------------|
| True positive rate             | 96.8%           |
| False positive rate            | 0.38%           |
| Lead time before blacklists    | Weeks to months |

**Detailed Methodology Notes:**

- **Passive DNS dependency:** Feature vectors are computed from DNS traffic at one specific ISP's recursive resolver; the model encodes assumptions about that ISP's user query patterns, domain access frequency distributions, and topology that may differ substantially at enterprise networks, mobile networks, or developing-country ISPs.
- **Cluster model update:** The initial cluster construction is specified in detail, but the paper does not fully address how cluster models are updated over time as new confirmed-malicious/benign domains arrive — an open deployment question for production operation.
- **Reputation granularity:** Scores are per domain name, not per IP address. A domain resolving to 50 IPs has one reputation score. Domains that share infrastructure with known-malicious IPs but exhibit benign query patterns receive a benign score despite the shared hosting.
- **Time horizon:** Network property features (variance, rate-of-change) require a multi-day observation window. Domains active for only hours before takedown may never accumulate enough data for confident scoring.

**Limitations:**

- **Single-ISP evaluation:** The entire model is trained and evaluated on one ISP's traffic; the 0.38% false positive rate is specific to that network. Feature distributions shaped by a specific user population (geographic location, application mix, query volume) are not guaranteed to transfer to other ISPs or enterprise environments.
- **Fresh domain cold-start problem:** NOTOS cannot score a domain with no query history. Every new domain starts unclassifiable until sufficient data accumulates — malicious actors exploit this by using infrastructure in short bursts before NOTOS can build an evidence base, then rotating to fresh domains.
- **Clustering assumes stable malicious prototype:** The approach assumes malicious DNS patterns cluster coherently enough to form useful prototypes. Threat actors who mimic legitimate DNS behavior (stable IPs, normal TTL, reputable registrar, human-readable name) position themselves in the benign cluster region, fully evading detection.
- **IP-level reputation not captured:** NOTOS scores domain names; the maliciousness of specific IP addresses a domain resolves to is not independently tracked. An IP hosting multiple botnet families can exhibit benign aggregate DNS behavior if each querying domain individually looks legitimate, causing NOTOS to miss the IP-level threat — which is precisely the granularity the thesis tracks.
- **Static feature set for 2010-era botnets:** The features were designed for fast-flux networks, DGA domains, and spam relays. Modern malicious infrastructure increasingly uses legitimate cloud hosting (stable IPs, low variance TTL, reputable ASNs), producing DNS behavior indistinguishable from legitimate services on all NOTOS dimensions.
- **No public API or service:** The paper describes a research prototype; real-world adoption requires continuous passive DNS infrastructure investment that limits operational uptake to large ISPs and well-resourced enterprises.

**Discussion Questions:**

- **Q: NOTOS computes reputation from passive DNS data at one ISP's recursive resolver. What happens for domains queried exclusively by users of other ISPs or corporate DNS resolvers?**  
  Those domains are entirely invisible to NOTOS. Targeted attacks directed at a specific organization using a private corporate DNS resolver leave no signal in the ISP's passive data. This is a fundamental coverage gap that worsens as DNS-over-HTTPS (DoH) and DNS-over-TLS (DoT) deployment grows — encrypted DNS queries bypass the ISP's passive collection point entirely. NOTOS was designed for the 2010 model where ISP recursive resolvers were the dominant DNS infrastructure; the shift toward encrypted, privacy-preserving DNS has steadily eroded the passive-collection approach's coverage.

- **Q: The 2-step clustering approach builds a malicious prototype. How robust is this to adversarial inputs that deliberately blend into the benign cluster?**  
  It has no adversarial robustness guarantees. An attacker who knows NOTOS can register domains through reputable registrars, use stable cloud IPs with low diversity, configure normal TTL values (3600s), and limit daily query volume — producing DNS behavior that clusters with benign domains on all NOTOS dimensions. NOTOS's 96.8% TP rate was measured on 2010 botnet infrastructure that didn't optimize against these features; modern cloud-hosted C2 infrastructure would likely fall entirely in the benign cluster region without any specific evasion effort.

- **Q: For the NetScan thesis, NOTOS operates at domain level while the thesis tracks IP addresses. How would you adapt NOTOS features for IP-level reputation?**  
  IP-level analogues exist for each NOTOS feature: for each IP, track how many distinct domain names resolve to it over time (domain diversity), how quickly the domain association set changes (churn rate), the hosting provider's historical abuse rate, and the IP block's allocation age. This inverts the domain→IP direction — instead of asking "what IPs does this domain use?" it asks "what domains use this IP?" Domain diversity and churn rate are direct IP-level analogues of NOTOS's network properties; ASN reputation and block age parallel zone properties. The thesis could implement this as a lightweight reputation layer on TLScope-identified IPs to characterize which IPs have "suspicious-by-association" infrastructure patterns beyond TLS fingerprints alone.

- **Q: NOTOS detects domains "weeks to months before blacklists." How do you validate this lead time claim without knowing when a domain first became malicious?**  
  Lead time is measured as the gap between NOTOS's first flag and the domain's first appearance in the comparison blacklists — not relative to the domain's actual malicious deployment time. "Weeks before the blacklist" could mean NOTOS detects malicious behavior at onset, or it could mean the specific blacklists used for comparison have 2-week review cycles. The paper validates on temporal held-out data (training on early samples, testing on later samples) confirming NOTOS scores the domain before the blacklist does — but whether NOTOS is genuinely faster than detection onset, or just faster than one specific lagging blacklist, is not resolved.

---

### EXPOSURE: Finding Malicious Domains Using Passive DNS Analysis
<!--
  https://www.ndss-symposium.org/ndss2011/exposure-finding-malicious-domains-using-passive-dns-analysis/
  Extended journal version: ACM TISSEC 2014 — DOI: 10.1145/2584679

  @inproceedings{bilge2011exposure,
   author    = {Leyla Bilge and Engin Kirda and Christopher Kruegel and Marco Balduzzi},
   title     = {{EXPOSURE}: Finding Malicious Domains Using Passive {DNS} Analysis},
   booktitle = {18th Annual Network and Distributed System Security Symposium ({NDSS} 2011)},
   year      = {2011},
   address   = {San Diego, CA, USA},
   month     = feb,
   publisher = {Internet Society},
   url       = {https://www.ndss-symposium.org/ndss2011/exposure-finding-malicious-domains-using-passive-dns-analysis/}
  }
  -->

**Authors:** Leyla Bilge, Engin Kirda, Christopher Kruegel, Marco Balduzzi

**Venue:** NDSS 2011, San Diego, CA (February 6–9) · Extended version: ACM TISSEC 2014, DOI: 10.1145/2584679

**Motivation:** Malware-controlled domains (botnet C2, spam relays, phishing sites) must be detected *before* appearing in static blacklists — through automated analysis of DNS traffic behavior rather than manual reporting. EXPOSURE extracts observable DNS behavioral features without inspecting content.

**Core Approach — Passive DNS Feature Extraction:**

EXPOSURE collects anonymized DNS query/response records from ISP recursive resolvers and extracts 15 features (refined to 14 in the TISSEC extended version) across four categories:

| Category              | Features                                                                                          |
|-----------------------|---------------------------------------------------------------------------------------------------|
| **Time-based**        | Avg. distinct IPs/day, volume change-point detection, time between first and last observed query  |
| **DNS answer-based**  | Total distinct IPs, distinct ASNs, distinct countries in answers                                  |
| **TTL-based**         | Average TTL, TTL change frequency, TTL range (max-min), fraction of TTLs below 300s               |
| **Domain name-based** | Character entropy of domain name string, domain registration age                                  |

**Classification Pipeline:**

A C4.5 decision tree classifier trained via 10-fold cross-validation on labeled benign and malicious domain records. C4.5 was chosen specifically for interpretability — the resulting decision rules are human-readable, allowing analysts to understand and override individual flagging decisions. The classifier outputs a binary malicious/benign label per domain.

**Datasets and Deployment:**

- Offline evaluation: 100 billion DNS requests from a large ISP's passive sensors
- Live deployment: 2-week ISP deployment for operational validation
- Ground truth: existing blacklists for spam, botnet C2, drive-by download, and phishing
- Detected categories: botnet command-and-control, spam relays, phishing sites, drive-by download delivery networks

**Key Results:**

| Metric                                             | Value                    |
|----------------------------------------------------|--------------------------|
| Classifier accuracy (10-fold CV)                   | ~98%                     |
| False positive rate (offline)                      | ~0.1%                    |
| Avg. malicious domain lifespan (ISP deployment)    | 1.2 days                 |
| Feature set size                                   | 15 (NDSS) / 14 (TISSEC)  |

**Detailed Methodology Notes:**

- **Change-point detection:** One of the time-based features detects sudden spikes in DNS query volume — characteristic of botnet activation events where all infected hosts simultaneously query a C2 domain. This makes EXPOSURE sensitive to launch events that NOTOS's slower variance features may miss.
- **Feature reduction:** The 15th feature was dropped in the TISSEC extended version after analysis showed it added variance without improving accuracy; information gain analysis guided the reduction. The 14-feature set achieved lower false positive rates on ISP deployment data.
- **C4.5 choice rationale:** Decision trees produce auditable decision paths per flagged domain, enabling analysts to validate or override decisions. Purely black-box classifiers (SVMs, neural networks) were available but considered less deployable for the operational context where analyst trust in the system is critical.
- **Passive DNS collection:** DNS data was anonymized at collection time (query sources hashed; answer IPs preserved); feature extraction operates on this anonymized corpus without tracking individual users.

**Limitations:**

- **Time-window dependency:** Time-based and TTL-based features require a minimum observation window (days to weeks) to compute meaningful statistics. A domain launched and used within hours cannot accumulate the temporal evidence needed for confident classification — it would produce sparse feature vectors and be defaulted to benign. Given the measured 1.2-day average malicious lifespan, EXPOSURE may structurally miss the most short-lived domains.
- **Single-ISP coverage bias:** Domains queried exclusively through private/enterprise DNS resolvers, DoH/DoT encrypted resolvers, or users of a different ISP leave no trace in EXPOSURE's passive data. Targeted attacks against specific organizations using corporate DNS infrastructure are entirely invisible.
- **Static blacklist circular ground truth:** Malicious labels come from existing blacklists (spam trackers, botnet databases, phishing feeds). EXPOSURE is trained to detect what blacklists already know, then evaluated on held-out samples from the same sources. Novel threat categories not yet covered by any blacklist cannot appear in the training data — the system is fundamentally limited to detecting variations of known threat categories.
- **No adversarial robustness:** An attacker who optimizes against EXPOSURE's features registers through reputable registrars, uses stable cloud IPs with normal TTL values (3600s), limits daily query volume, and selects low-entropy human-readable domain names — all of which score as benign across all four feature categories. The 1.2-day average lifespan in the ISP deployment suggests operators cycle infrastructure before EXPOSURE can accumulate enough signal.
- **Domain names only, not IP addresses:** Like NOTOS, EXPOSURE terminates at the domain classifier; resolved IP addresses are inputs to features (distinct IPs/day) but not independent threat indicators. For IP-based threat tracking — the thesis's approach — EXPOSURE provides no mechanism to assign reputation to an IP hosting many domains with individually benign DNS behavior.
- **Binary classification without confidence scores:** C4.5 produces binary labels, not calibrated probability estimates. Downstream triage (analyst prioritization) cannot be risk-stratified without confidence scores; all flagged domains receive equal analyst attention regardless of evidence strength.

**Discussion Questions:**

- **Q: EXPOSURE uses a C4.5 decision tree rather than a more powerful classifier (SVM, neural network). Is this a principled choice or a limitation of the era?**  
  For the 2011 problem formulation — small, well-engineered feature set, large labeled training corpus, operational deployment requiring analyst trust — C4.5 is a principled choice. The decision tree's performance ceiling is not significantly below that of more complex classifiers when the feature set is well-calibrated and training data is abundant. The interpretability benefit is real: each flagged domain comes with an auditable decision path (e.g., "TTL < 300s AND distinct IPs/day > 5 AND domain age < 30 days") that an analyst can validate or override. A neural network achieving 1–2% better accuracy at the cost of uninterpretable decisions would have been less deployable in an operational NOC context.

- **Q: The features require a time window of DNS query history. For domains used in short bursts (less than 24 hours), what does EXPOSURE actually observe?**  
  Very short-lived domains accumulate few observations within the classifier's time window. The time-based features (distinct IPs/day, volume change-point) degrade to point estimates with high variance; TTL features may have only one or two observations. Effectively, EXPOSURE cannot reliably classify a domain until it has been queried for 1–2 days — by which time the 1.2-day-average-lifespan malicious domains are already retired. This creates a fundamental tension between evidence accumulation (needing time) and detection timeliness (needing to act before the domain is already gone), which MANTIS's infrastructure-graph approach explicitly attempts to resolve.

- **Q: EXPOSURE operates at domain-name level. For the thesis, which tracks IP addresses, what translation step is needed and what errors does it introduce?**  
  Translating EXPOSURE's domain reputation to IP-level tracking requires resolving each flagged domain to its current IP at collection time. This introduces: (1) many-to-many ambiguity — a flagged domain may resolve to multiple IPs (CDN, load balancing), so "the flagged IP" is undefined; (2) false IP associations — a flagged domain may share IPs with benign co-hosted domains, propagating malicious reputation to IPs serving unrelated legitimate content; (3) temporal staleness — a domain's EXPOSURE reputation score persists under the domain name, but its resolved IPs change over time, causing stale malicious-IP associations if not continuously re-resolved. These are precisely the errors the thesis encounters when converting OpenPhish domain URLs to trackable IP addresses.

- **Q: EXPOSURE was published in 2011. What single change in the threat landscape most undermines its validity today?**  
  The widespread adoption of CDN-hosted infrastructure by sophisticated threat actors. In 2011, malicious domains typically had: many IPs (fast-flux), unstable TTLs, low-quality registrations, and high-entropy algorithmically generated names — all directly visible in EXPOSURE's features. By 2024, sophisticated campaigns use stable CDN IPs (Cloudflare, Fastly), long TTLs (as configured by CDN), reputable registrars, and human-readable brand-impersonation names. EXPOSURE would score these as benign across all four feature categories because the observable DNS behaviors it was trained on have been deliberately engineered out of modern sophisticated malicious infrastructure.

**Relevance to TLScope (WWW '24):** NOTOS and EXPOSURE represent the class of systems TLScope's ground-truth IPs are implicitly measured against when they don't appear in public feeds. Both systems operate on DNS query behavior — a fundamentally different signal from TLScope's active TLS fingerprinting. A server that TLScope identifies as malicious via TLS behavior may simultaneously score as benign in NOTOS/EXPOSURE (stable DNS behavior, low IP churn), explaining why DNS-based reputation feeds sometimes miss TLScope-identified infrastructure. TLScope's active probing approach sidesteps NOTOS/EXPOSURE's passive-DNS time-window limitation entirely — it can classify a server the moment it is first scanned, before any DNS query history has accumulated.

**Relevance to NetScan Thesis:** NOTOS and EXPOSURE operationalize the reputation-system design that public TI feeds approximate. The thesis's six providers each compute something analogous to a domain/IP reputation score — the thesis's contribution is empirically measuring the *latency and coverage* of these operational reputation systems relative to a ground truth that NOTOS/EXPOSURE-style approaches would miss. Several specific connections:

1. **Detection lag explanation:** NOTOS/EXPOSURE require days of DNS query history to build feature evidence; if the thesis's TLScope-identified IPs are used only in short-burst campaigns (analogous to EXPOSURE's 1.2-day malicious lifespan), public feeds may have the same time-window limitation — unable to classify until evidence accumulates, by which time the threat may already have rotated. The thesis's measured detection lag may reflect this evidence accumulation delay rather than provider inattention.

2. **Provider agreement and reputation threshold:** NOTOS outputs a continuous score with a tunable threshold; each provider likely implements its own threshold. Low-agreement IPs in the thesis (flagged by one provider but not others) may sit near each provider's decision boundary — their reputation score just crosses one provider's threshold but not others'. This framing explains partial agreement as a natural consequence of continuous-score threshold diversity rather than independent detection decisions.

3. **IP vs. domain reputation gap:** Both NOTOS and EXPOSURE operate on domain names; many public feeds (especially Cinsscore and AbuseIPDB) operate on raw IP addresses. The thesis's data spans both types: domain-based indicators (OpenPhish) and IP-based indicators (Cinsscore, AbuseIPDB). The detection lag difference between these provider types may reflect the fundamental architectural difference between domain-reputation systems (which need DNS query history) and IP-reputation systems (which need abuse report volume) — each with different evidence accumulation dynamics.

---
