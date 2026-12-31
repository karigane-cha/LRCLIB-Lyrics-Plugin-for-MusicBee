# Repository instructions for Codex and other coding agents

These instructions apply to the entire `karigane-cha/LRCLIB-Lyrics-Plugin-for-MusicBee` repository (LRCLIB Lyrics for MusicBee).

## 1. Preserve the project scope and existing work

- Read this file, applicable nested instructions, the current task, and relevant design, implementation, validation, and approval records before making changes.
- Inspect the current branch, HEAD, working tree, staged changes, and relevant history. Do not assume that the public default branch contains the latest local work.
- Work within the existing repository. Use an appropriately scoped branch when a new branch is needed; never initialize a nested repository. Do not switch away from, stash, overwrite, or discard the owner's pending work without authorization.
- Keep feature development, bug fixes, diagnostics, and unrelated refactoring separate. Make the smallest coherent change that satisfies the approved task.
- Do not change behavior, compatibility targets, dependencies, public interfaces, default settings, or version numbers unless the task authorizes the change.
- Continue independent, authorized work when another part of a task is blocked. Report the specific blocker and the evidence needed to resolve it.

## 2. Preserve compatibility and established behavior

The public project uses Visual Studio 2022, .NET Framework 4.8, C# 7.3, Windows Forms, and the MusicBee plugin interface. The solution is `MusicBee.LrclibLyrics.sln`; the main project is `src/MusicBee.LrclibLyrics/MusicBee.LrclibLyrics.csproj`. The project links the repository-root `MusicBeeInterface.cs`. Verify the current local project configuration before relying on these details.

- Preserve .NET Framework 4.8, C# 7.3, and the existing Any CPU build configuration unless explicitly authorized to change them. Ensure compatibility with the 32-bit MusicBee host, including any native dependencies.
- Do not modify MusicBee API definitions, delegate signatures, calling conventions, or interface layout to work around an unverified host behavior.
- Do not assume that MusicBee API calls are thread-safe, reentrant, synchronous, or permitted from worker threads. Verify the relevant host contract before changing invocation behavior. Keep UI operations on the appropriate UI thread.
- Preserve the distinction between automatic retrieval, the MusicBee lyrics provider, and manual re-search. Preserve configured search conditions, candidate confirmation, overwrite consent, localization, and themes.
- Prevent duplicate automatic operations for the same track, including duplicate HTTP requests, candidate dialogs, saves, and notifications. Automatic retrieval and manual re-search must not conflict. A stale result must not be applied to a different track or newer operation.
- Ensure cancellation, exceptions, and plugin shutdown release operation state, locks, event subscriptions, and disposable resources.
- Preserve the distinction between synchronized lyrics saved as `.lrc` and plain lyrics saved as `.txt`. Never invent synchronization timestamps. Do not remove a different-extension lyrics file as a side effect of saving.
- Preserve LRCLIB rate limiting, request serialization, bounded timeouts, and existing user-visible configuration. Distinguish not-found, invalid response, transport failure, cancellation, and write failure. Do not treat a failed request as a valid empty result.

## 3. Protect the user's music library and lyrics

**Data preservation takes precedence over feature completion.**

- Treat actual music files, embedded lyrics, external lyrics files, MusicBee library state, and existing backups as protected user data.
- Never use the user's original music files or active music library for destructive experiments. Use dedicated, disposable fixtures or verified copies in an isolated test environment. Do not deploy diagnostic DLLs to the user's active MusicBee installation without explicit permission.
- Distinguish embedded tags, external files, MusicBee's resolved lyrics, and cached data. A nonempty resolved-lyrics value does not establish that an embedded Lyrics tag exists.
- For new or modified workflows, do not delete or overwrite existing lyrics merely because a search begins, fails, returns no usable result, or is canceled. Do not treat a successful API call alone as proof of a successful persistent write.
- Do not broaden or enable an existing destructive path while its safety contract is unresolved. An existing implementation or README description does not constitute approval for a new production integration.
- Before any authorized mutation, validate the target, user consent, source and destination identity, backup preconditions, and operation ownership. Fail safely if these cannot be established.
- Do not claim protection against concurrent third-party updates based only on a pre-write hash, a timestamp, a path comparison, a backup, or an apparently atomic rename/replace. Account for time-of-check/time-of-use races, file identity, sharing modes, and filesystem-specific guarantees.
- Verify backups by reading them back and checking content integrity (including SHA-256 for whole-file backups). Record transaction state and manifest information sufficient for recovery. Do not equate a matching content hash with complete filesystem metadata preservation.
- Handle partial writes, failed commits, interrupted operations, restart recovery, and recovery conflicts explicitly. Never silently overwrite a third party's newer version during recovery. Preserve evidence and backups when the correct recovery action is uncertain.
- Do not assume results on one Windows filesystem or media format apply to another. Tag changes under unverified conditions remain prohibited.

