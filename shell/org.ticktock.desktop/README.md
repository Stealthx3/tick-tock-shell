# org.ticktock.desktop

The Tick-Tock shell package for plasmashell, selected with `PLASMA_DEFAULT_SHELL`.

Started at milestone M0 from a copy of plasma-desktop's `desktoppackage`
(`org.kde.plasma.desktop`, branch `Plasma/6.6`, commit
`0ef147784d753208c9510f39fc63d8e01be65068`), the oldest Plasma in the supported
range. Changes from that copy:

- `metadata.json`: renamed to `org.ticktock.desktop`, translations dropped, and
  `X-Plasma-FallbackPackage` set to `org.kde.plasma.desktop`, so a file a newer
  Plasma expects falls back to the installed desktop package.
- `contents/layout.js` added: no panels, no widgets (an empty desktop). The old
  `contents/main.js` (the desktop's panel template) is removed.
- `contents/updates/` removed: those scripts migrate `org.kde.plasma.desktop`
  configurations and do not apply to a new shell.
- `Messages.sh` removed; the QML keeps the `plasma_shell_org.kde.plasma.desktop`
  translation domain, so the installed Plasma translations still apply.

Copied files keep their SPDX headers. Files the original left without one are
covered by `REUSE.toml` in the repository root.
