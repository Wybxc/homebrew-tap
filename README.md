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

## How do I install IrodoriKit?

```sh
brew install wybxc/tap/irodorikit
```

On Apple Silicon Macs running macOS 15 or later, this installs `irodori`,
`irodori-mcp` and their shared MLX Metal resources. Starting with 0.6, the formula also installs the [48 kHz decoder](https://huggingface.co/wybxc/IrodoriKit-DACVAE-CoreML) inside the keg. Supply your own TTS checkpoint and tokenizer. The formula uses the ad hoc signed release archive.

[Prepare or reuse local models](https://github.com/Wybxc/IrodoriKit/blob/main/Docs/Models/Setup.md),
then [generate a WAV](https://github.com/Wybxc/IrodoriKit/blob/main/Docs/CLI/GettingStarted.md#speak-and-listen)
or [connect an MCP client](https://github.com/Wybxc/IrodoriKit/blob/main/Docs/MCP/GettingStarted.md#configure-your-client).

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
