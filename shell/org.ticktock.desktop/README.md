# org.ticktock.desktop

The Tick-Tock shell package for plasmashell, selected with `PLASMA_DEFAULT_SHELL`.

Started at milestone M0 from a copy of plasma-desktop's `desktoppackage`
(`org.kde.plasma.desktop`, branch `Plasma/6.6`, commit
`0ef147784d753208c9510f39fc63d8e01be65068`), the oldest Plasma in the supported
range. Changes from that copy:

- `metadata.json`: renamed to `org.ticktock.desktop`, translations dropped, and
  `X-Plasma-FallbackPackage` set to `org.kde.plasma.desktop`, so a file a newer
  Plasma expects falls back to the installed desktop package.
- `contents/layout.js` added: the empty Table, with no panels and no widgets.
  The old `contents/main.js` (the desktop's panel template) is removed.
  Since milestone M4 it is tick-tock-table's (`src/host/shell/layout.js`
  there): each screen's desktop is the Table, holding the widget overlay as a
  second containment, with Meta+Space as the overlay's shortcut.
- `contents/defaults`: since milestone M4 tick-tock-table's
  (`src/host/shell/defaults` there). The desktop containment is the Table
  (`org.ticktock.table`, installed by tick-tock-table) instead of Plasma's
  folder view. The desktop's right button is tick-tock-table's containment
  action `org.ticktock.tablepie`, never Plasma's standard menu (LW-67): the
  Table takes its input itself, and on a screen whose layout is Plasma's own
  (Desktop or Folder View) the action brings the Table pie there. The two
  files are copied verbatim from tick-tock-table and change there first.
- `contents/updates/` removed: those scripts migrate `org.kde.plasma.desktop`
  configurations and do not apply to a new shell.
- `Messages.sh` removed; the QML keeps the `plasma_shell_org.kde.plasma.desktop`
  translation domain, so the installed Plasma translations still apply.

Copied files keep their SPDX headers. Files the original left without one are
covered by `REUSE.toml` in the repository root.
