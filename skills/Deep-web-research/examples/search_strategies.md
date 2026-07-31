# Search Strategy Patterns

## Query Formulation Rules

### Pass 1 — Broad Discovery
Use varied query structures to avoid search engine bias:

| Strategy | Example for "Rust async runtime performance" |
|---|---|
| **Direct** | `Rust async runtime performance benchmarks 2026` |
| **Comparative** | `Tokio vs async-std vs smol performance comparison` |
| **Problem-oriented** | `Rust async performance bottlenecks common issues` |
| **Authority-seeking** | `Rust async runtime official benchmarks site:github.com` |
| **Recency-biased** | `Rust async runtime improvements 2026` |

### Pass 2 — Targeted Deep-Dive
Refine using terminology discovered in Pass 1:
- Use specific library/tool names found in initial results
- Add version numbers when relevant
- Target specific file types: `filetype:pdf` for papers, `site:reddit.com` for community sentiment

### Pass 3 — Gap Analysis
Look for what's **missing**:
- Counterarguments: `"problems with X"`, `"X criticism"`, `"X alternatives"`
- Edge cases: `"X limitations"`, `"X doesn't work for"`
- Future direction: `"X roadmap"`, `"future of X"`

## Source Prioritization

### Tier 1 — Primary (Always Prefer)
- Official documentation (`docs.X.com`, `.gov`, `.edu`)
- Original research papers
- Official blog posts from project maintainers
- GitHub repos (README, CHANGELOG, Issues)

### Tier 2 — Secondary (Good Supplemental)
- Reputable tech publications (InfoQ, The New Stack, ArsTechnica)
- Conference talks and slides
- Well-known personal blogs from domain experts

### Tier 3 — Tertiary (Use With Caution)
- Stack Overflow (verify answer recency and vote count)
- Reddit threads (verify subreddit reputation)
- Medium articles (verify author credibility)

### Avoid
- Content farms (sites with excessive ads, thin content)
- Automatically generated / AI-generated content aggregators
- Outdated results (> 2 years for fast-moving tech topics)
