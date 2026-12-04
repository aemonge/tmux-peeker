# Graph Report - tmux-peeker  (2026-12-04)

## Corpus Check
- 63 files · ~34,796 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 4, .tape 1, .tmux 1)

## Summary
- 680 nodes · 2082 edges · 22 communities (20 shown, 2 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 428 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4284db50`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- testing.T
- Model
- main.go
- layout_test.go
- theme_test.go
- runner_test.go
- KeyMap
- tmux-peeker
- popup_test.go
- builds
- with
- install.sh
- steps
- .Output
- Installer: source-aware, version-honest install
- Changelog
- Code of Conduct
- bug_report.md
- feature_request.md
- test-fixture.sh
- pull_request_template.md
- github.com/aemonge/tmux-peeker

## God Nodes (most connected - your core abstractions)
1. `Model` - 62 edges
2. `KeyMap` - 35 edges
3. `updateModel()` - 32 edges
4. `NewModel()` - 27 edges
5. `runeKey()` - 26 edges
6. `enterInteractive()` - 26 edges
7. `withMock()` - 24 edges
8. `interactiveTestModel()` - 24 edges
9. `Theme` - 22 edges
10. `Session` - 17 edges

## Surprising Connections (you probably didn't know these)
- `Fixed` --references--> `renderPreview()`  [INFERRED]
  CHANGELOG.md → ui/preview.go
- `Theme colors` --references--> `Colors`  [INFERRED]
  CONTRIBUTING.md → theme/theme.go
- `Added` --references--> `CapturePaneTarget()`  [INFERRED]
  CHANGELOG.md → tmux/capture.go
- `Added` --references--> `ListWindows()`  [INFERRED]
  CHANGELOG.md → tmux/window.go
- `Added` --references--> `ListPanes()`  [INFERRED]
  CHANGELOG.md → tmux/window.go

## Import Cycles
- None detected.

## Communities (22 total, 2 thin omitted)

### Community 0 - "testing.T"
Cohesion: 0.08
Nodes (80): CommandRunner, SetRunner(), assertContainsAll(), mustKeyMap(), runeKey(), TestConfiguredCreateCancelCanKeepEscAlongsideControlKey(), TestConfiguredGlobalQuitWorksFromModalMode(), TestConfiguredHelpBindingTogglesHelp() (+72 more)

### Community 1 - "Model"
Cohesion: 0.07
Nodes (26): Window, interactiveTick(), loadPanes(), loadSessions(), loadWindows(), refreshPreview(), tick(), captureInteractiveWindow() (+18 more)

### Community 2 - "main.go"
Cohesion: 0.06
Nodes (58): cachedGitInfo, detectGitInfo(), LookupGitInfo(), readBranch(), readBranchFromWorktreeGitFile(), TestDetectGitInfoDetachedHead(), TestDetectGitInfoNormalRepo(), TestDetectGitInfoNotARepo() (+50 more)

### Community 3 - "layout_test.go"
Cohesion: 0.07
Nodes (60): TestRenderSwitcherHelpIsACompactCard(), interactiveIndicatorRow(), interactiveNotice(), renderInteractiveView(), drawBorder(), drawTitledBorder(), fixedBox(), overlayCentered() (+52 more)

### Community 4 - "theme_test.go"
Cohesion: 0.05
Nodes (42): configuredKeyMap(), configuredThemeName(), configuredThemeNameFrom(), configureTheme(), joinWith(), keyMapFromSettings(), main(), runTUI() (+34 more)

### Community 5 - "runner_test.go"
Cohesion: 0.08
Nodes (45): [0.2.0] - 2026-09-30, Added, Changed, Fixed, Removed, CapturePane(), CapturePaneTarget(), TestCapturePaneTarget_Pane() (+37 more)

### Community 6 - "KeyMap"
Cohesion: 0.09
Nodes (27): createModel, filterModel, KeyMap, canonicalKey(), cloneBindings(), conflictWithinContext(), DefaultKeyMap(), NewKeyMap() (+19 more)

### Community 7 - "tmux-peeker"
Cohesion: 0.07
Nodes (26): Building, Code style, Commit messages, Contributing to tmux-peeker, Development setup, License, Making changes, Prerequisites (+18 more)

### Community 8 - "popup_test.go"
Cohesion: 0.13
Nodes (26): findTmuxConf(), findTmuxConfLocal(), getTmuxVersion(), isOhMyTmux(), OpenPopup(), popupBindLine(), popupCommandArgs(), SetupKeybind() (+18 more)

### Community 9 - "builds"
Cohesion: 0.10
Nodes (19): archives, format, name_template, before, hooks, builds, binary, env (+11 more)

### Community 10 - "with"
Cohesion: 0.11
Nodes (18): GITHUB_TOKEN, jobs, release, name, on, push, permissions, contents (+10 more)

### Community 11 - "install.sh"
Cohesion: 0.26
Nodes (17): ask(), detect_platform(), fail(), go_bin_dir(), in_source_checkout(), info(), install_binary(), install_from_source() (+9 more)

### Community 12 - "steps"
Cohesion: 0.12
Nodes (15): jobs, test, name, on, pull_request, push, branches, branches (+7 more)

### Community 13 - ".Output"
Cohesion: 0.18
Nodes (4): execRunner, execTmuxRunner, recordingRunner, stubTmuxRunner

### Community 14 - "Installer: source-aware, version-honest install"
Cohesion: 0.22
Nodes (8): Background, Decisions, Goal, Installer: source-aware, version-honest install, Out of scope, Steps, Validation (A — release route), Verification

### Community 15 - "Changelog"
Cohesion: 0.25
Nodes (7): [0.1.0] - 2026-03-30, [0.2.1] - 2026-12-04, Added, Changelog, Fixed, Fixed, [Unreleased]

### Community 16 - "Code of Conduct"
Cohesion: 0.29
Nodes (6): Attribution, Code of Conduct, Enforcement, Our Pledge, Our Standards, Scope

### Community 17 - "bug_report.md"
Cohesion: 0.29
Nodes (6): Actual behavior, Description, Environment, Expected behavior, Screenshots, Steps to reproduce

### Community 18 - "feature_request.md"
Cohesion: 0.50
Nodes (3): Alternatives considered, Problem, Proposed solution

### Community 19 - "test-fixture.sh"
Cohesion: 1.00
Nodes (3): setup(), test-fixture.sh script, teardown()

## Knowledge Gaps
- **1 isolated node(s):** `github.com/aemonge/tmux-peeker`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 108 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Model` connect `Model` to `testing.T`, `main.go`, `layout_test.go`, `KeyMap`?**
  _High betweenness centrality (0.094) - this node is a cross-community bridge._
- **Are the 22 inferred relationships involving `updateModel()` (e.g. with `.Update()` and `TestCancelKillReturnsToListWithoutCommands()`) actually correct?**
  _`updateModel()` has 22 INFERRED edges - model-reasoned connections that need verification._
- **What connects `github.com/aemonge/tmux-peeker` to the rest of the system?**
  _1 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `testing.T` be split into smaller, more focused modules?**
  _Cohesion score 0.08197139938712972 - nodes in this community are weakly interconnected._
- **Why does `Theme` connect `theme_test.go` to `main.go`, `layout_test.go`, `tmux-peeker`?**
  _High betweenness centrality (0.085) - this node is a cross-community bridge._
- **Should `Model` be split into smaller, more focused modules?**
  _Cohesion score 0.06556948798328109 - nodes in this community are weakly interconnected._
- **Why does `Colors` connect `tmux-peeker` to `theme_test.go`?**
  _High betweenness centrality (0.064) - this node is a cross-community bridge._