# shellcheck shell=sh

# Reads "name<TAB>description" lines and prints the closest names first.
print_matches() {
    awk -F '\t' -v query="$1" -v prefix="${2:-}" -v color="$cyan" -v reset="$reset" '
        { name = tolower($1); rank = name == query ? 1 : index(name, query) == 1 ? 2 : 3 }
        { matches[rank, ++count[rank]] = sprintf("  %s%-28s%s %s", color, prefix $1, reset, $2) }
        END {
            for (rank = 1; rank <= 3; rank++)
                for (i = 1; i <= count[rank]; i++)
                    if (++total <= 15) print matches[rank, i]
            if (!total) print "  nothing found"
            if (total > 15) print "  and " total - 15 " more"
        }'
}

search_tools() {
    mise search --match-type contains --no-header "$1" 2>/dev/null |
        awk '{ name = $1; sub(/^[^ ]+ +/, ""); sub(/\.? https?:.*$/, ""); print name "\t" $0 }'
}

search_fedora() {
    dnf -q search "$1" 2>/dev/null | awk -F '\t' '
        /^ / && $1 !~ /\.i686$/ {
            gsub(/^ |\.[^.]*$/, "", $1)
            if ($1 !~ /-(devel|doc|docs)$/) print $1 "\t" $2
        }'
}

search_mac() {
    curl -fsSL --compressed https://formulae.brew.sh/api/cask.json | python3 -c '
import json, sys
for app in json.loads(sys.stdin.read() or "[]"):
    description = app["desc"] or app["name"][0]
    text = " ".join([app["token"], *app["name"], description]).lower()
    if sys.argv[1] in text and not app["disabled"]:
        print(app["token"], description, sep="\t")
' "$1"
}

search() {
    need_supported_system
    [ -n "${1:-}" ] || fail "search for what? use: dots search NAME"
    query=$(echo "$*" | tr '[:upper:]' '[:lower:]')

    step "Command line tools"
    search_tools "$query" | print_matches "$query"

    if [ "$(uname)" = Darwin ]; then
        step "Mac apps"
        search_mac "$query" | print_matches "$query" brew-cask:
    else
        step "Fedora apps and packages"
        search_fedora "$query" | print_matches "$query" dnf:
    fi
}

without_version() {
    case "$1" in
        brew-cask:*) echo "$1" ;;
        *) echo "$1" | sed 's/\(.\)@[^@/]*$/\1/' ;;
    esac
}

needs_node() {
    case "$1 $(mise registry "$1" 2>/dev/null)" in npm:* | *' npm:'*) ;; *) return 1 ;; esac
}

data_entries() {
    {
        find "$HOME" -mindepth 1 -maxdepth 1 -name '.*'
        for folder in .config .local/share .local/state .cache \
            "Library/Application Support" Library/Caches Library/Preferences; do
            [ ! -d "$HOME/$folder" ] || find "$HOME/$folder" -mindepth 1 -maxdepth 1
        done
    } | LC_ALL=C sort
}

data_named() {
    data_entries | awk -F / -v name="$(echo "$1" | tr '[:upper:]' '[:lower:]')" '{
        entry = tolower($NF)
        sub(/^\./, "", entry)
        if (entry == name || entry == name "rc" || entry == name "_history" || index(entry, name ".") == 1) print
    }'
}

# Homebrew lists the files that each Mac app creates.
data_of_mac_app() {
    curl -fsSL "https://formulae.brew.sh/api/cask/$1.json" | python3 -c '
import glob, json, os, sys
for artifact in json.loads(sys.stdin.read() or "{}").get("artifacts", []):
    for zap in artifact.get("zap") or []:
        for paths in (zap.get("trash", []), zap.get("delete", []), zap.get("rmdir", [])):
            for path in [paths] if isinstance(paths, str) else paths:
                if path.startswith("~/"):
                    print(*glob.glob(os.path.expanduser(path)), sep="\n")
' | sed '/^$/d' | LC_ALL=C sort -u
}

