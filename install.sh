#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_UID=0
THEME_NAME="Orchis"
MODE="${1:-install}"

if [ "${MODE}" != "install" ] && [ "${MODE}" != "--uninstall" ] && [ "${MODE}" != "-u" ]; then
  echo "Usage: $0 [--uninstall|-u]" >&2
  exit 1
fi

if [ "${EUID:-$(id -u)}" -eq "$ROOT_UID" ]; then
  AURORAE_DIR="/usr/share/aurorae/themes"
  SCHEMES_DIR="/usr/share/color-schemes"
  PLASMA_DIR="/usr/share/plasma/desktoptheme"
  LOOKFEEL_DIR="/usr/share/plasma/look-and-feel"
  KVANTUM_DIR="/usr/share/Kvantum"
  WALLPAPER_DIR="/usr/share/wallpapers"
  IS_USER_INSTALL=0
else
  AURORAE_DIR="${HOME}/.local/share/aurorae/themes"
  SCHEMES_DIR="${HOME}/.local/share/color-schemes"
  PLASMA_DIR="${HOME}/.local/share/plasma/desktoptheme"
  LOOKFEEL_DIR="${HOME}/.local/share/plasma/look-and-feel"
  KVANTUM_DIR="${HOME}/.config/Kvantum"
  WALLPAPER_DIR="${HOME}/.local/share/wallpapers"
  IS_USER_INSTALL=1
fi

clean_previous() {
  local name="${1}"

  echo "Removing previous '${name}' files, overrides, and stale configs..."

  rm -rf \
    "${AURORAE_DIR}/${name}" \
    "${AURORAE_DIR}/${name}-dark" \
    "${AURORAE_DIR}/${name}-solid" \
    "${AURORAE_DIR}/${name}-dark-solid" \
    "${AURORAE_DIR}/${name}_Nvidia" \
    "${AURORAE_DIR}/${name}-dark_Nvidia" \
    "${AURORAE_DIR}/${name}_x1.25" \
    "${AURORAE_DIR}/${name}-dark_x1.25" \
    "${AURORAE_DIR}/${name}_x1.5" \
    "${AURORAE_DIR}/${name}-dark_x1.5" \
    "${PLASMA_DIR}/${name}" \
    "${PLASMA_DIR}/${name}-dark" \
    "${SCHEMES_DIR}/${name}.colors" \
    "${SCHEMES_DIR}/${name}Dark.colors" \
    "${LOOKFEEL_DIR}/com.github.vinceliuice.${name}" \
    "${LOOKFEEL_DIR}/com.github.vinceliuice.${name}-dark" \
    "${KVANTUM_DIR}/${name}" \
    "${KVANTUM_DIR}/${name}#" \
    "${KVANTUM_DIR}/${name}Dark" \
    "${KVANTUM_DIR}/${name}Dark#" \
    "${KVANTUM_DIR}/${name}-solid" \
    "${KVANTUM_DIR}/${name}-solid#" \
    "${KVANTUM_DIR}/${name}-solidDark" \
    "${KVANTUM_DIR}/${name}-solidDark#" \
    "${WALLPAPER_DIR}/${name}"

  if [ "${IS_USER_INSTALL}" -eq 1 ]; then
    local cache_dir="${XDG_CACHE_HOME:-${HOME}/.cache}"
    rm -f \
      "${cache_dir}/plasma_theme_${name}"*.kcache \
      "${cache_dir}/plasma-svgelements-${name}"*

    # Reset stale settings left by older Orchis/Aurorae installs
    if command -v kreadconfig6 >/dev/null 2>&1 && command -v kwriteconfig6 >/dev/null 2>&1; then
      local kwin_lib kwin_theme cur_theme icon_theme
      kwin_lib="$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key library)"
      kwin_theme="$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme)"
      if [ "${kwin_lib}" = "org.kde.kwin.aurorae" ] || [[ "${kwin_theme}" == __aurorae__svg__${name}* ]]; then
        kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.breeze"
        kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "Breeze"
      fi

      cur_theme="$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme)"
      if [[ "${cur_theme}" == Vimix* ]]; then
        kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme "breeze_cursors"
      fi

      icon_theme="$(kreadconfig6 --file kdeglobals --group Icons --key Theme)"
      if [[ "${icon_theme}" == Tela-circle* ]]; then
        kwriteconfig6 --file kdeglobals --group Icons --key Theme "Papirus-Dark"
      fi
    fi

    if [ -f "${KVANTUM_DIR}/kvantum.kvconfig" ] && grep -q "^theme=${name}" "${KVANTUM_DIR}/kvantum.kvconfig"; then
      rm -f "${KVANTUM_DIR}/kvantum.kvconfig"
    fi
  fi
}

refresh_kde_caches() {
  if [ "${IS_USER_INSTALL}" -eq 1 ] && command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
  fi
}

clean_previous "${THEME_NAME}"

if [ "${MODE}" = "--uninstall" ] || [ "${MODE}" = "-u" ]; then
  refresh_kde_caches
  echo "Uninstall finished. Apply Breeze in System Settings -> Global Theme if needed."
  exit 0
fi

if [ "${IS_USER_INSTALL}" -eq 1 ] && [ -d "/usr/share/plasma/desktoptheme/${THEME_NAME}" ]; then
  echo "Note: System-wide '/usr/share/plasma/desktoptheme/${THEME_NAME}' detected; run 'sudo $0 --uninstall' if you previously installed as root."
fi

mkdir -p \
  "${SCHEMES_DIR}" \
  "${PLASMA_DIR}" \
  "${LOOKFEEL_DIR}" \
  "${KVANTUM_DIR}" \
  "${WALLPAPER_DIR}"

echo "Installing clean '${THEME_NAME}' KDE Plasma 6 themes..."
cp "${SRC_DIR}/color-schemes/"*.colors "${SCHEMES_DIR}/"
cp -r "${SRC_DIR}/Kvantum/"* "${KVANTUM_DIR}/"
cp -r "${SRC_DIR}/plasma/desktoptheme/${THEME_NAME}" "${PLASMA_DIR}/"
cp -r "${SRC_DIR}/plasma/desktoptheme/${THEME_NAME}-dark" "${PLASMA_DIR}/"
cp "${SRC_DIR}/color-schemes/${THEME_NAME}.colors" "${PLASMA_DIR}/${THEME_NAME}/colors"
cp "${SRC_DIR}/color-schemes/${THEME_NAME}Dark.colors" "${PLASMA_DIR}/${THEME_NAME}-dark/colors"
cp -r "${SRC_DIR}/plasma/look-and-feel/"* "${LOOKFEEL_DIR}/"
cp -r "${SRC_DIR}/wallpaper/${THEME_NAME}" "${WALLPAPER_DIR}/"

if [ "${IS_USER_INSTALL}" -eq 1 ]; then
  printf '[General]\ntheme=%s\n' "${THEME_NAME}" > "${KVANTUM_DIR}/kvantum.kvconfig"
fi

refresh_kde_caches
echo "Install finished."