## 4. Respect Phase 4 approval gates

Phase 4 concerns safe embedded-lyrics integration. Consult the latest explicit approval record and validation results in the local working tree before proceeding. Research findings, successful isolated tests, and this file do not themselves grant authorization to expand the implementation scope.

Until explicitly superseded by the repository owner, preserve the established limits:

- I3 overall: NO-GO; I3R: CONDITIONAL GO. Production replacement of existing embedded lyrics remains prohibited.
- I4-A: independent implementation and isolated testing of whole-FLAC backup, SHA-256 verification, manifests, isolation on failure, and pending recovery after restart are permitted within the approved scope.
- I4-B: MusicBeeApiAccess design and isolated testing only. Do not integrate MusicBee Set/Commit calls into production workflows.
- B1, B2, and B3 remain BLOCKED; B4 remains PARTIALLY RESOLVED. I5 depends on resolution of B1/B3; I6 depends on resolution of B2/B4.
- Do not mark MusicBee API threading/reentrancy, third-party update protection, ReFS/file identity, or complete metadata preservation as resolved without corresponding evidence.
- If a newer explicit approval exists, follow its precise scope and preserve all other restrictions. If records conflict or approval is missing, continue only independent work clearly permitted by the established gates.

Do not merge, ship, or enable an unapproved embedded-lyrics implementation. Retain existing counterexamples and failed probes; do not weaken acceptance criteria to obtain a passing result.

## 5. Review and verification

- Record the exact baseline commit and relevant uncommitted changes when reviewing or testing. Distinguish pre-existing defects from regressions introduced by the current work.
- Review the complete affected execution path, including callers, asynchronous callbacks, API assumptions, file operations, settings, localization, error handling, and lifecycle cleanup.
- For a repository-wide audit, include product code, tests, build scripts, project files, CI/CD workflows, and relevant documentation. Record excluded or unreviewed areas. Do not count known Phase 4 blockers as new findings.
- Audit findings alone do not authorize fixes. Assign unique finding IDs, identify severity and confidence separately, cite file/line references, state reproduction conditions, expected and observed behavior, impact, and recommended remediation. Separate confirmed defects, hypotheses, and maintainability recommendations.
- Where feasible, reproduce a defect before correction and add a regression test that fails before and passes after the approved fix. Use deterministic synchronization or controlled fault injection rather than relying solely on timing or repeated attempts for concurrency tests.
- Run the relevant tests and builds permitted by the task. The normal Windows build is `Release | Any CPU` with Visual Studio/MSBuild and .NET Framework 4.8 Developer Pack; also test Debug where behavior differs. Preserve existing Debug/Release separation. Do not run a build or test prohibited by the active phase.
- Use controlled API responses and fixtures for routine automated tests. Do not issue unnecessary live requests, expose lyrics or private track metadata, or exercise real-library write paths.
- Record commands, environment, test counts, and results. Use PASS, FAIL, or NOT_RUN; identify observed facts separately from inferences. A mock or isolated test is not proof of behavior in the MusicBee host.
- Preserve the distribution contract: `mb_LrclibLyrics.dll`, existing version validation, and the expected ZIP contents. Release creation is a separately authorized action.
- For serious data-loss or security findings, stop the affected unsafe operation and report the reason. Continue other safe, authorized work.

## 6. Keep investigation artifacts out of Git

**Never stage, commit, push, or include in a pull request private or temporary investigation artifacts, regardless of their filename or directory.**

Examples:

