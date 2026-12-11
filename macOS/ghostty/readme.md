# Ghostty

## Install

```sh
brew install --cask ghostty
```

## Configure Ghostty

```sh
ln -sf ~/packages/config/macOS/ghostty/config.ghostty ~/Library/Application\ Support/com.mitchellh.ghostty/config.ghostty
mkdir -p ~/.config/ghostty/themes &&
ln -sf ~/packages/config/macOS/ghostty/themes/patagonia-dusk ~/.config/ghostty/themes/patagonia-dusk
ln -sf ~/packages/config/macOS/ghostty/themes/patagonia-dawn ~/.config/ghostty/themes/patagonia-dawn
```

To edit the config, press `Cmd + ,` inside the Ghostty terminal.

To see all config options, run this inside the Ghostty terminal

```sh
ghostty +show-config --default --docs
```
