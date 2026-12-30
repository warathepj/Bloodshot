# Bloodshot + OpenCode workspace

Workspace root `/workspaces/Bloodshot` is the notes/sandbox repo. The real
project is the gitignored upstream checkout in `upstream/bloodshot`
(anomalyco/bloodshot). Run every command from that folder:

```sh
cd upstream/bloodshot
./scripts/bloodshot <command> ...
```

Global `bloodshot`/`blood` are not on PATH by design; do not install them or
fall back to another engine. `setup` already pinned Blood 0.0.23 in
`upstream/bloodshot/.toolchain/`.

## Skill

Load the `bloodshot` skill before writing or editing any film:

- `upstream/bloodshot/skills/bloodshot/SKILL.md` (references live beside it in
  `references/`, plus `scripts/` and `examples/`). Paths inside the skill are
  relative to that directory.
- Upstream repo rules: `upstream/bloodshot/AGENTS.md`.

## Environment

Linux x86-64 headless (Ubuntu, software Vulkan / llvmpipe, no OIDN, no
MetalRT). Keep `BLOODSHOT_TRACE=auto` (the default) so unsupported scenes fall
back to the CPU tracer. During iteration use `BLOODSHOT_SPP=4`–`8` and
`--size 640x360 --scale 1` with `--stills <dir> --at fN`; only render delivery
size (1080p60) after the stills are approved.

## Required agent loop (do not skip)

1. **Discover**: `./scripts/bloodshot catalog "<query>" --limit 3 --json` and
   read `signature` + `///` contract at `source` before writing an API you have
   not verified. `./scripts/bloodshot list --names`, `probe --json`,
   `params <film>` are read-only helpers.
2. **Write**: place new films in `src/examples/studies/<name>.blood`
   (`namespace bloodshot.<name>`, unique short name, leading `///` sentence).
   Start from `skills/bloodshot/references/first-film.md` / `celadon.blood`.
3. **Verify**: `./scripts/bloodshot verify <film>` and
   `./target/<film> --lint --json` until it reports `CLEAN`. Fix the scene, not
   the thresholds.
4. **Tune the look**: `./target/<film> --params --json`, vary one
   `--set NAME=VALUE` at a time, render `--stills ... --at fN`, inspect details
   with `--pick x,y` / `--crop`, compare with `./scripts/measure ...`
   (`probe`, `compare`, `audit`, `relight-diff`) and
   `./scripts/bloodshot image probe`.
5. **Check quality**: `./scripts/bloodshot qa <frame> --json` (or
   `--frames DIR --fps 60`, `--audio FILE.wav`). Read `passed`, `findings`,
   audio loudness/peak. Report what you actually inspected; flag anything
   unreviewed.
6. **Only then render**: `./scripts/bloodshot render <film> target/<name>.mp4`
   and check the decode (`frames`/`ffprobe`) per `references/qa.md`.

Never leave a film with `verify` findings, and never claim a result you did
not inspect in the rendered stills/report.
