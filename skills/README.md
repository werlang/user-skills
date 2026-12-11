# Skill definitions

Each checked-in skill directory in this folder has a `SKILL.md` entrypoint. The
entrypoint is the authoritative definition; this catalog is an index for people
choosing which skill to read.

## Browser, discovery, and tooling

| Skill | Use it for | Definition |
| --- | --- | --- |
| `browser-control` | Choosing and driving a browser: the user's real logged-in Chrome over CDP (`scripts/cdp.mjs`), chrome-devtools MCP with `--autoConnect`, agent-browser, an isolated browser, or the Claude in Chrome extension; shared rules for reading, recording UI requests, safe writes, verification and screenshots. | [`SKILL.md`](browser-control/SKILL.md) |
| `context7-mcp` | Fetching current library and framework documentation or code examples through Context7. | [`SKILL.md`](context7-mcp/SKILL.md) |
| `find-skills` | Discovering and installing skills that match a user's requested capability. | [`SKILL.md`](find-skills/SKILL.md) |
| `herdr` | Creating desktop spaces and named tabs, running interactive agents in Herdr, and controlling TUI panes, tabs, workspaces, and saved SSH machines. | [`SKILL.md`](herdr/SKILL.md) |
| `hex` | Reading Hex's local dictation history and meeting transcripts, or driving Hex dictation, settings, vocabulary, and models from the command line; everything local, no cloud API. | [`SKILL.md`](hex/SKILL.md) |
| `hex-annotate` | Reading Hex Annotate screen captures (`.hexannotation` and legacy `.scrawl` bundles): inspecting marks, zooming into moments, extracting frames, and tracing capture routing with `hex annotate`. | [`SKILL.md`](hex-annotate/SKILL.md) |

## API and application structure

| Skill | Use it for | Definition |
| --- | --- | --- |
| `api-building` | Reusable Node.js APIs, Express routes, middleware, authentication, and API starter structures. Automatically enforces security defense (auth, IDOR, input validation DTOs, rate limiting, security headers) and clean code standards. | [`SKILL.md`](api-building/SKILL.md) |
| `entity-models` | Class-based API entities, relations, persistence methods, and model coordination. Enforces mass assignment defense and IDOR ownership scoping. | [`SKILL.md`](entity-models/SKILL.md) |
| `mysql-helper` | MySQL helper layers with public CRUD methods and private query execution. Enforces strict SQL injection defense via parameterized queries and identifier whitelisting. | [`SKILL.md`](mysql-helper/SKILL.md) |
| `web-frontend` | Server-rendered Express frontends with render middleware, page entries, components, helpers, and API-backed models. Automatically triggers frontend-design, impeccable, and css-standards for UI pages, and security-defense-and-mitigation for headers, cookies, and CSRF. | [`SKILL.md`](web-frontend/SKILL.md) |

## Review, testing, and delivery

| Skill | Use it for | Definition |
| --- | --- | --- |
| `audit-project-context` | Auditing README files, prompts, skills, agents, and instructions against the actual codebase. | [`SKILL.md`](audit-project-context/SKILL.md) |
| `code-review` | Risk-calibrated review of a diff (Trunk vs Leaf) on standards, spec, evidence, and launch-readiness, with independent red-team discovery, gated cross-examination plus adjudication, auto-fix with regression tests, and closed-loop re-review until clean. | [`SKILL.md`](code-review/SKILL.md) |
| `git-change-workflow` | Choosing current-branch fast tracks, dedicated branches, or isolated worktrees; atomic Conventional Commits that may span files, with guardrails against generated or oversized bulk; merging; and following or creating a repository's `CONTRIBUTING.md`. | [`SKILL.md`](git-change-workflow/SKILL.md) |
| `tech-lead` | Leading a multi-agent delivery without implementing: kickoff with a definition of done and day-1 recordings, a two-layer default topology (lead, workers, one reviewer per milestone; supervisor as an optional seat), per-seat model defaults, round budgets and a high-only severity gate, proof-based verdicts, Herdr-tab dispatch, a 30-minute stall watch with resume after quota walls, and a closed escalation list. Absorbs the former `supervisor` skill. | [`SKILL.md`](tech-lead/SKILL.md) |
| `testing` | Behavior testing for any code change — tiered Trunk/Branch/Leaf effort, human-anchored oracles, falsification triad, freeze guard, and mutation/sabotage verification. | [`SKILL.md`](testing/SKILL.md) |
| `ui-ux-auditor` | Auditing a product journey or interface through browser-based user-flow validation. Pairs with frontend-design and impeccable for visual craft and aesthetic review alongside functional testing. | [`SKILL.md`](ui-ux-auditor/SKILL.md) |

## Documentation and agent context

| Skill | Use it for | Definition |
| --- | --- | --- |
| `bootstrap-project-skills` | Bootstrapping or refreshing a repository's own project skills from the global ones: picking the relevant globals, localizing each to the codebase's verified facts and deviations, indexing and verifying them. | [`SKILL.md`](bootstrap-project-skills/SKILL.md) |
| `clean-code-and-oop` | Writing Clean Code, OOP architectures, SOLID principles, and safe refactoring. | [`SKILL.md`](clean-code-and-oop/SKILL.md) |
| `document-touched-code` | Adding focused JSDoc, docstrings, method comments, and maintainability comments to changed code. | [`SKILL.md`](document-touched-code/SKILL.md) |
| `documentation-maintenance` | Keeping documentation, agent guidance, comments, and validation instructions synchronized with implementation. | [`SKILL.md`](documentation-maintenance/SKILL.md) |
| `migrate-project-context` | Porting project docs, prompts, skills, and agent instructions into a different repository. | [`SKILL.md`](migrate-project-context/SKILL.md) |
| `skill-creator` | Designing and scaffolding new Codex skills. | [`SKILL.md`](skill-creator/SKILL.md) |
| `skill-optimizer` | Iteratively improving, updating, and hardening skills using multi-round adversarial review loops. | [`SKILL.md`](skill-optimizer/SKILL.md) |