- Phase-specific investigation reports, approval records, audit reports, exploratory designs, interim verification reports, raw reproduction evidence, and synthetic media made for isolated research or diagnostics.
- MusicBee logs, diagnostic traces, environment dumps, screenshots, temporary scripts, one-off harness outputs, local manifests, checksums, and crash/recovery artifacts.
- Music files, embedded/external lyrics test copies from the user's library, backups, private metadata, personal paths, credentials, diagnostic DLLs, and generated build outputs.

Use the repository's established directories:

- Keep product sources in `src/` and maintain the solution's link to the root `MusicBeeInterface.cs`. Keep permanent regression sources and publishable fixtures in `tests/`, build and packaging scripts in `build/`, workflow definitions in `.github/workflows/`, and public documentation and its assets in `docs/`, the root README, and `img/`.
- Store long-term private research under `.research/`. Use `.research/phase-4/<subphase>/` for Phase 4 and `.research/repository-audit/` for audit reports, evidence, and remediation records. Keep isolated research test inputs and H0/H1 diagnostic binaries, collectors, fixtures, and evidence with their owning research phase. Preserve explicit research build paths.
- Use `.work/` for short-lived experiments and temporary files. Keep ad hoc probes, logs, and research reports out of the repository root. Both root directories are private and excluded from Git.
- Keep normal build outputs in the project-defined `bin/` and `obj/` paths. Preserve the separation of ordinary, distribution, and research outputs. Keep local packaging trials in the approved output location or an ignored workspace. Keep machine-specific IDE settings out of Git and review any proposed shared IDE settings as public inputs.
- Before creating a directory, check the existing layout, build and script references, and applicable ignore rules. Before moving a private artifact, verify Git status, dependencies, destination exclusion and name availability, and compare SHA-256 before and after. Preserve historical path references and backups. Obtain approval before removing evidence or relocating tracked files or existing H0 diagnostic binaries and collectors.

Before writing artifacts, verify that the location is actually ignored using `git check-ignore`. Do not assume `.research/` is already ignored. If necessary, use a narrowly scoped local Git exclude or an authorized `.gitignore` change. Never force-add excluded artifacts. Do not delete evidence merely to obtain a clean Git status.

Permanent source code, maintained automated tests using suitable synthetic or authorized fixtures, build configuration, public usage documentation, release procedures, this file, and authorized ignore rules may be tracked when required by the task. Do not use `docs/` to publish private investigation material or unverified conclusions.

Check tracking independently of ignore rules. If existing private research material is already tracked, preserve it and report its status. Do not silently untrack, delete, rewrite history, or change unrelated staged files.

## 7. Git and release operations

Before changing files, inspect at least:

```sh
git status --short --branch
git diff --stat
git diff --cached --name-status
```

Before any authorized staging, commit, or publication:

1. Review the full intended change, including untracked files. Verify that required public inputs are visible and that no private, unapproved, or unclassified files enter the candidate. Check for credentials and dependencies on private artifacts.
2. Stage only explicit, approved paths. Do not use `git add .`, `git add -A`, or `git commit -a`.
3. Inspect `git diff --cached --name-status` and `git diff --cached --stat`, and review the staged content for unintended changes and prohibited artifacts.
4. Do not commit or publish while private investigation artifacts or unrelated changes remain in the intended commit. Preserve the owner's staged work and report any conflict.

Never run destructive cleanup or history-rewriting commands such as `git reset --hard`, `git clean -fd`, or blanket `git restore` to remove existing work. Do not commit, push, merge, tag, publish a release, or open a pull request without explicit authorization.

Commit messages, when requested, must be written in English and follow Conventional Commits (for example, `docs: add repository agent instructions`).

## 8. Reporting and handoff

Report the concrete changes, tests, findings, remaining limitations, and local report paths. For Phase 4 and repository-wide audits, report their progress and conclusions independently.

Use explicit gate decisions (GO, CONDITIONAL GO, HOLD, NO-GO, BLOCKED) with supporting evidence and unresolved conditions. Do not represent NOT_RUN tests as PASS or declare production integration safe based only on successful local or mock tests.

Keep the instructions and maintained documentation consistent with the verified implementation. In mixed Japanese, Chinese, or Korean prose, insert a half-width space between Latin alphanumeric text and adjacent CJK text; separate consecutive katakana terms when their combined length is eight characters or more. Do not modify identifiers, commands, paths, URLs, or literal data to apply prose formatting.
