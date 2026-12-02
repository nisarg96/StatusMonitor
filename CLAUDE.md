# CLAUDE.md

Instructions for AI coding agents working in this repository.

## Attribution (required)

- Do not list Claude, Anthropic, or any AI assistant as an author, contributor, co-author, or reviewer anywhere in this repository.
- Commit messages must not contain `Co-Authored-By:` lines naming an AI, nor "Generated with Claude Code" or similar footers.
- Pull request titles and descriptions must not contain those footers or any AI attribution.
- Release notes, tags, docs, code comments, and file headers must not mention Claude, Anthropic, or AI tooling as a contributor.
- Commits are made with the repository owner's git identity. Do not change the author to an AI identity.
- Do not write the word "Claude" in repository files, except where it is part of a technical name that already exists (for example, the ignored `.claude/` directory in `.gitignore`), or in this file, which states the rule.

## Workflow

- `main` is protected. Work on a branch, open a pull request, and merge it. Do not push to `main` directly.
- Merge with a merge commit, not a squash, to keep the existing history shape.
- Releases are annotated tags named `vX.Y.Z`. They must match `version` in `HomebrewFormula/statusmonitor.rb`.
- The Homebrew formula pins its source by commit archive URL and `sha256`. Update both on every release. Verify with `brew install --build-from-source nisarg96/statusmonitor/statusmonitor` and `brew test`.

## Build and test

- Build: `./compile.sh`.
- Tests: `swift test --disable-sandbox`.
- Use `--disable-sandbox` for SwiftPM under Homebrew; `compile.sh` already does this.

## Code conventions

- Keep the `StatusMonitorCore` module free of AppKit and SwiftUI. UI lives in `Sources/StatusMonitor`.
- Do not shell out to `top` or `ps` for metrics. Use the Mach and IOKit sources.
- Memory Clean is a single action: purge, `memory_pressure -l warn` stopped by the app, then purge again. Do not add a second clean type.
- Do not add third-party dependencies. The app is pure Swift with no packages.
