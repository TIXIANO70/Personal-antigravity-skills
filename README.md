# 🚀 Personal Antigravity Skills

![Antigravity CLI](https://img.shields.io/badge/Antigravity_CLI-Compatible-blue)
![Python 3.10+](https://img.shields.io/badge/Python-3.10%2B-blue)
![uv](https://img.shields.io/badge/uv-Package_Manager-purple)
![License](https://img.shields.io/badge/License-MIT-green)

A curated collection of autonomous agentic skills and MCP server integrations for the [Antigravity CLI](https://antigravity.google) ecosystem. These skills equip your AI coding and research agents with structured workflows for brainstorming, code auditing, deep web research, course generation, and scientific paper digestion.

---

## 📦 Skills Catalog

| Skill | Description | Size |
|---|---|---|
| **[`brainstorming`](./skills/brainstorming)** | Autonomous multi-step design and requirement validation workflow. Includes a real-time Visual Companion UI. | ~72 KB |
| **[`code_analyzer`](./skills/code_analyzer)** | Professional-grade code auditing framework. Scans for security (OWASP Top 10), performance, architecture, quality, testing, and dependencies. | ~127 KB |
| **[`Deep-web-research`](./skills/Deep-web-research)** | Autonomous multi-step web research framework. Produces detailed, objective, and strictly cited research reports. | ~14 KB |
| **[`obsidian_course_generator`](./skills/obsidian_course_generator)** | Transforms code repositories and technical documentation into progressive, self-paced Obsidian learning courses. | ~28 KB |
| **[`paper_digest`](./skills/paper_digest)** | Deep scientific paper analyst. Performs critical methodological evaluation ($n$, $p$, $d/\eta^2$, bias risk, confidence score) and evidence synthesis. | ~29 KB |

---

## 🛠️ Installation

### Quick Install (Recommended)

1. Clone this repository:
   ```bash
   git clone https://github.com/TIXIANO70/Personal-antigravity-skills.git
   cd Personal-antigravity-skills
   ```

2. Run the installer script:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```

   The installer will:
   - Verify/install `uv` (modern Python tool runner).
   - Install/update `paper-search-mcp`.
   - Symlink all 5 skills into your `~/.gemini/config/skills/` directory.
   - Configure or notify about `mcp_config.json`.

3. Restart your Antigravity CLI agent to load the new skills.

### Manual Installation (Individual Skills)

If you only want specific skills, you can manually symlink the individual skill folders into your `~/.gemini/config/skills/` directory:

```bash
ln -s "$(pwd)/skills/paper_digest" ~/.gemini/config/skills/paper_digest
```

---

## 🔌 MCP Servers: Paper Search (`paper-search`)

The `paper_digest` skill leverages the `paper-search` MCP server to query academic repositories, resolve DOIs, and download research papers directly into your environment.

### Supported Databases
- **arXiv** (Physics, CS, AI, Math, Quantitative Biology)
- **PubMed / PMC** (Biomedical, Physiology, Sports Medicine, Neuroscience)
- **Crossref & DOI Resolution** (Global academic publisher catalog)
- **Semantic Scholar** (Citation graphs, influence scores, and paper abstracts)
- **bioRxiv & medRxiv** (Biological and health sciences preprints)
- **OpenAlex, DBLP, Zenodo, CORE, Europe PMC**

### Configuration (`mcp_config.json`)

Add the `paper-search` server to your `~/.gemini/config/mcp_config.json`:

```json
{
  "mcpServers": {
    "paper-search": {
      "command": "uvx",
      "args": [
        "paper-search-mcp"
      ]
    }
  }
}
```

Or install it as a persistent tool via `uv`:
```bash
uv tool install paper-search-mcp
```

---

## 🔍 Detailed Skill Descriptions

### 1. `brainstorming`
Enforces a "think before you code" philosophy through a structured 9-step process. It explores project context, clarifies requirements, proposes design approaches, and writes a formal specification document *before* implementation begins.
- **Features:** Strict implementation gate, Subagent spec reviewer, Node.js visual companion server for real-time UI mockups.
- **Trigger Phrases:** *"I have an idea for a feature"*, *"Let's design a new component"*, *"Help me plan out..."*

### 2. `code_analyzer`
Acts as a Senior Code Quality & Security Analyst. Executes multi-dimensional audits across 6 core areas: Security (OWASP Top 10, CWE), Performance, Architecture (SOLID, DRY), Quality, Testing, and Dependencies.
- **Features:** Auto-detects tech stack, orchestrates subagents for deep audits, generates scored reports (Standard Markdown or Obsidian Vault).
- **Trigger Phrases:** *"Audit this project"*, *"Review my code for security vulnerabilities"*, *"Analyze the architecture"*.

### 3. `Deep-web-research`
An advanced web research agent that strictly cites sources and avoids relying on LLM pre-trained knowledge.
- **Features:** Multi-pass iterative search, handles complex deep-dives (7-10+ searches), generates specialized reports (Exploratory, Comparison, Technical, Market, Historical).
- **Trigger Phrases:** *"Research the current state of..."*, *"Compare framework A vs framework B"*, *"Find documentation on..."*

### 4. `obsidian_course_generator`
Analyzes technical source materials (codebases, documentation, papers) and autonomously transforms them into progressive, self-paced learning courses optimized for native rendering in Obsidian.
- **Features:** Mastery-Based Learning, Spaced Repetition, uses literal snippets from the source project, outputs GFM Markdown with YAML frontmatter, callouts, and Mermaid diagrams.
- **Trigger Phrases:** *"Create a course from this repo"*, *"Generate a learning path for this documentation"*, *"Turn this project into a tutorial"*.

### 5. `paper_digest`
Scientific literature analyst and evidence synthesizer. Deconstructs academic papers, tests experimental rigor against a formal methodological rubric, extracts statistical metrics ($n$, $p$, Cohen's $d$, $\eta_p^2$, 95% CI), and outputs structured digests.
- **Features:** arXiv/PubMed/DOI querying via `paper-search` MCP, rigorous evidence grading, dual-mode output (Obsidian Wiki notes with atomic concepts and bidirectional backlinks, or Standalone Markdown reports).
- **Trigger Phrases:** *"Digest this paper"*, *"Analyze this study"*, *"Evaluate paper methodology"*, *"Review paper 2301.12345"*.

---

## 📝 Requirements

- [Antigravity CLI](https://antigravity.google)
- **Python 3.10+** and [**uv**](https://astral.sh/uv) (for running `paper-search-mcp`)
- **Node.js 18+** (Optional: required for the Visual Companion in `brainstorming`)
- **Obsidian** (Recommended: for viewing `code_analyzer` vaults, `obsidian_course_generator` courses, and `paper_digest` notes)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
