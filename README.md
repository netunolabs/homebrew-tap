# Homebrew tap

[orbitpack](https://github.com/netunolabs/orbitpack) for macOS and Linux:

```sh
brew install netunolabs/tap/orbitpack
```

`brew upgrade orbitpack` installs a newer version.

## Updates

Every 30 minutes, [`update.yml`](.github/workflows/update.yml) looks for a new version of orbitpack on npm. When there is one, it checks the [provenance](https://docs.npmjs.com/generating-provenance-statements) of the package, renders [the formula of that version](https://github.com/netunolabs/orbitpack/blob/main/packaging/homebrew/orbitpack.rb), installs and tests it on macOS and Linux, and commits it here.

`Formula/orbitpack.rb` is generated. To change it, open a pull request in [netunolabs/orbitpack](https://github.com/netunolabs/orbitpack). Report problems there too.
