# AGENTS.md

This document is a guide for safe and productive collaboration between AI agents (e.g., GitHub Copilot / Copilot Chat) and human maintainers in this repository.

## Purpose
- Make precise, minimal changes to keep the repository stable
- Document important knowledge (policies, structure, rules) for easy sharing
- Consolidate changes in `docs/` rather than in the README

## Recommended Workflow
1. Make minimal diffs (avoid unrelated formatting)
2. Run the quality gates below and report results
3. Update documentation (add details to `docs/src/content/docs`, use README as an entry point)
4. Record changes, results, and follow-ups concisely

## Quality Gates (Keep Green)
- `mise run check` (macOS / Linux only): link sources exist, skill lists agree across OSes, shell syntax, shellcheck
- `cd docs && mise run check`: `astro check` and `nimbus-docs lint`, after changing anything under `docs/`
- Windows scripts have no automated check; record a small manual check
- Example report: `check: PASS / docs check: PASS`

## Safety and Prohibited Actions
- Avoid leaking secrets (tokens, cookies, environment variables)
- Destructive actions (e.g., `rm -rf ~`, forced push) are forbidden
- Minimize external network calls and document the reason when needed
- Edit settings files in this repository freely. Ask before running what applies them to the machine (`mise run apply`, `mise bootstrap`, `mise dotfiles apply`, `defaults write`), since that changes the user's live environment

## Coding and Structure Guidelines
- Every OS links dotfiles with mise `[dotfiles]`: macOS in `mise/macos/<tool>.toml`, Linux / Windows in `mise.linux.toml` / `mise.windows.toml` (Windows also `mise/windows/<tool>.toml`), applied by `mise run apply`. A file shared by every OS is listed in all three places
- macOS apps and tools are one file per tool in `mise/macos/<tool>.toml` (Homebrew formula / cask, App Store app, pinned `[tools]`, `[shell_alias]`, links, defaults and tasks together; link sources relative to `mise/macos`), a tool that also needs zsh functions or init is a folder, `mise/macos/<tool>/mise.toml` and `<tool>.zsh`. mise reads them as global config through `home/.config/mise/conf.d`, a tracked link to that folder; see `docs/src/content/docs/macos.mdx`
- Windows apps are one file per tool in `mise/windows/<tool>.toml` (winget package, the tool's own links and tasks together; link sources written from `~/Codes/dotfiles/`, since Windows resolves `../` before following a link). mise reads them as global config through `~/.config/mise/conf.d`, a link to that folder declared in `mise.windows.toml`; a task there that runs a script of this repo sets `dir = "~/Codes/dotfiles"`. On both, name a task `mise run apply` should run every time (a non-winget installer, an idempotent registration) `install:<tool>` with `hide = true`, and one-time settings `setup:<tool>` (hidden too), run by `mise run setup`
- On macOS `~/.config` links whole to `home/.config`; ignore tool state and credentials with a `"~/.config/.gitignore/<tool>"` block in the tool's file (`mise run apply` writes it into `home/.config/.gitignore`; lines outside the marked blocks are for tools with no file). On Linux / Windows, dirs that receive runtime writes get per-file entries — never whole-dir symlinks
- Fresh Unix setup converges via `mise bootstrap` (see `docs/src/content/docs/mise-bootstrap.mdx`)
- Use `README.md` as an entry point; put detailed steps/background in `docs/`
- Follow existing style (frontmatter, naming, hierarchy) when creating files

## Commit Messages
- Follow Conventional Commits: `feat:`, `fix:`, `docs:`, `chore:`, etc.
- One change per commit (keep changes small)

## How to Request (Human → Agent)
- State what you want to do and where (e.g., "Add AGENTS.md", "Add to docs")
- Indicate consistency with existing implementation (e.g., use `[dotfiles]` entries, use mise tasks)
- Specify output language (Japanese/English) and location (README or docs)

## Repository-Specific Knowledge
- Main operations are mise tasks in root `mise.toml` (`mise tasks` / `mise run …`)
- Machine bootstrap (packages, login shell, links) uses `mise bootstrap`; on macOS its post-defaults hook runs `mise run apply`
- `.miserc.toml` sets `auto_env = true` so `mise.linux.toml` / `mise.macos.toml` / `mise.windows.toml` load
- Documentation is managed as Markdown / MDX in `docs/src/content/docs` and published on the site
- Sidebar order comes from each page's frontmatter (`sidebar.order`); usually just add a page
- Put the reason for a non-obvious choice in a comment next to the setting; removed tools need no record (git log has them)
- `.githooks/pre-commit` runs gitleaks (from `[tools]` in `mise.toml`) on staged changes; `core.hooksPath` and the git filters live in `repo.gitconfig`, included by `~/.gitconfig` via `includeIf`

## References
- mise: https://mise.jdx.dev/
- mise bootstrap: https://mise.jdx.dev/bootstrap.html
- Homebrew: https://docs.brew.sh/
- sheldon (Linux): https://github.com/rossmacarthur/sheldon
