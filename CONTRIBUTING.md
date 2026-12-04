# Contributing

## Building

```bash
./build-app.sh
open Ejectamundo.app
```

## Changelog

Add a line describing your change under `[Unreleased]` in `CHANGELOG.md`. Don't bump `VERSION` in a pull request; that happens when a release is cut.

## Versioning and releases

The version lives in the `VERSION` file (`MAJOR.MINOR.PATCH`, following [Semantic Versioning](https://semver.org/)). `build-app.sh` stamps it into the app's `Info.plist`, and it's shown in the app's menu.

To cut a release:

1. Bump `VERSION`.
2. Move the entries under `[Unreleased]` in `CHANGELOG.md` into a new section for that version.
3. Merge to `main`.

The release workflow builds the app, then creates a `vX.Y.Z` tag and GitHub release with that version's changelog section as the notes. Merges that don't bump `VERSION` are built but not released.
