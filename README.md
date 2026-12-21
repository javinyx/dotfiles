# dotfiles

My personal dotfiles using [mise](https://mise.jdx.dev/bootstrap.html).

It assumes you use either MacOS or Fedora Workstation.

## Install

On macOS only, run this first:

```sh
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
```

Then.

### Personal device

Run:

```sh
curl -fsSL https://mise.run | sh
git clone https://github.com/javinyx/dotfiles.git ~/Developer/javinyx/dotfiles
mkdir -p ~/.config && ln -s ~/Developer/javinyx/dotfiles ~/.config/mise
mise bootstrap --skip dotfiles
```

Then [finish the setup](#finish-the-setup).

### Work device

On a work device, you will have a `Personal` and a `Work` directory, run:

```sh
curl -fsSL https://mise.run | sh
git clone https://github.com/javinyx/dotfiles.git ~/Developer/Personal/javinyx/dotfiles
mkdir -p ~/.config && ln -s ~/Developer/Personal/javinyx/dotfiles ~/.config/mise
echo 'env = ["work"]' > ~/.config/mise/miserc.local.toml
mise bootstrap --skip dotfiles
```

Then [finish the setup](#finish-the-setup).

### Finish the setup

Open 1Password, sign in, and under **Settings → Developer** turn on the SSH agent
and the CLI integration. Then, in the same terminal:

```sh
mise bootstrap
```

Log out and back in to start using fish.

## Update

```sh
git -C ~/.config/mise pull
mise bootstrap
```

## Git identity

| Repository in | Personal device | Work device |
| --- | --- | --- |
| `~/Developer/Personal/` | Personal | Personal |
| `~/Developer/Work/` | Personal | Work |
| Anywhere else | Personal | None, commits fail |
