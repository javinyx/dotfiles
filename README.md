# dotfiles

My personal dotfiles using [mise](https://mise.jdx.dev/bootstrap.html).

It assumes you use either macOS or Fedora Workstation.

## Set up a new device

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/javinyx/dotfiles/main/dots)" dots setup
```

## Daily use

```sh
dots sync      # get the latest dotfiles from another device and apply them
dots apply     # apply your own edits
dots update    # update the system, apps, tools and firmware
dots help      # list all commands
```

## Profiles

```sh
dots profile                # list the profiles
dots profile add work       # turn one on
dots profile remove work    # turn it off and clean up
```

With both `personal` and `work` on, `~/Developer` is split into `Personal` and
`Work`.

`gaming` is only for Fedora and comes on top of one of those. It loads NTSync,
which makes Windows games in Proton faster, and starts each session in the
Performance power mode. That uses more battery; the power mode in GNOME's quick
settings still changes it until you log in again.

## Where things are

Each profile and each system has its own folder in `conf.d`, with its settings
and files together. A device uses `shared`, the folder for its system and one
for each profile that is on.

| Folder            | Who gets it                       |
| ----------------- | --------------------------------- |
| `conf.d/shared`   | every device                      |
| `conf.d/fedora`   | every Fedora device               |
| `conf.d/macos`    | every Mac                         |
| `conf.d/personal` | devices with the personal profile |
| `conf.d/work`     | devices with the work profile     |
| `conf.d/gaming`   | Fedora devices with gaming on     |

The `mise.<name>.toml` in a folder lists its apps, tools and settings, and where
its files go. mise only reads it when `<name>` is on, so the Fedora one has to be
called `mise.linux.toml`.

A few things are decided elsewhere:

- Apps and fonts for one profile are in its folder, with `os` for the system.
- `git/config.tera` and `1password/agent.toml.tera` are in `shared` because they
  depend on which profiles are on together.
- `conf.d/fedora/fedora.sh` lists the preinstalled apps to remove and installs
  the NVIDIA driver.

With both `personal` and `work` on, Ghostty uses the look from `work`.

## Software

```sh
dots search gimp         # find command line tools and apps
dots try btop            # run a tool once without keeping it
dots install btop        # install it and save it in the dotfiles
dots install dnf:gimp    # an app on Fedora, brew-cask:gimp on macOS
dots remove btop         # uninstall it and take it out of the dotfiles
```

Commit the change to get it on your other devices.

## Desktop settings

GNOME preferences are in `conf.d/fedora/gnome.ini` and macOS ones in
`conf.d/macos/mise.macos.toml`. `dots apply` applies them again each time, so
change those files instead of the Settings app for anything they list.

## Agent skills

Add a skill as `conf.d/<profile>/skills/<name>/SKILL.md`, then run `dots apply`.
