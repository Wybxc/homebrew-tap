# Wybxc Tap

## How do I install these formulae?

`brew install wybxc/tap/<formula>`

Or `brew tap wybxc/tap` and then `brew install <formula>`.

Or, in a `brew bundle` `Brewfile`:

```ruby
tap "wybxc/tap"
brew "<formula>"
```

Aster's ARM64 Linux build requires glibc 2.39 or later.

## How do I install Bili Live Tool?

```sh
brew install --cask wybxc/tap/bili-live-tool
```

The cask installs the nightly build for Apple silicon Macs. Run
`brew upgrade --cask --greedy wybxc/tap/bili-live-tool` to check for a new nightly.

If Homebrew prompts you to trust the tap, run `brew trust --tap wybxc/tap`.

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
