---
type: project
created: 2026-12-13
updated: 2026-12-13
---

# Technical Decisions — `hello_app`

- Target platforms: Android & iOS mobile-first (`material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8`).
- Architecture & state management: Intentionally kept standard/unopinionated Flutter for now; confirm with the user before introducing external state management packages (e.g., Riverpod, BLoC, Provider).
- `vudovn/ag-kit` installed selectively (12 agents, 29 skills, 6 rules, 11 workflows) to stay focused on Flutter mobile development.
