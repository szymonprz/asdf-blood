# asdf-blood

[Blood](https://blood-lang.org) plugin for the [asdf](https://asdf-vm.com) version manager. It installs the official prebuilt releases from [anomalyco/blood](https://github.com/anomalyco/blood/releases) and checks their SHA-256 sums.

## Requirements

| Platform | Needs |
|---|---|
| macOS 15+ on Apple Silicon | Xcode Command Line Tools (Apple Clang 17+ or Clang 18+) |
| Linux x86-64 | glibc 2.27+, Clang 16+ |
| Linux arm64 | glibc 2.27+, Clang 18+ |

The plugin itself uses `bash`, `curl`, `git`, `tar`, `gzip` and `sha256sum` or `shasum`. Intel Macs and native Windows are not supported. See [Blood's README](https://github.com/anomalyco/blood#get-started) for CPU requirements.

## Install

```sh
asdf plugin add blood https://github.com/szymonprz/asdf-blood.git
asdf install blood latest
asdf set --home blood latest   # asdf 0.16+; use `asdf global blood latest` before that

blood --version
```

`asdf list all blood` shows every version you can install.

If you also used Blood's own installer, make sure asdf's shims come before `~/.blood/bin` in your `PATH`.

## Projects that pin a compiler version

Blood projects can pin a compiler with `toolchain: "X.Y.Z"` in `workspace.blood` or `package.blood`. asdf can read that pin, so you don't need a `.tool-versions` file as well. Turn it on in `~/.asdfrc`:

```
legacy_version_file = yes
```

Blood also checks the pin itself. If asdf selects a different version than the project pins, `blood` looks for the pinned one in `~/.blood/toolchains`, not in asdf. Keep the two the same, or set `BLOOD_TOOLCHAIN=local` to ignore the pin and use the version asdf selected. Blood refuses pins older than its minimum supported one unless you set that variable.

## Updating

Use `asdf install blood latest`. `blood update` and `blood toolchain install` only change `~/.blood`, not the versions asdf manages.

## License

[MIT](LICENSE)
