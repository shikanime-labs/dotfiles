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
  - `jj_config_windows.toml` -- Windows jj config (AppData path)
- `roles/dotfiles/templates/` -- Jinja2 templates
  - `hermes_env.j2` -- hermes secrets env (from `hermes_env` extra-vars)
  - `gitconfig.j2` -- git config (Windows vs unix identity/signing)
  - `jj_config.toml.j2` -- jj config (ssh signing backend)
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

## Hermes profile distributions

`dotfiles_hermes_profile_distributions` (host_vars) lists the catalog
profiles a host installs from
<https://github.com/shikanime-labs/skills>. The role pins the catalog at
`dotfiles_hermes_profile_catalog_version` under
`dotfiles_hermes_profile_catalog_dir`, runs
`hermes profile install --force` when a profile has no `distribution.yaml`
or its recorded version or source no longer matches the pinned catalog,
and renders each profile's `config.yaml` from the fleet baseline
(`roles/dotfiles/templates/hermes_profiles/<name>.config.yaml.j2`, the
mapping `modules/home/ai.nix` in shikanime-labs/machines declares). The
catalog directory is per revision, so moving the pin records a new source
and reinstalls every listed profile. `skills.external_dirs` is the one
host-local value: kaltashar points it at the pinned catalog's `skills/`
tree, because a named profile does not see `~/.hermes/skills`. On a git
install the CLI is `~/.local/bin/hermes`, which is not on a non-login
PATH, so the host sets `dotfiles_hermes_cli` to that path.

`~/.hermes/profiles` is a Syncthing folder on kaltashar, and Syncthing
applies ignore patterns only from the folder root. When
`dotfiles_hermes_profile_stignore` names that `.stignore`, the role keeps
a marked block there covering the payload (`SOUL.md`, `config.yaml`,
`distribution.yaml`) of each listed profile: the rendered config carries
host-local paths and the manifest an absolute source, and neither may
replicate.

`dotfiles_hermes_root_config_overlay` (defaults to `{}`; host_vars set it)
is the part of `~/.hermes/config.yaml` that belongs to one host only. The
role renders the file from the repository's `hermes_config.yaml` with that
mapping merged in recursively (a list replaces the shared list), so the
shared file stays free of host-local keys and every host is converged the
same way.

kaltashar's overlay holds its A2A agent and peer entries (the bearer token
stays an `${env:...}` reference that `hermes_env` resolves), the nix-store
path of its PowerShell language server, its terminal working directory and
the models its fallback, mixture-of-agents and provider entries run; the
shared file still declares the older alias names on those paths.

The shared file mirrors kaltashar's config (hermes config version 51).
telsha runs a newer hermes with a provider setup of its own that is not
declared here yet, so leave its root config alone until its overlay
exists.

Rendering writes the file anew, so its layout differs from what hermes
itself writes: the next hermes save restyles it and the next converge
reports a change again. That is layout only; compare content.

| Host      | Profiles                  |
| --------- | ------------------------- |
| kaltashar | coder, designer, reviewer |

Converge only this part with `ansible-playbook playbooks/dotfiles.yaml
--limit <host> --tags hermes_profiles`. The root config has its own tag:
`--tags hermes_root_config` renders `~/.hermes/config.yaml` alone, without
the `hermes_env` secrets the untagged `.env` template needs.

## Hermes secrets (env-vars)

Hermes Agent secrets are injected via `hermes_env.j2` from the `hermes_env`
mapping supplied at runtime (`--extra-vars @secrets.yaml`). Keys:

- `DISCORD_BOT_TOKEN`
- `DISCORD_ALLOWED_USERS`
- `MATRIX_HOMESERVER`
- `API_SERVER_KEY`
- `GOOGLE_API_KEY`
- `GITHUB_TOKEN`
- `DISCORD_HOME_CHANNEL`
