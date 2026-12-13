#!/bin/bash
# Tactical Ops: Assault on Terror - Linux installer
# created by Rodrigo (BlackLung)

# Colours
greenColour="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
work_dir="$HOME/TO_Installer_Temp"
fixed_dir="$work_dir/fixedpack"
linux_dir="$work_dir/linuxpatch"
install_record="$HOME/.tactical_ops_install_path"
apps_dir="$HOME/.local/share/applications"
icons_dir="$HOME/.local/share/icons"
versions=(TO340 TO350)

tov469_zip="TO-Fixed-Pack-v469e.zip"
url_tov469="https://mirror.tactical-ops.eu/client-patches/custom-clients/TO-Fixed-Pack-v469e.zip"
url_to_linux_x64="https://mirror.tactical-ops.eu/client-patches/custom-clients/fixed-pack-addons/TOFP469e-Linux-amd64.zip"
url_to_linux_x86="https://mirror.tactical-ops.eu/client-patches/custom-clients/fixed-pack-addons/TOFP469e-Linux-x86.zip"

total_steps=7
current_step=0

# ---------- output helpers ----------

banner() {
    echo -e "\n${turquoiseColour}╔══════════════════════════════════════════════╗${endColour}"
    echo -e "${turquoiseColour}║   Tactical Ops: Assault on Terror for Linux  ║${endColour}"
    echo -e "${turquoiseColour}║          OldUnreal 469e Fixed Pack           ║${endColour}"
    echo -e "${turquoiseColour}╚══════════════════════════════════════════════╝${endColour}"
}

step() {
    current_step=$((current_step + 1))
    echo -e "\n${turquoiseColour}━━━ [${current_step}/${total_steps}] $1 ${endColour}${turquoiseColour}$(printf '━%.0s' $(seq 1 $((40 - ${#1}))))${endColour}"
}

ok()   { echo -e "  ${greenColour}✔${endColour} $1"; }
info() { echo -e "  ${blueColour}➜${endColour} $1"; }
warn() { echo -e "  ${yellowColour}⚠${endColour} $1"; }
fail() {
    echo -e "\n  ${redColour}✘ $1${endColour}\n"
    rm -rf "$work_dir"
    exit 1
}

ctrl_c() {
    echo -e "\n\n  ${redColour}✘ Aborted by user${endColour}\n"
    rm -rf "$work_dir"
    exit 1
}
trap ctrl_c SIGINT

# Version label shown in menus/summary: TO340 -> 3.4
label() { echo "${1:2:1}.${1:3:1}"; }

# ---------- steps ----------

install_pkg() {
    local pkg="$1"
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update -qq && sudo apt-get install -y -qq "$pkg"
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm "$pkg"
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y -q "$pkg"
    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper -q install -y "$pkg"
    else
        fail "No compatible package manager detected - please install $pkg manually"
    fi
}

select_architecture() {
    step "Architecture"
    local system_arch detected=""
    system_arch=$(uname -m)

    case "$system_arch" in
        x86_64)      detected="x64" ;;
        i386|i686)   detected="x86" ;;
        *)           warn "Unrecognised architecture: $system_arch" ;;
    esac

    if [ -n "$detected" ]; then
        info "Detected: ${greenColour}$detected${endColour} ($system_arch)"
        read -p "  Use detected architecture? [Y/n]: " use_detected
        [[ "$use_detected" =~ ^[Nn] ]] && detected=""
    fi

    if [ -z "$detected" ]; then
        echo -e "  ${blueColour}[1]${endColour} x64"
        echo -e "  ${blueColour}[2]${endColour} x86"
        read -p "  Option: " arch_option
        case "$arch_option" in
            1) detected="x64" ;;
            2) detected="x86" ;;
            *) fail "Invalid option" ;;
        esac
    fi

    if [ "$detected" = "x64" ]; then
        url_to_linux="$url_to_linux_x64"
        to_linux_zip="TOFP469e-Linux-amd64.zip"
    else
        url_to_linux="$url_to_linux_x86"
        to_linux_zip="TOFP469e-Linux-x86.zip"
    fi
    ok "Using $detected"
}

