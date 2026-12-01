# inventive-problem-solver

TRIZ (G. Altshuller) contradiction-solving for coding agents: two skills, an automatic
prompt trigger, and deterministic offline gates. The methodology core is domain-independent
and proven on technical, software, organizational and "impossible" tasks; domain tools
(matrix, substance-field, effects, business bridge) are packs selected by a router, not a
compulsory sequence.

An inventive problem is solved by RESOLVING a contradiction, never by compromise.

## What's inside

```
skills/inventive-problem-solving/   core 8-step algorithm + router + packs:
                                       principles-40.md, matrix.md (39x39, canonical [K],
                                       hash-pinned), effects.md, bridge-org.md,
                                       modern-overlay.md, intake.md (raw-text -> task
                                       passport), reference.md, FORK.md (layering model)
skills/demand-validation/           validates that a solution is actually NEEDED using
                                     costly real-world signals, not opinions
                                     (Mom Test / validated learning / pre-mortem)
plugins/inventive-trigger/          OpenCode plugin: deterministically attaches the two
                                     skills when a prompt names a blocker, a forced
                                     compromise, TRIZ terms, or demand questions;
                                     JS regexes use Cyrillic inflection classes (\b/\w
                                     are ASCII-only - the historical bug this repo's
                                     gate keeps dead)
```

## Install (OpenCode)

1. Copy `skills/inventive-problem-solving` and `skills/demand-validation` into
   `~/.config/opencode/skills/` (works with any agent that reads SKILL.md skill folders).
2. Add the plugin to the `plugins` array of `opencode.json(c)`:

```jsonc
"plugins": ["<abs-path>/plugins/inventive-trigger"]
```

Kill switch: create a file named `OFF` next to `index.js` to disable the trigger without
editing config. The skills themselves still decide whether they apply and may honestly
skip - the trigger only guarantees they are looked at.

## Gates (deterministic, offline, no model, no network)

```
powershell -NoProfile -ExecutionPolicy Bypass -File skills/inventive-problem-solving/check.ps1
# expect: TOOLVER=1.0.0 / BAD=0        (integrity, CJK-artifact, catalog <-> disk, mechanisms)

powershell -NoProfile -ExecutionPolicy Bypass -File skills/inventive-problem-solving/check-matrix.ps1
# expect: TOOLVER=1.0.0 / MATRIXDIFF=0 / 1521  (matrix.md vs the pinned canonical transcription)

powershell -NoProfile -ExecutionPolicy Bypass -File skills/inventive-problem-solving/tests/<name>-negtest.ps1
# 8 red tests, each prints OK markers; skills/demand-validation/check.ps1 + tests/negtest.ps1 too

node --test        # in plugins/inventive-trigger: 59 regex cases (positives + rejected noise)
```

Every negtest follows the red-test-first contract (see
`skills/inventive-problem-solving/tests/README.md`): assert a green baseline, inject the
mutation, verify the injection landed, judge the verdict by the exact reason string - never
by bare exit code.

The canonical matrix reference `tests/matrix-canonical.txt` is our own transcription of
the reconciled facts (1521 cells, SHA256-pinned by content hash in `check-matrix.ps1`).
Its values were verified against the Altshuller Foundation page
www.altshuller.ru/triz/technique2.asp (provenance in `tests/README.md`); the page
itself is NOT redistributed: the Foundation allows citation with a link, full
republication requires a written contract. Re-reconciling the facts against the live
site is a deliberate act, not an automatic check.

## Methodology layers

`[K]` canonical (immutable, hash-pinned) vs `[H]` our layer (each item verified by a
behavioral case or textbook science) - rules and provenance in
`skills/inventive-problem-solving/FORK.md`. Behavioral rubric runs and their verdicts are
journalled in `tests/RESULTS.md` per skill.

## Versioning

Semver tags `vX.Y.Z` match `plugins/inventive-trigger/package.json`; changes are listed in
`CHANGELOG.md`. Gate scripts stamp `TOOLVER`.

## Attribution and licensing

The TRIZ base is G.S. Altshuller ("Creativity as an Exact Science", 1979; "The Algorithm
of Invention", 1973); the matrix values were reconciled against the Altshuller Foundation
site (www.altshuller.ru) and ship as a facts transcription in our own format - the
site page content is not redistributed. This is an independent project, not an
official or authorized Foundation distribution. The modern-family sources we did NOT copy
and why are documented in FORK.md. MIT (LICENSE) covers the original text and code of this
repository.