managed_paths() {
    sed -n -e 's/^"~\(\/[^"]*\)" = .*/\1/p' -e 's/^target = "~\(\/[^"]*\)"$/\1/p' "$config"/conf.d/*/mise*.toml 2>/dev/null
    printf '%s\n' /.config/mise /.local/share/mise /.local/state/mise /.cache/mise
}

without_managed() {
    managed=$(managed_paths)
    while IFS= read -r path; do
        if printf '%s\n' "$managed" | awk -v path="${path#"$HOME"}" '
            BEGIN { path = tolower(path) }
            { managed = tolower($0) }
            managed == path || index(managed, path "/") == 1 || index(path, managed "/") == 1 { found = 1 }
            END { exit found }'; then
            echo "$path"
        fi
    done
}

move_to_trash() {
    if [ "$(uname)" = Darwin ]; then
        mv "$1" "$HOME/.Trash/${1##*/} $(date +%Y-%m-%d-%H%M%S)"
    else
        gio trash "$1"
    fi
}

# Takes a title and a list of paths, one on each line.
offer_cleanup() {
    paths=$(printf '%s\n' "$2" | sed '/^$/d' | without_managed)
    [ -n "$paths" ] || return 0

    warn "$1"
    printf '%s\n' "$paths" | while IFS= read -r path; do
        printf '  %-45s %s\n' "~${path#"$HOME"}" "$(du -sh "$path" | cut -f 1)"
    done
    [ -t 0 ] && [ -t 2 ] || return 0

    printf 'Move them to the trash? [y/N] '
    read -r answer || answer=''
    case "$answer" in [Yy]*) ;; *) return 0 ;; esac
    printf '%s\n' "$paths" | while IFS= read -r path; do move_to_trash "$path"; done
    success "Moved to the trash"
}

try() {
    [ -n "${1:-}" ] || fail "try what? use: dots try NAME"
    tool=$1
    shift
    case "$tool" in dnf:* | brew-cask:*) fail "only command line tools can be tried, apps need: dots install $tool" ;; esac
    plain=$(without_version "$tool")
    [ "$plain" != "$tool" ] || tool=$tool@latest

    temporary=$(mktemp -d)
    export MISE_DATA_DIR="$temporary/data" MISE_CACHE_DIR="$temporary/cache"
    trap 'rm -rf "$temporary"' EXIT
    trap 'exit 129' HUP
    trap 'exit 143' TERM
    # Ctrl+C reaches the tool, while this script stays to clean up after it.
    trap : INT

    step "Getting $plain" >&2
    mise install "$tool" || fail "couldn't get $plain, find the exact name with: dots search $plain"
    commands=$(mise bin-paths "$tool" | while read -r path; do ls "$path"; done)
    name=${plain##*[:/]}
    if ! echo "$commands" | grep -qxF "$name"; then
        [ "$(echo "$commands" | wc -l)" -eq 1 ] ||
            fail "$plain has several commands, choose one with: mise x $plain -- COMMAND"
        name=$commands
    fi

    before=$(data_entries)
    status=0
    if needs_node "$plain" && ! command -v node >/dev/null; then
        mise x node "$tool" -- "$name" "$@" || status=$?
    else
        mise x "$tool" -- "$name" "$@" || status=$?
    fi

    trap 'exit 130' INT
    printf '%s\n' "$before" > "$temporary/before"
    created=$(data_entries | LC_ALL=C comm -13 "$temporary/before" -)
    offer_cleanup "New in your home folder since you started $plain:" "$created" >&2
    exit "$status"
}

# Prints which of the given config files list a tool or app.
saved_in() {
    wanted=$1
    shift
    awk -v wanted="$wanted" '
        /^\[/ { listed = $0 == "[tools]" || $0 == "[bootstrap.packages]" }
        listed { sub(/ *=.*/, ""); gsub(/"/, ""); if ($0 == wanted) print FILENAME }
    ' "$@"
}

active_configs() {
    for name in $(active_profiles); do
        echo "$config/conf.d/$name/mise.$name.toml"
    done
    if [ "$(uname)" = Darwin ]; then echo "$config/conf.d/macos/mise.macos.toml"; else echo "$config/conf.d/fedora/mise.linux.toml"; fi
    echo "$config/conf.d/shared/mise.toml"
}

config_for() {
    if [ -n "$only_profile" ]; then
        echo "conf.d/$only_profile/mise.$only_profile.toml"
        return
    fi
    case "$1" in
        dnf:*) echo conf.d/fedora/mise.linux.toml ;;
        brew-cask:*) echo conf.d/macos/mise.macos.toml ;;
        *) echo conf.d/shared/mise.toml ;;
    esac
}

