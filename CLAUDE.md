# CLAUDE.md

Last Updated: 12-24-26 00:57 · Revision 0.1 — see change log at the end.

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

## Repository arrangement

This folder follows `~/Dropbox/Projects/dev-environment/REPO-SETUP.md`. Git's database is at `~/.gitstore/plane-tracker-rgb-pi.git`; the `.git` here is a one-line pointer file, excluded from Dropbox.

## Change log

| Rev | Date (MM-DD-YY HH:MM) | Author | Change |
|---|---|---|---|
| 0.1 | 12-24-26 00:57 | Claude (Claude Code) | Created with the fork: branches, public-repository rule, the pin-layout change. |
