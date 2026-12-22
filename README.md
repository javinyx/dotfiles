# dotfiles

My personal dotfiles using [mise](https://mise.jdx.dev/bootstrap.html).

It assumes you use either MacOS or Fedora Workstation.

## Set up a new device

On a personal device:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/javinyx/dotfiles/main/dots)" dots setup
```

On a work device, which gets a `Personal` and a `Work` directory:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/javinyx/dotfiles/main/dots)" dots setup work
```

## Daily use

```sh
dots sync      # get the latest dotfiles from another device and apply them
dots apply     # apply your own edits
dots update    # update the system, apps, tools and firmware
dots help      # list all commands
```

A device can also gain or lose the work profile later:

```sh
dots profile                # list the profiles
dots profile add work       # turn it on
dots profile remove work    # turn it off and clean up
```

## Desktop settings

GNOME preferences are in `gnome/settings.ini` and macOS ones in
`config.macos.toml`. `dots apply` applies them again each time, so change
those files instead of the Settings app for anything they list.

## Claude skills

Add a skill as `skills/personal/<name>/SKILL.md`, or under `skills/work` to have
it only on the work device, then run `dots apply`.

## Git identity

| Repository in | Personal device | Work device |
| --- | --- | --- |
| `~/Developer/Personal/` | Personal | Personal |
| `~/Developer/Work/` | Personal | Work |
| Anywhere else | Personal | None, commits fail |
