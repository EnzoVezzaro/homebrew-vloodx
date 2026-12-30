# Vloodx Homebrew tap

Packaging candidate for the [Vloodx](https://github.com/EnzoVezzaro/vloodx) native physical voxel world engine written in Blood.

**Pre-alpha** release 0.8.0. This tap is ready for use only after the two native clean-install CI jobs pass and this packaging PR merges. Until then use the official [release downloads](https://github.com/EnzoVezzaro/vloodx/releases/tag/v0.8.0).

After validation, Apple Silicon macOS and x86_64 Linux:

```bash
brew tap enzovezzaro/vloodx
# Review the formula and trust only this package if you choose to install it.
brew trust --formula enzovezzaro/vloodx/vloodx
brew install enzovezzaro/vloodx/vloodx
vloodx doctor
vloodx-agent config
```

No agent settings are changed on installation. The engine and SDK come from the exact public checksummed native releases, not a second implementation. Use `brew upgrade` / `brew uninstall enzovezzaro/vloodx/vloodx` for the Homebrew-managed installation. The CLI, local MCP server and C SDK are included. Matter Lab is an optional showcase. No Windows, Intel macOS or ARM Linux package is offered here.

The formula is MIT-licensed; upstream package licenses and third-party notices remain inside the original release.
