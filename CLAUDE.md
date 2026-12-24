# CLAUDE.md

Last Updated: 12-24-26 10:57 · Revision 0.3 — see change log at the end.

Guidance for Claude Code working in **Doug's fork of the plane tracker software**.

**Operating mode:** DETAIL, the default for Doug's code repositories. The modes are defined in `~/.claude/CLAUDE.md`.

## What this repository is

A public fork of `c0wsaysmoo/plane-tracker-rgb-pi` (https://github.com/c0wsaysmoo/plane-tracker-rgb-pi), at https://github.com/dbower44022/plane-tracker-rgb-pi. It carries Doug's changes for the planespotter displays, so that each display can update itself from here without losing them. The hardware, build runbooks and design decisions live in the project folder `~/Dropbox/Projects/Scott Duchon Projects/Plane tracker`; read its `CLAUDE.md` and `upgrade-options.md` (section 5) before changing anything here.

The displays are `planespotter`, `planespotter2` and `planespotter3`: each a Raspberry Pi 3 Model B with a SeenGreat RGB Matrix Adapter Board and a 64 × 32 panel.

## Branches

- `main` — work in progress. Nothing on `main` reaches a display.
- `release` — what every display runs. Moving `release` forward sends an update to every display. Move it only when Doug says so, and only to a commit already on `main`.
- Remote `upstream` is the original project. Bring its changes into `main` by merging, never by rebasing `release`.

## Rules

- **This repository is public.** Never commit keys, passwords, home coordinates, network names or anything from `config.json` or `secrets.json`. Those stay on each Raspberry Pi in `~/its-a-plane-python/config/`.
- Keep each change small and say in the commit message which display behaviour it changes.

## Doug's changes against the original

- `its-a-plane-python/display/__init__.py`: `options.hardware_mapping = "regular"`, the pin layout of the SeenGreat board (build runbook section G).

## The daily updater (`updater/`)

- `updater/planespotter-update` — run on each display by a systemd timer once a day (03:30 plus up to 30 minutes) and 5 to 35 minutes after every boot. It fetches `release`; if that is a new commit, it copies `~/its-a-plane-python` beside itself, lays over only the files the release changed, swaps the copy in, restarts `its-a-plane` and checks it for 3 minutes (service running, no restarts, web page on port 8080 answering). On failure it swaps the previous folder back and skips that commit until a newer one is released. Settings, keys, caches and counters are kept because only changed files are copied. Changed files keep the installed file's permissions, and `its-a-plane.py` is always made executable (12-24-26: a release copied it without its execute bit and the tracker could not start). While a new install is being checked, `~/.planespotter-update/in-progress` holds the old and new commits; if the Pi restarts then, the next run puts the previous install back (12-24-26: planespotter was power-cycled mid-check). Its state is in `~/.planespotter-update` on the display. Test a release on a throwaway branch with `UPDATE_BRANCH=<branch>`, never on `release`.
- `updater/install-updater.sh` — run once per display to set it up. `--installed-commit` names the fork commit the display's current install matches; `--healthcheck-url` stores the display's private check-in address.
- A release that needs more than file changes (a new Python package, say) ships `its-a-plane-python/setup/update-hook.sh`. It runs only in the release that changes it, from the new folder before the swap; a failure installs nothing.
- Each run calls the display's check-in address (Healthchecks.io): `/start`, then success or `/fail` with the run's log. The address is a secret and lives only on the display.

## Repository arrangement

This folder follows `~/Dropbox/Projects/dev-environment/REPO-SETUP.md`. Git's database is at `~/.gitstore/plane-tracker-rgb-pi.git`; the `.git` here is a one-line pointer file, excluded from Dropbox.

## Change log

| Rev | Date (MM-DD-YY HH:MM) | Author | Change |
|---|---|---|---|
| 0.3 | 12-24-26 10:57 | Claude (Claude Code) | Updater: permissions kept, interrupted updates undone, boot-time run; tested on planespotter. |
| 0.2 | 12-24-26 01:03 | Claude (Claude Code) | The daily updater. |
| 0.1 | 12-24-26 00:57 | Claude (Claude Code) | Created with the fork: branches, public-repository rule, the pin-layout change. |
