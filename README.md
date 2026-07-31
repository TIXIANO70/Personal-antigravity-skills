# 🚀 Personal Antigravity Skills

![Antigravity CLI](https://img.shields.io/badge/Antigravity_CLI-Compatible-blue)
![License](https://img.shields.io/badge/License-MIT-green)

A collection of autonomous agentic skills for the [Antigravity CLI](https://antigravity.google) ecosystem. These skills enhance your agents with powerful workflows for brainstorming, code auditing, deep web research, and course generation.

## 📦 Skills Catalog

| Skill | Description | Size |
|---|---|---|
| **[`brainstorming`](./skills/brainstorming)** | Autonomous multi-step design and requirement validation workflow. Includes a real-time Visual Companion UI. | ~72 KB |
| **[`code_analyzer`](./skills/code_analyzer)** | Professional-grade code auditing framework. Scans for security (OWASP Top 10), performance, architecture, quality, testing, and dependencies. | ~127 KB |
| **[`Deep-web-research`](./skills/Deep-web-research)** | Autonomous multi-step web research framework. Produces detailed, objective, and strictly cited research reports. | ~14 KB |
| **[`obsidian_course_generator`](./skills/obsidian_course_generator)** | Transforms code repositories and technical documentation into progressive, self-paced Obsidian learning courses. | ~28 KB |

---

## 🛠️ Installation

### Quick Install (All Skills)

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

   This will create symlinks for all skills in your `~/.gemini/config/skills/` directory (or the directory specified by `$GEMINI_CONFIG_DIR`).

3. Restart your Antigravity CLI agent to load the new skills.

### Manual Installation (Individual Skills)

If you only want specific skills, you can manually copy or symlink the individual skill folders into your `~/.gemini/config/skills/` directory:

```bash
ln -s "$(pwd)/skills/code_analyzer" ~/.gemini/config/skills/code_analyzer
```

---

## 🔍 Detailed Skill Descriptions

### 1. `brainstorming`
This skill enforces a "think before you code" philosophy. It forces the agent into a structured 9-step process to explore project context, ask clarifying questions, propose design approaches, and write a formal specification document *before* any implementation begins.
- **Features:** Strict implementation gate, Subagent spec reviewer, Node.js visual companion server for UI mockups.
- **Trigger Phrases:** *"I have an idea for a feature"*, *"Let's design a new component"*, *"Help me plan out..."*

### 2. `code_analyzer`
Acts as a Senior Code Quality & Security Analyst. It runs a multi-dimensional audit across 6 core areas: Security, Performance, Architecture, Quality, Testing, and Dependencies.
- **Features:** Auto-detects tech stack, orchestrates subagents for deep audits, generates a scored report (Standard Markdown or Obsidian Vault).
- **Trigger Phrases:** *"Audit this project"*, *"Review my code for security vulnerabilities"*, *"Analyze the architecture"*.

### 3. `Deep-web-research`
An advanced web research agent that strictly cites its sources and avoids relying on LLM pre-trained knowledge.
- **Features:** Multi-pass iterative search, handles complex deep-dives (7-10+ searches), generates specialized reports (Exploratory, Comparison, Technical, Market, Historical).
- **Trigger Phrases:** *"Research the current state of..."*, *"Compare framework A vs framework B"*, *"Find documentation on..."*

### 4. `obsidian_course_generator`
Analyzes technical source materials (codebases, documentation, papers) and autonomously transforms them into progressive, self-paced learning courses optimized for native rendering in Obsidian.
- **Features:** Mastery-Based Learning, Spaced Repetition, uses literal snippets from the source project, outputs GFM Markdown with YAML frontmatter, callouts, and Mermaid diagrams.
- **Trigger Phrases:** *"Create a course from this repo"*, *"Generate a learning path for this documentation"*, *"Turn this project into a tutorial"*.

---

## 📝 Requirements

- [Antigravity CLI](https://antigravity.google)
- **Node.js** (Only required if you use the Visual Companion in the `brainstorming` skill)
- **Obsidian** (Recommended for viewing `code_analyzer` vaults and `obsidian_course_generator` output)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
