---
type: project
created: 2026-12-13
updated: 2026-12-13
---

# Project Conventions — `hello_app`

## Platform & Stack
- Framework: Flutter (Dart SDK `^3.14.3`, supports dot shorthand syntax).
- Primary targets: Android & iOS (Mobile-first).
- Lints: `package:flutter_lints/flutter.yaml` via `analysis_options.yaml`.
- Development OS: Windows (PowerShell 5.1).

## Workflow
- Always run `flutter analyze` (and `flutter test` when relevant) before declaring Dart/Flutter changes complete.
- Keep `.agents/` and `AGENTS.md` tracked/unignored so Antigravity discovers rules and skills automatically.
