# dotfiles

Managed by [Ansible](https://ansible.com).

## Quick start

```bash
ansible-playbook playbooks/dotfiles.yaml
```

Secrets for `~/.hermes/.env` are supplied at runtime via
`--extra-vars @secrets.yaml` under the `hermes_env` mapping -- never
committed.

## Contents

- `inventory/hosts.yaml` -- workstations grouped by OS (darwin / linux /
  windows)
- `inventory/group_vars/`, `inventory/host_vars/` -- per-OS file lists and
  per-host values (soul operator, Hermes root-config overlay)
- `roles/dotfiles/files/` -- verbatim dotfiles
  - `ssh_config` -- public SSH host aliases for `shikanime-labs/machines`
  - `git-ignore` -- global git ignore
  - `hermes_config.yaml` -- the shared Hermes root config (no secrets;
    host-local keys come from `dotfiles_hermes_root_config_overlay`)
  - `soul-<host>.md` -- host-specific SOUL
- `roles/dotfiles/templates/` -- Jinja2 templates
  - `hermes_env.j2` -- hermes secrets env (from `hermes_env` extra-vars)
  - `gitconfig.j2` -- git config (Windows vs unix identity/signing)
  - `jj_config.toml.j2` -- jj config (Windows vs unix identity)
  - `codex_config.toml.j2` -- Codex config
  - `zshrc.j2` / `zprofile.j2` / `bash_profile.j2` -- shells (darwin)
  - `nix_conf.j2` -- nix.conf (darwin)
- `playbooks/dotfiles.yaml` -- converge playbook
- `ansible.cfg` -- roles path + default inventory

## Host-specific SOUL

`hermes_soul_operator` (host_vars) selects the operator profile by filename
`soul-<operator>.md`:

| Host      | Operator | Archetype                     |
| --------- | -------- | ----------------------------- |
| telsha    | 21O      | The Strict Guardian (ISTJ)    |
| ishtar    | 17O      | The Flight-Bay Analyst (ESFJ) |
| kaltashar | 11O      | The Logistics Anchor (ISTJ)   |

## Shell config: zprofile vs zshrc split

The split follows zsh's own execution model, not a preference:

- `zprofile.j2` -- runs **once per login shell** (`zsh -l`, SSH, terminal
  launch). Sets the base environment that every subsequent shell inherits:
  `~/.local/bin`, and the MacPorts `/opt/local` PATH. Declared here exactly
  once so the PATH is not re-prepended on every interactive prompt. On Apple
  Silicon the brew shellenv is sourced here; Intel Macs no longer set brew
  PATH (brew is deprecated there).
- `zshrc.j2` -- runs **per interactive shell** (each new prompt/tab). Holds
  shell-session tooling that must re-evaluate per shell: the `cargo`/`rd`/
  `pnpm` PATH additions and the `direnv` hook.

Keeping login-only setup out of `.zshrc` avoids duplicate PATH entries.
`bash_profile.j2` mirrors the `zprofile.j2` role for bash login shells.

## Hermes profiles, plugins and skills

This repository installs none of them. They live in
<https://github.com/shikanime-labs/skills>. The main agent installs and updates
its own copies of the skills with the `sks-curate` skill, and the profiles read
them from a checkout at `~/skills`. A new host needs that clone, the profiles,
the plugins and one run of the skill's resync step:

```sh
git clone https://github.com/shikanime-labs/skills ~/skills
for p in coder designer orchestrator reviewer; do
  hermes profile install ~/skills/profiles/$p --yes
  hermes -p $p plugins install honcho --no-enable --yes-deps
done
hermes plugins install honcho --no-enable --yes-deps
for p in advanced-delegation google hermes-security \
  obsidian proof-finder rea; do
  hermes plugins install $p --no-enable --yes-deps
done
hermes -p coder plugins install proof-finder --no-enable --yes-deps
hermes -p coder plugins install rea --no-enable --yes-deps
hermes -p designer plugins install obsidian --no-enable --yes-deps
hermes -p orchestrator plugins install advanced-delegation --no-enable --yes-deps
hermes -p reviewer plugins install hermes-security --no-enable --yes-deps
mkdir -p ~/.hermes/skills
cp -r ~/skills/skills/autonomous-ai-agents/sks-curate ~/.hermes/skills/
hermes chat -q "Run the resync step of references/whole-catalog.md in \
sks-curate on this host only, plugins included, and install every catalog \
skill in the main home"
```

The shared config and the profiles enable `honcho`, and Hermes looks for it in
the main home and in each profile separately. The main home gets
the other seven, and each profile the ones its own config enables.

To update, ask the agent to run that step again.

## Hermes root config

`dotfiles_hermes_root_config_overlay` (defaults to `{}`; host_vars set it)
is the part of `~/.hermes/config.yaml` that belongs to one host only. The
role renders the file from the repository's `hermes_config.yaml` with that
mapping merged in recursively (a list replaces the shared list), so the
shared file stays free of host-local keys and every host is converged the
same way.

The shared file declares the settings of `modules/home/ai.nix` in
shikanime-labs/machines and nothing else; Hermes's defaults cover the rest.
Change a shared setting there and here together. telsha gets its root config
from machines, so this role leaves it alone.

kaltashar's overlay holds the automata A2A agent and peer (the bearer token
stays an `${env:...}` reference that `hermes_env` resolves), the single
gateway that serves all its profiles, the nix-store path of its PowerShell
language server, the Matrix rooms and users it answers and its default model.
It speaks through OpenAI, because Piper has no build for Intel Macs.

Nix ships Piper and faster-whisper with Hermes. A host without Nix installs
them once through `hermes tools`.

Rendering writes the file anew, so its layout differs from what hermes
itself writes: the next hermes save restyles it and the next converge
reports a change again. That is layout only; compare content.

Converge only this file with `ansible-playbook playbooks/dotfiles.yaml
--limit <host> --tags hermes_root_config`. That run doesn't need the
`hermes_env` secrets the untagged `.env` template needs.

## Hermes secrets (env-vars)

Hermes Agent secrets are injected via `hermes_env.j2` from the `hermes_env`
mapping supplied at runtime (`--extra-vars @secrets.yaml`). Keys:

- `A2A_OWN_TOKEN`
- `DISCORD_BOT_TOKEN`
- `DISCORD_ALLOWED_USERS`
- `MATRIX_HOMESERVER`
- `API_SERVER_KEY`
- `GOOGLE_API_KEY`
- `GITHUB_TOKEN`
- `DISCORD_HOME_CHANNEL`
- `HERMES_DASHBOARD_SESSION_TOKEN`
- `HERMES_PEER_AUTOMATA_KEY`
- `INFERENCE_API_KEY`
- `SYNCTHING_API_KEY`