## Communication and decision support

| Skill | Use it for | Definition |
| --- | --- | --- |
| `caveman` | Compressing responses into a terse, technically accurate communication style with selectable intensity levels. | [`SKILL.md`](caveman/SKILL.md) |
| `deep-research` | Multi-source research, topic analysis, and comprehensive report synthesis using coordinated research subagents. | [`SKILL.md`](deep-research/SKILL.md) |
| `grill-me` | Running a manually invoked relentless interview to sharpen a plan or design. | [`SKILL.md`](grill-me/SKILL.md) |
| `grilling` | Stress-testing a plan, decision, or idea through a recommended-answer interview. | [`SKILL.md`](grilling/SKILL.md) |
| `use-spark` | Accessing Spark email, calendar, contacts, and team data via the `spark` CLI. | [`SKILL.md`](use-spark/SKILL.md) |

## Product quality and security

| Skill | Use it for | Definition |
| --- | --- | --- |
| `css-standards` | Shared CSS tokens, entrypoint imports, scoped component styles, responsive conventions (media queries for pages, container queries for components), and modern platform defaults such as cascade layers, `color-scheme`, `dvh` and reduced-motion gating. Pairs with frontend-design and impeccable for visual identity and craft. | [`SKILL.md`](css-standards/SKILL.md) |
| `extract-design-md` | Reverse-engineering a design system (DESIGN.md) from frontend source code across React, Vue, Svelte, Angular, or plain CSS, or from a live website URL: components, stylesheets, Tailwind configs, theme definitions, and design tokens. | [`SKILL.md`](extract-design-md/SKILL.md) |
| `frontend-design` | Distinctive visual design, typography, custom palettes, and anti-template aesthetics. Automatically triggers and pairs with impeccable, css-standards, and ui-ux-auditor. | [`SKILL.md`](frontend-design/SKILL.md) |
| `impeccable` | Production implementation and technical frontend quality across visual hierarchy, craft, responsive behavior, and accessibility. Automatically pairs with frontend-design, css-standards, and ui-ux-auditor. | [`SKILL.md`](impeccable/SKILL.md) |
| `modern-web-guidance` | Pinned local copy of the browser vendors' 209 Modern Web Guidance guides on native HTML, CSS and client-side JS features, with browser-support fallbacks. Consulted by css-standards, impeccable and web-frontend before hand-rolling UI or adding front-end dependencies. | [`SKILL.md`](modern-web-guidance/SKILL.md) |
| `security-audit` | Security guidance and vulnerability review across codebases, APIs, services, CLI tools, libraries, and daemons. Runs the full six-phase audit workflow only for explicit audit, pen-test, or report-artifact requests. | [`SKILL.md`](security-audit/SKILL.md) |
| `security-defense-and-mitigation` | Authentication, authorization, bot defense, security headers, validation, escaping, and secure defaults. Automatically activates for backend APIs, entity models, database helpers, and web frontend routes. | [`SKILL.md`](security-defense-and-mitigation/SKILL.md) |
| `seo-optimizer` | Auditing, diagnosing, implementing, and verifying technical, on-page, international, content, indexing, structured-data, and performance SEO work. | [`SKILL.md`](seo-optimizer/SKILL.md) |

## Documents and spreadsheets

| Skill | Use it for | Definition |
| --- | --- | --- |
| `docs` | Creating, formatting, and collaborating on general editable documents (reports, proposals, SOPs, worksheets). | [`SKILL.md`](docs/SKILL.md) |
| `docx` | Creating, reading, editing, and manipulating Word documents (.docx/.dotx), tracked changes, XML run merging, and comments. | [`SKILL.md`](docx/SKILL.md) |
| `google-workspace` | Creating and editing Google Docs, Sheets, Slides, and Drive files via workspace connectors. | [`SKILL.md`](google-workspace/SKILL.md) |
| `pdf` | Processing PDF files: extracting text and tables, splitting/merging, filling forms, and OCR. | [`SKILL.md`](pdf/SKILL.md) |
| `pptx` | Creating, editing, and analyzing PowerPoint presentations (.pptx/.potx), slide layout duplication, and visual thumbnail QA. | [`SKILL.md`](pptx/SKILL.md) |
| `xlsx` | Creating, editing, and analyzing spreadsheets (.xlsx/.xlsm/.csv), formula recalculation, error validation, and financial modeling. | [`SKILL.md`](xlsx/SKILL.md) |

## Developer memory

| Skill | Use it for | Definition |
| --- | --- | --- |
| `obsidian-dev-brain` | Maintaining and querying persistent developer memory, architecture records, and component history. | [`SKILL.md`](obsidian-dev-brain/SKILL.md) |

## How to use a skill

1. Choose the narrowest skill matching the request.
2. Read its complete `SKILL.md` before taking action.
3. Follow links to skill-local `reference/`, `references/`, or `scripts/`
   directories when the skill requires them.
4. Use the repository code and configuration as the source of truth when the
   skill is applied to a project.