select_install_directory() {
    step "Install location"
    echo -e "  ${blueColour}[1]${endColour} Home directory ${grayColour}($HOME)${endColour} [default]"
    echo -e "  ${blueColour}[2]${endColour} Custom location"
    read -p "  Option: " dir_option

    game_dir="$HOME"
    if [ "$dir_option" = "2" ]; then
        read -e -p "  Enter path: " custom_path
        custom_path="${custom_path/#\~/$HOME}"
        if [ -n "$custom_path" ]; then
            game_dir="$(realpath -m "$custom_path")"
        else
            warn "Empty path, using home directory"
        fi
    fi

    mkdir -p "$game_dir" 2>/dev/null || fail "Cannot create $game_dir"
    [ -w "$game_dir" ] || fail "No write permission for $game_dir"
    ok "Installing to ${greenColour}$game_dir/TacticalOps${endColour}"
}

check_dependencies() {
    step "Dependencies"
    local dep
    for dep in wget unzip; do
        if command -v "$dep" >/dev/null 2>&1; then
            ok "$dep"
        else
            info "Installing $dep..."
            install_pkg "$dep"
            command -v "$dep" >/dev/null 2>&1 || fail "Failed to install $dep"
            ok "$dep installed"
        fi
    done
}

download_files() {
    step "Download"
    rm -rf "$work_dir"
    mkdir -p "$fixed_dir" "$linux_dir"

    # wget2 (Fedora) has no --show-progress; fall back to its default output there
    local wget_opts=(-c --no-check-certificate)
    wget --help 2>&1 | grep -q -- '--show-progress' && wget_opts+=(-q --show-progress)

    info "Fixed Pack v469e"
    wget "${wget_opts[@]}" "$url_tov469" -O "$work_dir/$tov469_zip" || fail "Download failed: $url_tov469"
    ok "Fixed Pack downloaded"

    info "Linux patch ($to_linux_zip)"
    wget "${wget_opts[@]}" "$url_to_linux" -O "$work_dir/$to_linux_zip" || fail "Download failed: $url_to_linux"
    ok "Linux patch downloaded"
}

extract_files() {
    step "Extract"
    info "Extracting Fixed Pack..."
    unzip -q -o "$work_dir/$tov469_zip" -d "$fixed_dir" || fail "Failed to extract Fixed Pack"
    [ -d "$fixed_dir/TacticalOps" ] || fail "TacticalOps folder not found inside Fixed Pack"
    ok "Fixed Pack extracted"

    info "Extracting Linux patch..."
    unzip -q -o "$work_dir/$to_linux_zip" -d "$linux_dir" || fail "Failed to extract Linux patch"
    linux_system_dir=$(find "$linux_dir" -type d -name "System" | head -n 1)
    if [ -z "$linux_system_dir" ]; then
        warn "Extracted patch content:"
        find "$linux_dir" -maxdepth 3 -type d | sed 's/^/      /'
        fail "System folder not found inside Linux patch"
    fi
    ok "Linux patch extracted"
}

install_game() {
    step "Install & patch"
    info "Copying game files..."
    mkdir -p "$game_dir/TacticalOps"
    cp -r "$fixed_dir/TacticalOps/"* "$game_dir/TacticalOps/" || fail "Failed to copy game files"
    ok "Game files copied"

    local v
    for v in "${versions[@]}"; do
        mkdir -p "$game_dir/TacticalOps/$v/System"
        cp -r "$linux_system_dir/"* "$game_dir/TacticalOps/$v/System/" || fail "Failed to patch $v"
        chmod +x "$game_dir/TacticalOps/$v/System/TacticalOps.sh" 2>/dev/null
        ok "Linux patch applied to Tactical Ops $(label "$v")"
    done

    echo "$game_dir" > "$install_record"
    rm -rf "$work_dir"
    ok "Temporary files cleaned up"
}

