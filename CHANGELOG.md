# Changelog

All notable changes to this project are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.1] - 2026-12-10

### Fixed

- External drives with fixed media, such as USB SSDs and NVMe enclosures, now show the eject icon. Previously only volumes with removable or ejectable media (SD cards, some thumb drives, disk images) did.

## [1.0.0] - 2026-12-04

### Added

- Menu bar icon that appears only while an ejectable volume is mounted, with a menu to eject each one.
- The icon also disappears when a drive is unplugged without being ejected first.
- Version number shown in the menu.
- `install.sh` and `uninstall.sh` for installing to `~/Applications` with a LaunchAgent.
