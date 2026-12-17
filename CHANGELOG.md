# Changelog

Notable changes to this action. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
action uses [Semantic Versioning](https://semver.org/): `v1` moves to the latest `v1.x.y` release.

## [Unreleased]

### Added

- The action: checks `appsettings.json` and other JSON config files with `devkit config check --format github`, so
  that each problem becomes an annotation on its file and line. Inputs: `files` (paths or globs separated by commas
  or new lines, default `**/appsettings*.json`), `env-layers`, `gitignore`, `fail-on` (`error` or `none`),
  `devkit-version` (default `1.3.0-rc.1`) and the test-only `nuget-source`; output: `problems`.
- devkit is installed with `dotnet tool install --tool-path` when the runner has a .NET 10 or newer SDK, and
  otherwise as the native binary of the devkit release, checked against its `SHA256SUMS`.
