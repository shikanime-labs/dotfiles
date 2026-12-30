# Dotfiles

Shikanime personal dotfiles, managed by Ansible. (Note: this repo is NOT the
Nix `home/`+`hosts/` project — and the former chezmoi layout was removed in
favor of the Ansible layout below.)

## Skills

Procedures live in `.agents/skills/<name>/SKILL.md`. Before any change, read
`.agents/skills/dotfiles-change/SKILL.md`. It says which other skill to read, what
to check, and what to ask first. Open the files yourself when your tool does
not list them.

The last word of a name says what the skill is for: `change` is the start of
every change, `authoring` writes or edits something, `migration` moves it,
`rollout` delivers it, and `recovery` repairs it.

Workflows that are the same in every repository, such as commits, pull requests
and reviews, live in `shikanime-labs/skills`. A lesson about this repository
goes into the matching skill here, in the same pull request.

## Structure

- `inventory/hosts.yaml` — workstations grouped by OS (darwin/linux/windows)
- `group_vars/`, `host_vars/` — per-OS and per-host file lists and values
- `roles/dotfiles/` — the single deployment role
  - `files/` — verbatim dotfiles (ssh config, hermes config.yaml, souls)
  - `templates/` — Jinja2 templates (env, gitconfig, jj, nix, shells)
- `playbooks/dotfiles.yaml` — entry point: `ansible-playbook playbooks/dotfiles.yaml`

## Deploy

```sh
ansible-playbook -i inventory/hosts.yaml playbooks/dotfiles.yaml
```

Secrets for `~/.hermes/.env` are supplied at runtime via
`--extra-vars @secrets.yaml` (or an ansible-vault file) under the
`hermes_env` mapping — never committed.

## Commit Style

- Plain-text capitalized title, no conventional-commit prefix.
- Keep Markdown wrapped at 80 columns.

## PR Workflow (plain `gh pr`, NOT `gh stack`)

The org removed `gh stack` / ghstack entirely. Land changes with plain
GitHub PRs:

- Branch off `main`: `feat/…`, `fix/…`, or `<owner>/<short-desc>` when a
  repo ruleset constrains naming.

- Push to `origin`, then:

  ```sh
  gh pr create --repo shikanime-labs/dotfiles \
    --head shikanime-labs:<branch> --base main
  ```

- Keep one logical change per PR.

- `main` requires **signed commits** (ruleset `required_signatures`). Sign with
  an SSH or GPG key registered as a GitHub signing key:

  ```sh
  git config gpg.format ssh
  git config user.signingkey ~/.ssh/id_ed25519.pub
  git config gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers
  ```

- Close the PR deliberately after merge; do not rely on auto-close keywords.

- Bot PRs: the reviewer takes the lead — the bot author never acts on
  review comments, so apply the verdict at review time (merge clean PRs,
  fix or close broken ones) instead of commenting and waiting.

## Secrets

Never commit secret values or private key material (age key, SSH private
keys, GPG private keys). `hermes_env` comes from runtime extra-vars or
ansible-vault.

## Known limitations

- ishtar (Windows) cannot run the Hermes Matrix gateway. The gateway drops
  the Matrix platform on `win32` because `python-olm` has no Windows wheel
  (upstream `NousResearch/hermes-agent#134771`); the config is correct and
  nothing in this repo can enable it. The limitation is accepted and
  documented rather than worked around, so it is not re-attempted from here
  (shikanime-labs/dotfiles#13).

## Environment

This repository ships a `.envrc` for direnv. Run `direnv allow` once after
cloning; direnv then loads the Nix flake dev shell automatically on every
directory change (`.envrc` runs
`use flake . --accept-flake-config --no-pure-eval`). Without direnv, enter
the same shell manually with `nix develop`.
