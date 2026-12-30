---
name: dotfiles-change
description: Use when adding or changing a dotfile, a per-host value, the Hermes, Claude Code, Codex, SSH, Git or Syncthing settings, or when checking this repo.
version: 0.1.0
author: Automata
license: Apache-2.0
platforms: [linux, macos]
metadata:
  hermes:
    tags: [ansible, dotfiles, hermes, workstation]
---

# Change This Repo Safely

Ansible copies these files to the maintainer's own computers. Nothing deploys
by itself, and agents do not deploy it. Follow the steps in order.

## 1. Find the skill or the file

| It concerns | File |
| --- | --- |
| Every computer | `inventory/group_vars/all.yaml` or `roles/dotfiles/files/` |
| One system | `inventory/group_vars/{darwin,windows}.yaml` |
| One computer | `inventory/host_vars/<host>.yaml` |
| A file without variables | `roles/dotfiles/files/`, plus its entry in the role's defaults |
| A file with variables | `roles/dotfiles/templates/<name>.j2`, same |
| A secret | not here: given when Ansible runs |

## 2. Look before editing

Read the role's defaults and the host files before adding a file entry.
`dotfiles_files_extra` and `dotfiles_templates_extra` add to the shared list for
a system or a host.

## 3. Edit

- The shared Hermes config, `roles/dotfiles/files/hermes_config.yaml`, follows
  `modules/home/ai.nix` in `machines`. Change both, or say why not. Only what
  is special to one computer goes in its host file.
- No Hermes profiles, plugins or skills here. They live in
  `shikanime-labs/skills`.
- Claude Code and Codex each use their own vendor, because each can have only
  one. Do not point them at the inference gateway. Hermes and DeepSeek Harness
  do use it.
- Keep a tool's default. Do not write a setting that repeats it.
- Turn off a tool's telemetry with its own setting.
- Give files with private content `mode: "0600"`.

## 4. Check

Nothing here touches a computer:

```bash
nix fmt --accept-flake-config
nix shell nixpkgs#ansible -c ansible-playbook \
  -i inventory/hosts.yaml playbooks/dotfiles.yaml --syntax-check
nix shell nixpkgs#ansible -c ansible-inventory \
  -i inventory/hosts.yaml --host <host>
```

Run the last one for each computer that the change reaches, and look for the
value. For a template, render it into `/tmp` with made-up secrets and read the
result:

```bash
echo '{"hermes_env": {}}' > /tmp/fake.yaml   # add each variable it misses
cat > /tmp/render.yaml <<'EOF'
- hosts: all
  connection: local
  vars:
    ansible_python_interpreter: "{{ ansible_playbook_python }}"
  tasks:
    - ansible.builtin.template:
        src: "{{ src }}"
        dest: /tmp/rendered
EOF
nix shell nixpkgs#ansible -c ansible-playbook \
  -i inventory/hosts.yaml --limit <host> /tmp/render.yaml \
  -e "src=$PWD/roles/dotfiles/templates/<name>.j2" -e @/tmp/fake.yaml
```

## 5. Say what it affects

Write in the PR which computers change, and that nothing was deployed.

## 6. Ask first

- Merge a PR.
- Deploy to a computer.
- An SSH, Syncthing or account change: it can lock the maintainer out.
- A request that breaks a rule of step 3. Do the rest, and ask about that part.

## 7. Finish

After the merge, tell the maintainer that the change waits for their next
Ansible run. Then write down what you learned, in this file.

## Pitfalls

- **A list in a host file replaces the shared list.** It is not added to it.
- **`telsha` is also managed by `machines`.** Check there first that the same
  file is not written by both.
- **`ishtar` runs Windows.** Paths and some programs differ, and Hermes has no
  Matrix gateway there.
- **The system in a rendered template is the one you run it on**, not the one
  of `<host>`.
- **Replaced files stay as backups** next to the new one, with their old
  content.

## Verification

The syntax check passes, each reached host shows the right value, and no secret
or key is in the diff.
