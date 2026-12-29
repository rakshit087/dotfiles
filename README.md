# my dotfiles

i absolutely love configuring my dotfiles and maintaining them. currently I use a Mac as my daily driver, and a linux (Arch btw) along with Niri + Noctalia shell as my secondary :)

## Set up a new Mac

```bash
git clone https://github.com/rakshit087/dotfiles.git ~/Coding/dotfiles
cd ~/Coding/dotfiles
./setup.sh --dry-run   # shows what would happen, changes nothing
./setup.sh
```

It can be run again at any time. Finished steps are skipped, and a file it replaces is moved to `~/.dotfiles-backup/<date>/`, never deleted. Keep the clone where it is, because the links point into it.

| Path | What it is |
| --- | --- |
| `Brewfile` | Homebrew tools and apps |
| `setup.sh` | the script; the lists of skills and plugins are at the top |
| `.config/` | fish, neovim, herdr and the global git ignore |
| `.agents/skills/` | the real skill files; `.claude/skills/` holds links to the ones Claude Code uses |
| `.claude/CLAUDE.md` | general instructions for Claude Code |
| `.claude/settings.global.json` | general Claude Code settings, merged into the ones on the Mac |
| `hosts` | block list, not installed by the script |

To drop a skill or a plugin, delete its line at the top of `setup.sh`.

If `~/.claude/skills/rstack` is a copy and not a link, as on the first Mac, run `./setup.sh` once this branch is merged. It moves the copy to `~/.dotfiles-backup/<date>/` and puts a link to this repository in its place. After that, a `git pull` here updates the skills.

## Manual steps

1. Before the first run on a Mac that is already in use: put private rules from the old `~/.claude/CLAUDE.md` in `~/.claude/CLAUDE.private.md`. The new file reads it, and it stays out of this repository. Until then the script leaves the old file alone.
2. Sign in to Claude Code (`claude`), then run `./setup.sh` again if any plugin failed.
3. Install the BrowserSkill extension from the [Chrome Web Store](https://chromewebstore.google.com/detail/hhcmgoofomhgciiibhipgmgkgnoenaoi), turn on its connection, and check with `bsk doctor`.
4. Install Rex and, from the App Store, Xcode.
5. Sign in to `gh`, `glab`, `aws`, Slack, Notion and the other apps. Set the git name, email and signing key.
6. Allow the app permissions macOS asks for: Accessibility, Screen Recording, Microphone and Notifications.
7. Make fish the login shell: add `/opt/homebrew/bin/fish` to `/etc/shells`, then run `chsh -s /opt/homebrew/bin/fish`.
8. Optional: `fast-ios on` for light iOS simulators, `herdr integration install claude`, the Adrafinil hooks for Claude Code from the Adrafinil app, and AWS skills for the pi coding agent with `aws agent-toolkit add-skill --skill-name <name> --agent pi`. Without `--agent`, they are also added to Claude Code, where they are switched off on purpose.
9. Optional: use the `hosts` block list by adding it to `/etc/hosts`.

## Licences

`.agents/skills/rstack` holds nine skills: lead, shape, build, review, architect, make-prove, debug, land and retro. It is MIT licensed. See the `LICENSE` and `THIRD_PARTY_NOTICES.md` in that folder. The `architect` skill is adapted from `improve-codebase-architecture` and `codebase-design` in [Matt Pocock's skills](https://github.com/mattpocock/skills).
