# Orchis KDE (Plasma 6.8 / Wayland)

Orchis Material Design theme tuned for **KDE Plasma 6.8+ on Fedora KDE (Wayland)** using 100% native KDE window decorations (**Breeze**), native Plasma panels & widgets, **Kvantum** (Qt6) with Wayland blur/fractional-scaling translucency, and **Papirus** icons.

Included components:
- Kvantum Themes (`Orchis` / `OrchisDark` translucent+blur, `Orchis-solid` / `Orchis-solidDark` opaque)
- Plasma Color Schemes (`Orchis`, `OrchisDark`) harmonized with Breeze titlebars, Kirigami/QML, and Kvantum
- Plasma 6 Styles (`Orchis`, `Orchis-dark`) with `BlurBehindEffect`, `AdaptiveTransparency`, flat edge-to-edge top bar, and rounded floating dock
- Plasma 6 Global Themes (`com.github.vinceliuice.Orchis`, `com.github.vinceliuice.Orchis-dark`) with native top Global Menu bar + bottom floating dock
- Wallpaper (`Orchis`)

## Installation (User)

```bash
sudo dnf install kvantum papirus-icon-theme
./install.sh
```

`./install.sh` automatically purges any previous Orchis files/overrides (`Aurorae`, `Kvantum` `#` overrides, old `desktoptheme/icons`, stale Plasma SVG caches), resets stale `Aurorae`/`Vimix`/`Tela-circle` keys in `kwinrc`/`kcminputrc`/`kdeglobals` via `kwriteconfig6`, rebuilds `ksycoca6`, and sets `theme=Orchis` in `~/.config/Kvantum/kvantum.kvconfig`.

To completely remove Orchis later:

```bash
./install.sh --uninstall
```

## Activation (Fedora 45 / KDE Plasma 6.8)

Via **System Settings**:
1. Open **System Settings → Colors & Themes → Global Theme**.
2. Select **`Orchis-dark`** (or **`Orchis`**), check **Appearance and theme settings** and **Desktop and window layout**, and click **Apply**.
3. Log out and back in (or reload KWin & Plasma Shell below) so KWin blur and Qt6 apps pick up the updated style cleanly.

Or apply and reload immediately via terminal:

```bash
# For Dark theme (use com.github.vinceliuice.Orchis for Light):
plasma-apply-lookandfeel --apply com.github.vinceliuice.Orchis-dark --resetLayout
qdbus-qt6 org.kde.KWin /KWin reconfigure
systemctl --user restart plasma-plasmashell
```

*(Optional)* If you prefer opaque application windows without Kvantum translucency, open `kvantummanager` → **Change/Delete Theme** → select **`Orchis-solid`** (or **`Orchis-solidDark`**).

## License

GNU GPL v3
