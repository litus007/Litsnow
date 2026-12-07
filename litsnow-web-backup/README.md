# Litsnow web client — backup

The web client lives in a scratch clone (`OpenNOW\.work\opennow-web`) so it can be
built and previewed without mixing two repositories. `.work` is disposable, so the
local commits are also kept here as a git bundle: a single file that restores the
whole branch, including the upstream base, without needing GitHub.

`litsnow-web.bundle` is a full clone of that repository (`--all`), so it contains:

| Commit | What it does |
| --- | --- |
| `09b61b6` | upstream `OpenCloudGaming/Opennow-web` base |
| `058dd46` | single-service Render deployment (`render.yaml`, `RENDER.md`, WebSocket origin fallback) |
| `20f05e3` | Litsnow branding (logo, title, navbar, locales) |
| `7550f50` | Catalan catalog by default |
| `d99bc18` | Catalan brand grammar fix, unused locale helper removed |

## Restore after losing .work

```cmd
git clone litsnow-web-backup\litsnow-web.bundle opennow-web
cd opennow-web
git remote add origin https://github.com/OpenCloudGaming/Opennow-web.git
bun install
```

Check it first with `git bundle verify litsnow-web-backup\litsnow-web.bundle`
(it should report the branch `main` and list no missing prerequisites).

## Keeping it current

A `post-commit` hook in the web clone regenerates the bundle after every commit,
so there is nothing to remember. Install it once (and again whenever the clone is
recreated or `.work` is wiped):

```cmd
litsnow-web-backup\install-hook.cmd
```

It copies `post-commit` into `.work\opennow-web\.git\hooks\` and runs it once, which
calls `refresh.sh`. To point it at another clone: `install-hook.cmd C:\path\to\opennow-web`.

Check any time with `git -C .work\opennow-web log --oneline -1` against
`git bundle list-heads litsnow-web-backup\litsnow-web.bundle`. If the hook ever
fails, the bundle is left untouched and git prints a warning; regenerate by hand:

```cmd
cd OpenNOW\.work\opennow-web
sh ..\..\litsnow-web-backup\refresh.sh
```

The hook also runs `git add` on the bundle in this repository, so after a working
session `git status` in `OpenNOW` already shows it staged and a plain `git commit`
picks it up. Nothing is committed automatically: review the diff and commit when
you want, usually together with the notes about what changed on the web.

## Not included

`node_modules/` and `dist/` are build output: run `bun install` and `bun run build`
after restoring. The bundle also carries no secrets — `SESSION_SECRET` is generated
at runtime and `.env` is not part of the repository.
