# dotfiles
## Install
```sh
git clone https://github.com/sunritch/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x dotfiles.sh
./dotfiles.sh install
mkdir -p ~/.ssh/cm && chmod 700 ~/.ssh ~/.ssh/cm && touch ~/.ssh/config.local && chmod 600 ~/.ssh/config.local
```

Optional — initialize submodules:
```sh
git -C ~/dotfiles submodule update --init --recursive
```

> Set `DOTFILES_REPO` in `dotfiles.sh` if cloning to a path other than `~/dotfiles`. Existing files will not be overwritten.

## Remove
```sh
cd ~/dotfiles
./dotfiles.sh remove
```
