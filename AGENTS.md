# Dotfiles

Shikanime's personal dotfiles, copied to the computers by Ansible. The system
settings of the machines are in the `machines` repository.

**Language:** YAML and Jinja2

## Start here

A merge changes no computer. The maintainer runs Ansible by hand, and agents
never do.

1. Start from the newest `main`:

   ```sh
   git fetch origin
   git switch -c fix/<short-name> origin/main
   ```

   The name starts with `feat/`, `fix/`, `docs/`, `refactor/`, `test/`, `ci/`,
   `build/`, `perf/` or `chore/`, in small letters. GitHub refuses others.
   Without a network, start from what you have, and name that commit.

2. Get the tools with `direnv allow`, once, or with
   `nix develop --accept-flake-config --no-pure-eval`. When one tool is still
   missing, borrow it: `nix shell nixpkgs#<tool> -c <command>`.

3. Read `.agents/skills/dotfiles-change/SKILL.md`. It names the other
   skill for your task, and the traps. Open the files yourself: not every tool
   lists them.

4. Look before you write. Search the name with `git grep -n "<name>"`, read the
   whole file, then the closest file that does the same job, and copy its shape.

5. Change only what the task asks for. One pull request has one subject.

6. Run [Check](#check). Then read your own `git diff` once more.

7. Open the pull request, and stop there. A person decides on the merge.

**When you are not sure:**

- Never make up a name, an option, a version or a path. Look it up in this
  repository or in the documentation of the tool. If you can't find it, say so.
- The same check fails twice for the same reason: stop. Report the command, its
  last lines and what you tried.
- The files don't look as the task or this file says: trust the files, and say
  what differs.
- Write only what you ran and saw. "Not checked" is a good answer.

## Find the file

| To change | Look in |
| --- | --- |
| a value for every computer | `inventory/group_vars/all.yaml` |
| a value for one system | `inventory/group_vars/{darwin,windows}.yaml` |
| a value for one computer | `inventory/host_vars/<host>.yaml` |
| a file that is copied as it is | `roles/dotfiles/files/` |
| a file with variables | `roles/dotfiles/templates/<name>.j2` |
| which files are copied, and where to | `roles/dotfiles/defaults/main.yaml` |
| the list of computers | `inventory/hosts.yaml` |

A list in a host file replaces the same list of its system, it isn't added. So to
add a file for one computer, copy the `dotfiles_files_extra` or
`dotfiles_templates_extra` of its system into the host file, then add yours.

## Check

None of these touches a computer:

```sh
nix fmt
nix shell nixpkgs#ansible -c ansible-playbook \
  -i inventory/hosts.yaml playbooks/dotfiles.yaml --syntax-check
nix shell nixpkgs#ansible -c ansible-inventory \
  -i inventory/hosts.yaml --host <host>
```

Run the last one for each computer that the change reaches, and find your value
in its output. The skill says how to render a template into `/tmp`.

## Commit and pull request

```text
Say what changes, capitalized, at most 72 characters

Why it was needed, and what someone would not see in the diff. Lines of at
most 80 characters.

Related: #12
```

- Commit with `git commit -s`. It adds the `Signed-off-by` line, and the Git
  hook refuses a commit without it. No `feat:` or `fix:` before the title. An
  agent adds one `Co-authored-by` line below it, with its own name, and what else
  its tool asks for.
- A hook refuses the commit: fix what it names. Never use `--no-verify`.
- Push with `git push -u origin HEAD`, then `gh pr create --base main`. The
  title is the commit's. The body says why, what changes, what restarts or moves
  when it's merged, and which checks you ran.
- A draft skips nearly all checks. Mark it ready before you trust a green result.
- `main` needs green checks and goes through the merge queue. No approval is
  needed, but a person says yes to each merge.
- A bot never answers comments. When you review its pull request, give the verdict
  at once: approve a clean one, and fix or close a broken one.

## Ask first

Do none of these without a clear yes in this task:

- Merge, push to `main`, force-push to a branch that isn't yours, or go around a
  required check.
- Delete data, or something that only looks unused. It may be kept on purpose.
- Run the playbook without `--syntax-check`. That changes a real computer.
- Change SSH, Syncthing or an account: it can lock the maintainer out.

## Never

- Commit a secret or a private key. Write a variable, and name it
  in the pull request: the maintainer gives its value when Ansible runs, with
  `--extra-vars @secrets.yaml`. Those of `~/.hermes/.env` are below `hermes_env`.
- Add Hermes profiles, plugins or skills here. They live in `skills`.
- Write a setting that only repeats the default of a tool.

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

## Known limitations

- ishtar (Windows) cannot run the Hermes Matrix gateway. The gateway drops
  the Matrix platform on `win32` because `python-olm` has no Windows wheel
  (upstream `NousResearch/hermes-agent#134771`); the config is correct and
  nothing in this repo can enable it. The limitation is accepted and
  documented rather than worked around, so it is not re-attempted from here
  (shikanime-labs/dotfiles#13).

## Learn more

- [README](README.md): every file, and why the shells are set up as they are
- [Development lifecycle](https://docs.shikanime.studio/contributing/lifecycle):
  from an idea to what runs
- [Checks](https://docs.shikanime.studio/contributing/ci): what GitHub runs, and
  when
- [Fix a failed check](https://docs.shikanime.studio/contributing/fix-a-failed-check)
