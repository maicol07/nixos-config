---
name: refactor-audit
description: Read-only codebase audit and incremental, atomic-phase refactoring plan that preserves existing behavior.
disable-model-invocation: true
---

# Objective
Audit and incrementally refactor the codebase (scope: $ARGUMENTS if provided, otherwise the entire repository) to reduce technical debt, eliminate redundancy, and improve maintainability while **preserving 100% of existing behavior**.

# Constraints
- **Read-only in Phase 1:** Do not modify, create, or format any files until explicit approval is given.
- **Zero behavioral changes:** Do not add features or fix bugs during refactoring. Report discovered bugs or security risks in a separate section.
- **No over-engineering:** Prefer flat, explicit code; do not introduce new abstractions for logic used fewer than 3 times.
- **Surgical diffs:** Touch only the files listed in the approved phase; no unrelated reformatting or unrequested renames.
- **Mandatory verification:** Every phase must end with build, typecheck, linter, and test suite passing.
- **Output language:** Respond in the language of the current conversation (or follow global language instructions if no prior context exists).

# Phase 1 — Audit & Plan (run now)
Analyze the codebase and produce:
1. **Invariants:** Public contracts and critical flows that must not change.
2. **Opportunities (ranked by Value/Risk):**
   - *Low risk:* dead code, unused imports/dependencies, clear duplication, deeply nested conditionals, outdated idioms.
   - *Medium risk:* simplifying monolithic modules/functions, tighter typing.
   - *High risk:* cross-cutting patterns, state management, core dependencies.
3. **Test gaps:** Areas requiring characterization tests before refactoring.
4. **Bugs / Security:** List only (out of scope for refactoring).
5. **Atomic execution plan (1 phase = 1 commit):** For each phase specify goal, exact file paths, verification commands, and risk level.

Stop after Phase 1 and wait for approval.

# Phase 2 — Execution (only after approval)
For each approved phase:
1. Write missing characterization tests first and verify they pass.
2. Apply only the approved transformation.
3. Run verification commands (build, typecheck, lint, test).
4. Report a brief diff summary and verification results, then stop.
