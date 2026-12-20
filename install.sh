
#!/usr/bin/env bash
#
# GLARCH-config installer
# Run as your normal user from the root of the cloned repository:
#   chmod +x install.sh
#   ./install.sh
#
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$SCRIPT_DIR/packages"

PACMAN_LIST="$PACKAGE_DIR/pacman.txt"
AUR_LIST="$PACKAGE_DIR/aur.txt"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
RESET='\033[0m'

info() { printf "${GREEN}[+]${RESET} %s\n" "$*"; }
warn() { printf "${YELLOW}[!]${RESET} %s\n" "$*"; }
die()  { printf "${RED}[x]${RESET} %s\n" "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --packages-only   Install packages only.
  --no-aur          Skip AUR packages.
  --no-dotfiles     Do not run chezmoi apply.
  --no-upgrade      Do not perform a full system upgrade.
  -h, --help        Show this help.

By default, the script updates the system, installs packages,
applies this repository through chezmoi, and restores the wallpaper.
EOF
}

PACKAGES_ONLY=0
INSTALL_AUR=1
APPLY_DOTFILES=1
UPGRADE_SYSTEM=1

while (($#)); do
    case "$1" in
        --packages-only)
            PACKAGES_ONLY=1
            APPLY_DOTFILES=0
            shift
            ;;
        --no-aur)
            INSTALL_AUR=0
            shift
            ;;
        --no-dotfiles)
            APPLY_DOTFILES=0
            shift
            ;;
        --no-upgrade)
            UPGRADE_SYSTEM=0
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "Unknown option: $1 (use --help)"
            ;;
    esac
done

[[ $EUID -ne 0 ]] || die "Do not run this script as root."
command -v pacman >/dev/null 2>&1 || die "pacman was not found. Arch Linux is required."
command -v sudo >/dev/null 2>&1 || die "sudo is required."
[[ -f "$PACMAN_LIST" ]] || die "Missing package list: $PACMAN_LIST"

if (( INSTALL_AUR )); then
    [[ -f "$AUR_LIST" ]] || die "Missing AUR package list: $AUR_LIST"
fi

# Read one package per line, ignoring blank lines and comments.
read_package_list() {
    local file="$1"
    sed -E \
        -e 's/[[:space:]]*#.*$//' \
        -e '/^[[:space:]]*$/d' \
        -e 's/^[[:space:]]+//' \
        -e 's/[[:space:]]+$//' \
        "$file"
}

mapfile -t OFFICIAL_PACKAGES < <(
    read_package_list "$PACMAN_LIST" | sort -u
)

AUR_PACKAGES=()
if (( INSTALL_AUR )); then
    mapfile -t AUR_PACKAGES < <(
        read_package_list "$AUR_LIST" | sort -u
    )
fi

printf '\n'
info "GLARCH-config installer"
printf 'Repository:       %s\n' "$SCRIPT_DIR"
printf 'Official packages: %d\n' "${#OFFICIAL_PACKAGES[@]}"
printf 'AUR packages:      %d\n' "${#AUR_PACKAGES[@]}"
printf '\n'

warn "Review packages/pacman.txt and packages/aur.txt before continuing."
warn "The default run performs a full system upgrade."
read -r -p "Continue? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || { info "Cancelled."; exit 0; }

# Install official repository packages.
if ((${#OFFICIAL_PACKAGES[@]})); then
    info "Installing official repository packages..."
    if (( UPGRADE_SYSTEM )); then
        sudo pacman -Syu --needed "${OFFICIAL_PACKAGES[@]}"
    else
        sudo pacman -S --needed "${OFFICIAL_PACKAGES[@]}"
    fi
elif (( UPGRADE_SYSTEM )); then
    info "Performing system upgrade..."
    sudo pacman -Syu
fi

# Bootstrap paru if required.
if (( INSTALL_AUR )) && ((${#AUR_PACKAGES[@]})); then
    if ! command -v paru >/dev/null 2>&1; then
        info "paru is not installed; bootstrapping it from the AUR..."

        sudo pacman -S --needed git base-devel

        BUILD_DIR="$(mktemp -d)"
        trap 'rm -rf -- "${BUILD_DIR:-}"' EXIT

        git clone https://aur.archlinux.org/paru.git "$BUILD_DIR/paru"
        (
            cd "$BUILD_DIR/paru"
            makepkg -si
        )

        rm -rf -- "$BUILD_DIR"
        trap - EXIT
    fi

    info "Installing AUR packages..."
    paru -S --needed "${AUR_PACKAGES[@]}"
elif (( INSTALL_AUR )); then
    info "No AUR packages listed."
else
    warn "Skipping AUR packages (--no-aur)."
fi

if (( PACKAGES_ONLY )); then
    info "Package installation complete."
    exit 0
fi

# Apply dotfiles from this repository.
if (( APPLY_DOTFILES )); then
    if command -v chezmoi >/dev/null 2>&1; then
        info "Applying dotfiles with chezmoi..."
        warn "chezmoi may update files in your home directory."

        read -r -p "Apply this repository's dotfiles now? [y/N] " apply_answer
        if [[ "$apply_answer" =~ ^[Yy]$ ]]; then
            chezmoi --source "$SCRIPT_DIR" apply
        else
            warn "Skipped chezmoi apply."
        fi
    else
        warn "chezmoi is not installed; skipping dotfile application."
    fi
fi

# Restore wallpaper.
WALLPAPER_SOURCE="$SCRIPT_DIR/Pictures/Wallpapers/wallpaper.jpg"
if [[ -f "$WALLPAPER_SOURCE" ]]; then
    WALLPAPER_DEST="$HOME/Pictures/Wallpapers/wallpaper.jpg"
    info "Restoring wallpaper to $WALLPAPER_DEST"
    install -Dm644 "$WALLPAPER_SOURCE" "$WALLPAPER_DEST"
else
    warn "Wallpaper not found; skipping."
fi

printf '\n'
info "Installation finished."
printf 'If you use Docker, enable it when ready with:\n'
printf '  sudo systemctl enable --now docker\n\n'
warn "Reboot or log out/in if kernel, graphics, or desktop components were updated."
