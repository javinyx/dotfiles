function update --description 'Update the system, apps, tools and firmware'
    if test (uname) = Linux
        sudo dnf upgrade --refresh
    else
        mise bootstrap packages upgrade
    end
    or return

    mise self-update --yes
    mise upgrade

    if command -q fwupdmgr
        fwupdmgr update
    end
end
