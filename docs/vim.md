# Vim

Plugin management uses [`vim-plug`](https://github.com/junegunn/vim-plug), which is automatically downloaded by `.vimrc` on first launch.

## Installing plugins

After cloning on a new machine (or after adding a plugin like `mattn/emmet-vim`), run:

```vim
:PlugInstall
```

## Notes

- Uses the `nord` colorscheme and `vim-airline`.
- `Tab` in Insert mode is wired to `emmet-vim` (`emmet#expandAbbrIntelligent`).
