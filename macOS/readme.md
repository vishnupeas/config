## macOS Setup

## Packages

1. ## **Git**

   #### Configure Git

   ```sh
   ln -sf ~/packages/config/macOS/dotfiles/.gitconfig ~/.gitconfig
   ```

   #### Setup SSH

   ```sh
   cd ~/.ssh &&
   ssh-keygen -t ed25519 -f github
   ```

1. ## **Homebrew**

   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   brew doctor # To check if brew is installed correctly
   ```

1. ## **Ghostty**

   Follow the [directory](./ghostty/readme.md) for install instructions.

1. ## **Yazi**

   Follow the [directory](./yazi/readme.md) for install instructions.

1. ## **Zsh**

   Follow the [directory](./zsh/readme.md) for install instructions.

1. ## **Neovim**

   Follow the [directory](./nvim/readme.md) for install instructions.

   #### Configure Neovim

   ```sh
   ln -sfn ~/packages/config/macOS/nvim/nvim ~/.config/nvim
   ```

1. ## **Prettier**

   Global defaults, used when a project has no prettier config of its own.

   ```sh
   ln -sf ~/packages/config/macOS/dotfiles/.prettierrc ~/.prettierrc
   ```

1. ## **fnm**

   ```sh
   brew install fnm &&
   fnm use 22
   ```

1. ## **Bun**

   ```sh
   curl -fsSL https://bun.com/install | bash
   ```

1. ## **keePassXC**

   Go to official [website](https://keepassxc.org/download/#macos) and download the latest version for macOS and install it.

1. ## **mailpit**

   Follow the [directory](./mailpit/readme.md) for install instructions.

1. ## **wakatime**

   ```sh
   ln -sf ~/packages/config/macOS/dotfiles/.wakatime.cfg ~/.wakatime.cfg
   ```

   Get the `secret api key` from wakatime [website](https://wakatime.com/) -> settings and add it to `macOS/dotfiles/.wakatime.cfg`.
