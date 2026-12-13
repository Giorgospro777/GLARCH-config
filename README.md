
# Dotfiles

My personal Arch Linux development environment, managed with chezmoi.

## Environment

| Component | Application |
|---|---|
| OS | Arch Linux |
| Window Manager | Hyprland |
| Shell | Zsh |
| Terminal | Ghostty |
| Dotfile Manager | chezmoi |

## Structure

- `dot_config/hypr/` - Hyprland configuration
- `dot_config/ghostty/` - Ghostty configuration
- `dot_zshrc` - Zsh configuration
- `.chezmoiscripts/` - Automated setup scripts
- `scripts/` - Custom utilities

## Installation

Install chezmoi:

```bash
sudo pacman -S chezmoi
```

Apply configurations:

```bash
chezmoi init https://github.com/Giorgospro777/GLARCH-config.git
chezmoi apply
```
