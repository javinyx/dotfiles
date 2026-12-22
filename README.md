# dotfiles

My personal dotfiles using [mise](https://mise.jdx.dev/bootstrap.html).

It assumes you use either MacOS or Fedora Workstation.

## Set up a new device

On a personal device:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/javinyx/dotfiles/main/setup)"
```

On a work device, which gets a `Personal` and a `Work` directory:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/javinyx/dotfiles/main/setup)" setup work
```

It pauses once for you to sign in to 1Password. On Fedora it also updates the
system, removes the preinstalled apps you don't use and installs the NVIDIA
driver if there is a card. dnf lists the apps before you accept. Restart when it
finishes. If it stops halfway, run it again.

## Daily use

```fish
sync      # get the latest dotfiles from another device and apply them
update    # update the system, apps, tools and firmware
```

After editing a file here, apply it with `mise bootstrap`.

## Desktop settings

GNOME preferences are in `gnome/settings.ini` and macOS ones in
`config.macos.toml`. `mise bootstrap` applies them again each time, so change
those files instead of the Settings app for anything they list.

To find a GNOME setting's name, run this and change it in Settings:

```sh
dconf watch /
```

## Git identity

| Repository in | Personal device | Work device |
| --- | --- | --- |
| `~/Developer/Personal/` | Personal | Personal |
| `~/Developer/Work/` | Personal | Work |
| Anywhere else | Personal | None, commits fail |
