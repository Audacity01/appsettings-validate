# Contributing

Issues and pull requests are welcome. Changes to what is checked belong in
[devkit](https://github.com/Audacity01/devkit); this repository only installs and runs it.

## Layout

- `action.yml`: the composite action. It runs two scripts, and passes every input to them through `env:`.
- `scripts/install-devkit.sh`: installs devkit-cli with `dotnet tool install`, or the native binary from the devkit
  release after checking its SHA-256 hash. The same file is in
  [config-substitution](https://github.com/Audacity01/config-substitution); change both together.
- `scripts/check.sh`: runs `devkit config check --format github` and maps the inputs to its options.
- `tests/`: fixtures, and the install tests that CI runs (`make-release.sh`, `test-install.sh`, also shared with
  config-substitution).

The scripts must run on bash 3.2 (the macOS default) and on Git Bash on Windows: no `mapfile`, `${var,,}` or
associative arrays, and no expansion of an array that may be empty.

## How CI tests the action

devkit-cli 1.3.0 is not on nuget.org yet, so CI never installs from there. The `Pack devkit-cli` job builds the
package from devkit's `main` branch with a version that nuget.org does not have (`1.3.0-ci.<run>.<attempt>`). Each
`Test` job (Linux, Windows and macOS) then runs the action with `uses: ./`, `devkit-version` set to that version and
`nuget-source` set to the folder that holds the package. **`nuget-source` exists for this test only**; the README tells
users to leave it empty.

The same jobs build a stand-in devkit release from the same commit (a single-file executable, archived and named as
devkit's release workflow names its assets, plus `SHA256SUMS`) and run `tests/test-install.sh` against it through a
`file://` URL: the binary install, a changed archive, an archive missing from `SHA256SUMS`, a missing release, and the
choice between NuGet and the binary. CI therefore adds nothing to the download counts of devkit's package or release
assets.

Some steps are expected to fail and leave error annotations on the run; the last test step checks their outcomes.

After a devkit release, run the **Published devkit** workflow by hand once: it tests that version from nuget.org and
as the release binary on all three operating systems.

## Before a pull request

- Run `shellcheck scripts/*.sh tests/*.sh`. CI also runs actionlint and zizmor.
- Pin every action in `.github/workflows` to a full commit SHA with its version in a comment; Dependabot keeps them
  current.
- Update the README and the CHANGELOG for any user-visible change. When devkit ships a new version, move the
  `devkit-version` default to it in `action.yml`, the README and the CHANGELOG.

**Commits:** use [Conventional Commits](https://www.conventionalcommits.org/) titles (`feat`, `fix`, `docs`, `test`,
`ci` or `chore`). Pull requests are squash-merged, so the PR title becomes the commit title.
