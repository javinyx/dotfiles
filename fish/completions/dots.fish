function __dots_profiles --argument-names state
    dots profile | string match -rg "^\s+(\S+)\s+$state\$"
end

complete -c dots -f
complete -c dots -s h -l help -d 'Show help'

complete -c dots -n __fish_use_subcommand -a setup -d 'Set up a new device'
complete -c dots -n __fish_use_subcommand -a sync -d 'Get the latest dotfiles and apply them'
complete -c dots -n __fish_use_subcommand -a apply -d 'Apply your edits'
complete -c dots -n __fish_use_subcommand -a update -d 'Update the system, apps, tools and firmware'
complete -c dots -n __fish_use_subcommand -a profile -d 'List profiles or turn them on and off'
complete -c dots -n __fish_use_subcommand -a help -d 'Show all commands'

if test -e /etc/fedora-release
    complete -c dots -n __fish_use_subcommand -a cleanup -d 'Remove Flatpak and preinstalled apps'
    complete -c dots -n __fish_use_subcommand -a nvidia -d 'Install the NVIDIA driver'
end

for name in personal work
    complete -c dots -n "__fish_seen_subcommand_from setup; and not __fish_seen_subcommand_from $name" -a $name -d Profile
end
complete -c dots -n '__fish_seen_subcommand_from apply' -l refresh -d 'Read 1Password again'

complete -c dots -n '__fish_seen_subcommand_from profile; and __fish_is_nth_token 2' -a list -d 'List the profiles'
complete -c dots -n '__fish_seen_subcommand_from profile; and __fish_is_nth_token 2' -a add -d 'Turn a profile on'
complete -c dots -n '__fish_seen_subcommand_from profile; and __fish_is_nth_token 2' -a remove -d 'Turn a profile off and clean up'
complete -c dots -n '__fish_seen_subcommand_from add; and __fish_is_nth_token 3' -a '(__dots_profiles off)' -d Profile
complete -c dots -n '__fish_seen_subcommand_from remove; and __fish_is_nth_token 3' -a '(__dots_profiles on)' -d Profile