create_shortcuts() {
    step "Shortcuts"
    mkdir -p "$apps_dir" "$icons_dir"
    local desktop_dir v ver system_dir icon entry
    desktop_dir="$(xdg-user-dir DESKTOP 2>/dev/null)"

    for v in "${versions[@]}"; do
        ver="$(label "$v")"
        system_dir="$game_dir/TacticalOps/$v/System"
        icon="$icons_dir/tacticalops-$v.png"
        entry="$apps_dir/TacticalOps-$v.desktop"

        cp "$script_dir/Image/$v.png" "$icon" 2>/dev/null \
            || cp "$script_dir/Image/Tactical-Ops-Assault-on-Terror.png" "$icon" 2>/dev/null \
            || warn "Icon not found in $script_dir/Image"

        cat > "$entry" << EOF
[Desktop Entry]
Type=Application
Name=Tactical Ops $ver
GenericName=Tactical Ops: Assault on Terror $ver
Comment=Tactical Ops: Assault on Terror v$ver.0 (OldUnreal 469e)
Exec="$system_dir/TacticalOps.sh"
Path=$system_dir
Icon=$icon
Categories=Game;ActionGame;
Terminal=false
EOF
        chmod +x "$entry"
        ok "Menu entry: Tactical Ops $ver"

        if [ -n "$desktop_dir" ] && [ "$desktop_dir" != "$HOME" ] && [ -d "$desktop_dir" ]; then
            cp "$entry" "$desktop_dir/"
            # GNOME refuses to launch untrusted desktop files
            gio set "$desktop_dir/TacticalOps-$v.desktop" metadata::trusted true 2>/dev/null
            ok "Desktop icon: Tactical Ops $ver"
        fi
    done

    update-desktop-database "$apps_dir" >/dev/null 2>&1
}

summary() {
    echo -e "\n${greenColour}╔══════════════════════════════════════════════╗${endColour}"
    echo -e "${greenColour}║          Installation complete!              ║${endColour}"
    echo -e "${greenColour}╚══════════════════════════════════════════════╝${endColour}"
    echo -e "  ${grayColour}Location:${endColour}  $game_dir/TacticalOps"
    echo -e "  ${grayColour}Launch:${endColour}    'Tactical Ops 3.4' or 'Tactical Ops 3.5' from your app menu/desktop"
    echo -e "  ${grayColour}Manual:${endColour}    cd $game_dir/TacticalOps/TO350/System && ./TacticalOps.sh\n"
}

do_install() {
    select_architecture
    select_install_directory
    check_dependencies
    download_files
    extract_files
    install_game
    create_shortcuts
    summary
}

do_uninstall() {
    if [ -f "$install_record" ]; then
        game_dir=$(cat "$install_record")
    else
        game_dir="$HOME"
    fi
    local desktop_dir v
    desktop_dir="$(xdg-user-dir DESKTOP 2>/dev/null)"

    echo -e "\n  ${yellowColour}⚠ The following will be removed:${endColour}"
    echo -e "    ${redColour}$game_dir/TacticalOps${endColour}"
    echo -e "    ${grayColour}$apps_dir/TacticalOps-*.desktop${endColour}"
    echo -e "    ${grayColour}$icons_dir/tacticalops-*.png${endColour}"
    [ -n "$desktop_dir" ] && echo -e "    ${grayColour}$desktop_dir/TacticalOps-*.desktop${endColour}"
    echo
    read -p "  Are you sure you want to uninstall? (yes/no): " confirm
    if [ "$confirm" != "yes" ]; then
        info "Uninstall cancelled"
        return
    fi

    echo
    if [ -d "$game_dir/TacticalOps" ]; then
        rm -rf "$game_dir/TacticalOps"
        ok "Removed $game_dir/TacticalOps"
    else
        warn "$game_dir/TacticalOps not found, skipping"
    fi

    for v in "${versions[@]}"; do
        rm -f "$apps_dir/TacticalOps-$v.desktop" "$icons_dir/tacticalops-$v.png"
        [ -n "$desktop_dir" ] && rm -f "$desktop_dir/TacticalOps-$v.desktop"
        ok "Removed shortcuts for Tactical Ops $(label "$v")"
    done
    update-desktop-database "$apps_dir" >/dev/null 2>&1

    rm -f "$install_record"
    echo -e "\n  ${greenColour}✔ Uninstall complete${endColour}\n"
}

main_menu() {
    banner
    echo -e "\n  ${blueColour}[1]${endColour} Install"
    echo -e "  ${blueColour}[2]${endColour} Uninstall"
    echo -e "  ${blueColour}[3]${endColour} Exit"
    read -p "  Option: " menu_option

    case "$menu_option" in
        1) do_install ;;
        2) do_uninstall ;;
        3) exit 0 ;;
        *) warn "Invalid option"; main_menu ;;
    esac
}

main_menu
