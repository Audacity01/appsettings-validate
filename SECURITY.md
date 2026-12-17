# Security policy

## Supported versions

Only the latest release receives fixes.

## Reporting a vulnerability

Please report vulnerabilities privately through GitHub's
[private vulnerability reporting](https://github.com/Audacity01/appsettings-validate/security/advisories/new)
(Security tab, then "Report a vulnerability"). Do not open a public issue for a security problem. A problem in devkit
itself belongs in [devkit's advisories](https://github.com/Audacity01/devkit/security/advisories/new).

## What the action does

- It installs devkit-cli, the version given by `devkit-version`, with `dotnet tool install` from the runner's NuGet
  sources (nuget.org on GitHub-hosted runners). Without a .NET 10 or newer SDK, it downloads the native binary of that
  devkit release from github.com and uses it only if its SHA-256 hash matches the release's `SHA256SUMS` file.
- It then runs `devkit config check`, which reads only the files it is given, makes no network calls and never prints
  a value from them: problems name files, keys, lines and columns.
- Inputs reach its scripts through environment variables; no input is expanded inside shell code. The action uses no
  other actions.
