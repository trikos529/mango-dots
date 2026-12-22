#!/usr/bin/env bash
# Install the vendored WhiteSur-dark-herzane SDDM theme and select it.
#
# Usage:
#   sudo ./sddm/install.sh             # install + select the theme
#   sudo ./sddm/install.sh --uninstall # remove the installed theme + override
#
# Vendored from https://github.com/herzane52/WhiteSur-dark-herzane (v1.0.2).

set -euo pipefail

THEME_NAME="WhiteSur-dark-herzane"
THEME_DIR="/usr/share/sddm/themes/${THEME_NAME}"
CONFIG_DIR="/etc/sddm.conf.d"
CONFIG_FILE="${CONFIG_DIR}/zz-${THEME_NAME}.conf"
SDDM_CONF="/etc/sddm.conf"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="${SCRIPT_DIR}/${THEME_NAME}"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Please run as root: sudo $0${*:+ $*}" >&2
    exit 1
fi

case "${1:-}" in
    --uninstall)
        rm -rf "${THEME_DIR}"
        rm -f "${CONFIG_FILE}"
        echo "Removed ${THEME_NAME} and its SDDM theme override."
        echo "Note: the virtual keyboard stays disabled in ${SDDM_CONF}; set"
        echo "InputMethod=qtvirtualkeyboard there to re-enable it."
        exit 0
        ;;
    "")
        ;;
    *)
        echo "Usage: sudo $0 [--uninstall]" >&2
        exit 2
        ;;
esac

if [[ ! -d "${THEME_SRC}" ]]; then
    echo "Theme source not found: ${THEME_SRC}" >&2
    exit 1
fi

# The theme imports KDE Plasma 6 QML modules that are not part of a minimal
# MangoWM install. Make sure they are present before switching SDDM to it.
if command -v pacman >/dev/null 2>&1; then
    needed=()
    for pkg in plasma-workspace plasma5support; do
        pacman -Q "${pkg}" >/dev/null 2>&1 || needed+=("${pkg}")
    done
    if (( ${#needed[@]} )); then
        echo "Installing required KDE Plasma 6 QML modules: ${needed[*]}"
        echo "(This may pull in a large set of packages.)"
        pacman -S --needed "${needed[@]}"
    fi
else
    echo "warning: pacman not found; make sure the KDE Plasma 6 QML modules" >&2
    echo "         (org.kde.breeze.components, org.kde.plasma.plasma5support," >&2
    echo "         org.kde.plasma.workspace.keyboardlayout) are installed." >&2
fi

echo "Installing ${THEME_NAME} to ${THEME_DIR}..."
rm -rf "${THEME_DIR}"
install -d -m 755 "${THEME_DIR}"
cp -a "${THEME_SRC}/." "${THEME_DIR}/"
chown -R root:root "${THEME_DIR}"
chmod -R a+rX "${THEME_DIR}"

install -d -m 755 "${CONFIG_DIR}"
printf '[Theme]\nCurrent=%s\n' "${THEME_NAME}" > "${CONFIG_FILE}"
chmod 644 "${CONFIG_FILE}"

# SDDM defaults to InputMethod=qtvirtualkeyboard, which pops up the on-screen
# keyboard as soon as the login field gets focus. Set it empty so the theme
# starts with a normal password prompt. /etc/sddm.conf has the highest config
# priority, so a drop-in cannot override it.
input_method_line="InputMethod= # disabled by the ${THEME_NAME} installer"
if [[ -f "${SDDM_CONF}" ]] && grep -Eq '^[[:space:]]*InputMethod[[:space:]]*=' "${SDDM_CONF}"; then
    sed -i -E "s|^[[:space:]]*InputMethod[[:space:]]*=.*|${input_method_line}|" "${SDDM_CONF}"
else
    printf '\n[General]\n%s\n' "${input_method_line}" >> "${SDDM_CONF}"
fi

echo "Installed and selected ${THEME_NAME}."
echo "Disabled the on-screen virtual keyboard in ${SDDM_CONF}."
echo "SDDM will use it the next time the login screen starts (after logout/reboot)."
echo "Undo with: sudo $0 --uninstall"