rewrite() {
    file=$1
    shift
    content=$(awk "$@" "$file")
    printf '%s\n' "$content" > "$file"
}

need_app_system() {
    case "$1" in
        dnf:*) [ -e /etc/fedora-release ] || fail "$1 is only for Fedora" ;;
        brew-cask:*) [ "$(uname)" = Darwin ] || fail "$1 is only for macOS" ;;
        brew:*) fail "command line tools go without a prefix, such as: ${1#brew:}" ;;
    esac
}

# shellcheck disable=SC2046
install() {
    only_profile=''
    if [ "${1:-}" = --profile ]; then
        [ -n "${2:-}" ] || fail "which profile? use: dots install --profile NAME NAME"
        contains "$2" $(active_profiles) || fail "the $2 profile isn't on here, see: dots profile"
        only_profile=$2
        shift 2
    fi
    [ "$#" -gt 0 ] || fail "install what? use: dots install NAME"

    for tool in "$@"; do
        plain=$(without_version "$tool")
        need_app_system "$tool"
        saved=$(saved_in "$plain" $(active_configs) | head -n 1)
        if [ -n "$saved" ]; then
            success "$plain is already in ${saved#"$config"/}, if it's missing here use: dots apply"
            continue
        fi

        target=$(config_for "$tool")
        step "Installing $plain"
        case "$tool" in
            dnf:*) install_app linux ;;
            brew-cask:*) install_app macos ;;
            *)
                mise use --path "$config/$target" "$tool" ||
                    fail "couldn't install $plain, find the exact name with: dots search $plain"
                ! needs_node "$plain" || command -v node >/dev/null ||
                    warn "$plain needs Node.js, add it with: ${bold}dots install node${reset}"
                ;;
        esac
        success "Saved in $target, commit it for your other devices"
    done
}

install_app() {
    mise bootstrap packages apply --yes "$tool" || fail "couldn't install $plain, find the exact name with: dots search ${plain#*:}"
    mise bootstrap packages use --no-install --path "$config/$target" "$tool"
    [ -n "$only_profile" ] || return 0
    # shellcheck disable=SC2016
    rewrite "$config/$target" -v entry="\"$plain\" = " -v os="$1" \
        '$0 == entry "\"latest\"" { $0 = entry "{ os = \"" os "\" }" } { print }'
}

remove() {
    [ "$#" -gt 0 ] || fail "remove what? use: dots remove NAME"

    for tool in "$@"; do
        need_app_system "$tool"
        saved=$(saved_in "$tool" "$config"/conf.d/*/mise*.toml)
        [ -n "$saved" ] || fail "$tool isn't in the dotfiles, so nothing was removed"

        step "Removing $tool"
        case "$tool" in
            dnf:*) sudo dnf remove "${tool#dnf:}" || fail "$tool was kept" ;;
        esac
        # shellcheck disable=SC2016
        echo "$saved" | while read -r path; do
            case "$tool" in
                dnf:* | brew-cask:*) rewrite "$path" -v entry="\"$tool\" = " 'index($0, entry) != 1' ;;
                *) mise unuse --no-prune --path "$path" "$tool" ;;
            esac
        done
        name=${tool##*[:/]}
        case "$tool" in
            dnf:*) ;;
            brew-cask:*)
                mise bootstrap packages prune --manager brew-cask
                if [ -d "/opt/homebrew/Caskroom/$name" ]; then
                    warn "$name is out of the dotfiles, but still installed"
                    continue
                fi
                ;;
            *) mise prune --yes "$tool" ;;
        esac
        success "Removed, commit the change for your other devices"

        case "$tool" in
            brew-cask:*) leftovers=$(data_of_mac_app "$name") ;;
            *) leftovers=$(data_named "$name") ;;
        esac
        command -v "$name" >/dev/null || offer_cleanup "$name left these behind:" "$leftovers"
    done
}
