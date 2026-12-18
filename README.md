# appsettings-validate

[![CI](https://github.com/Audacity01/appsettings-validate/actions/workflows/ci.yml/badge.svg)](https://github.com/Audacity01/appsettings-validate/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A GitHub Action that checks `appsettings.json` and other .NET config files the way .NET reads them, and puts an
annotation on the line of each problem in the pull request. It runs
[`devkit config check`](https://github.com/Audacity01/devkit/blob/main/docs/config-check.md), with the same rules on
Linux, Windows and macOS runners.

> **Status: preview, `v0.1.0`.** It runs devkit-cli 1.3.0-rc.1 from nuget.org. `v1.0.0` and the moving `v1` tag follow
> devkit-cli 1.3.0 (planned for 2027-01-12); until then use `@v0.1.0`. CI tests the action on every push against
> devkit's main branch.

## What it catches

- **Syntax, as .NET reads it.** Comments and trailing commas are accepted where .NET's configuration reader accepts
  them (so a valid `appsettings.json` with comments passes, unlike with `jq`), and anything else is reported with its
  line and column.
- **Keys set twice, in any spelling.** `"AllowedHosts"` and `"allowedHosts"` in one file is a duplicate, which .NET
  reports at startup as "A duplicate key ... was found".
- **Misspelt environment overrides** (`env-layers: true`). A key in `appsettings.Production.json` that
  `appsettings.json` does not have, such as `Loging:LogLevel:Default`, adds a setting instead of overriding one, and
  the base value stays in effect.
- **No values in the log.** Problems name files, keys, lines and columns, never values, so connection strings stay out
  of public CI logs.

## Usage

```yaml
on: pull_request

permissions:
  contents: read

jobs:
  config:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: Audacity01/appsettings-validate@v0.1.0
        with:
          env-layers: true
```

Each problem becomes an annotation on its file and line, and the step fails:

```text
src/Api/appsettings.Production.json:2:29: env-key-not-in-base: The key 'Loging:LogLevel:Default' is not in appsettings.json: if it is meant to override a setting, check its spelling; if it adds a setting, declare it in appsettings.json too.
src/Api/appsettings.Production.json:5:3: duplicate-key: A duplicate key 'AllowedHosts' was found; it is already set at line 4 as 'allowedHosts' (keys ignore case).
```

To check more files, list them; each path or glob must match at least one file:

```yaml
      - uses: Audacity01/appsettings-validate@v0.1.0
        with:
          files: |
            src/**/appsettings*.json
            src/**/launchSettings.json
```

To report problems without failing the build while you fix them, set `fail-on: none`.

## Inputs

| Input | Default | Description |
|---|---|---|
| `files` | `**/appsettings*.json` | Paths or globs, relative to the workspace, separated by commas or new lines. Globs use git's rules (`**` spans directories) and ignore case. `.git`, `bin`, `obj` and `node_modules` are skipped. A path or glob that matches no file fails the step |
| `env-layers` | `false` | `true` to report keys in an `appsettings.{Environment}.json` that the `appsettings.json` beside it does not have. Opt-in, because a setting that only one environment needs is reported too; declare it in `appsettings.json` to accept it |
| `gitignore` | `true` | Skip files that `.gitignore` files exclude |
| `fail-on` | `error` | `error` fails the step when a problem is found; `none` reports problems and passes. A path that matches no file, or a file that cannot be read, fails the step either way |
| `devkit-version` | `1.3.0-rc.1` | The [devkit-cli](https://www.nuget.org/packages/devkit-cli) version to run |
| `nuget-source` | (empty) | For testing this action only (see [CONTRIBUTING.md](CONTRIBUTING.md)). Leave it empty |

**Output:** `problems`, the number of problems found.

Other files are checked too: `launchSettings.json` and `*.jsonc` as JSON with comments, and any other `.json` file as
strict JSON with a check for repeated property names. The
[rules](https://github.com/Audacity01/devkit/blob/main/docs/config-check.md#what-is-checked) are in devkit's docs.

## How devkit is installed

- **With a .NET 10 or newer SDK on the runner** (add `actions/setup-dotnet` with `dotnet-version: 10.0.x` to be
  sure), the action runs `dotnet tool install devkit-cli --version <devkit-version> --tool-path` into
  `$RUNNER_TEMP`. It runs it from an empty directory, so the runner's NuGet configuration applies, not a
  `nuget.config` in your repository that may list only private feeds.
- **Without one,** it downloads the native binary of devkit release `v<devkit-version>` for the runner (Linux x64,
  Windows x64 or macOS arm64) from [GitHub](https://github.com/Audacity01/devkit/releases), and uses it only if its
  SHA-256 hash matches the release's `SHA256SUMS`. Other platforms need the .NET SDK.
- A later step of the same job, such as [config-substitution](https://github.com/Audacity01/config-substitution)
  with the same devkit version, reuses the installation.

## Limits

- GitHub shows at most 10 error annotations per step and 50 per job; the log lists every problem.
- Annotations point at paths relative to the workspace, so check out the repository at the workspace root (the
  default of `actions/checkout`).
- JSON and JSONC only: XML (`Web.config`) and YAML files are not checked.

## Security

- Inputs reach the scripts through `env:`; no input is ever expanded inside shell code.
- devkit reads only the files it checks and makes no network calls. The action's only network access is the install
  above.
- For supply-chain safety, pin the action to a full commit SHA, as `uses: Audacity01/appsettings-validate@<sha> # v0.1.0`,
  and let Dependabot update it.
- Report a vulnerability privately: see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE), copyright 2026 Vaibhav Joshi. devkit is a separate [MIT-licensed](https://github.com/Audacity01/devkit)
project.
