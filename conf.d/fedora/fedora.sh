# shellcheck shell=sh

need_fedora() {
    [ -e /etc/fedora-release ] || fail "this is only for Fedora"
}

installed() {
    for package in "$@"; do
        ! rpm -q "$package" >/dev/null || echo "$package"
    done
}

# shellcheck disable=SC2046,SC2086
cleanup() {
    need_fedora

    # dnf would remove these with LibreOffice, but websites use them in place of
    # Arial, Times, Calibri and Cambria.
    fonts=$(installed liberation-sans-fonts liberation-serif-fonts \
        google-carlito-fonts google-crosextra-caladea-fonts \
        langpacks-en langpacks-core-en langpacks-fonts-en)

    # GNOME Boxes stays because removing it also removes QEMU, which Claude uses.
    apps=$(installed flatpak flatpak-libs malcontent-control \
        gnome-calendar gnome-characters gnome-clocks gnome-color-manager \
        gnome-connections gnome-contacts gnome-maps gnome-tour gnome-weather \
        mediawriter rygel simple-scan \
        $(rpm -qa --qf '%{NAME}\n' 'libreoffice*'))

    if [ -n "$apps" ]; then
        [ -z "$fonts" ] || sudo dnf mark user -y $fonts || return
        sudo dnf remove $apps || return
    fi

    if [ -d /var/lib/flatpak ] && [ -z "$(ls -A /var/lib/flatpak/app 2>/dev/null)" ]; then
        sudo rm -r /var/lib/flatpak || return
    fi

    success "Fedora is clean"
}

nvidia() {
    need_fedora

    if [ -z "$(lspci -n -d 10de:)" ]; then
        success "No NVIDIA card found, nothing to do"
        return
    fi

    if mokutil --sb-state 2>/dev/null | grep -q enabled; then
        fail "Secure Boot is on, so Fedora would refuse to load the driver. Turn it off, or follow /usr/share/doc/akmods/README.secureboot after installing akmods."
    fi

    sudo dnf install -y fedora-workstation-repositories || return
    sudo dnf config-manager setopt rpmfusion-nonfree-nvidia-driver.enabled=1 || return
    sudo dnf install kernel-devel-matched akmod-nvidia || return

    kernel=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | sort -V | tail -n 1)
    sudo akmods --kernels "$kernel" || return
    version=$(modinfo -k "$kernel" -F version nvidia) || return
    success "NVIDIA driver $version is ready, restart to use it"
}
