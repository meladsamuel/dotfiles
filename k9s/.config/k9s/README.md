# K9s Configuration

This directory contains k9s configuration with a custom Catppuccin theme featuring transparent background.

## Theme: Catppuccin Mocha Transparent

The `catppuccin-transparent.yaml` skin provides a beautiful, modern theme based on the Catppuccin color palette with transparent background support.

### Color Palette

- **Text**: `#cdd6f4` (Catppuccin Text)
- **Background**: `default` (Transparent)
- **Blue**: `#89b4fa` (Borders, info, buttons)
- **Pink**: `#f38ba8` (Logo, highlights, hotkeys)
- **Green**: `#a6e3a1` (Success states, new items)
- **Yellow**: `#f9e2af` (Warnings, modifications)
- **Purple/Mauve**: `#cba6f7` (Chart colors)
- **Peach**: `#fab387` (Pending states)
- **Sky**: `#89dceb` (Chart colors)

### Features

- **Transparent Background**: Works with terminal transparency
- **Modern Color Scheme**: Easy on the eyes for long sessions
- **Consistent Theming**: All UI elements follow Catppuccin guidelines
- **High Contrast**: Ensures readability in all lighting conditions

### Configuration Files

- `config.yaml` - Main k9s configuration
- `aliases.yaml` - Custom command aliases
- `skins/catppuccin-transparent.yaml` - Catppuccin theme

### Customization

To create your own theme variant:

1. Copy `skins/catppuccin-transparent.yaml` to a new file
2. Modify the color values
3. Update `config.yaml` to use your new skin name

### Alternative Catppuccin Variants

You can create other Catppuccin variants by changing the color palette:

- **Latte** (Light): Use Catppuccin Latte colors
- **Frappé** (Medium): Use Catppuccin Frappé colors
- **Macchiato** (Dark): Use Catppuccin Macchiato colors
- **Mocha** (Darkest): Current theme base

### Usage

The theme is automatically applied when k9s starts. No additional configuration needed.

To manually switch themes within k9s:
- Press `:` to enter command mode
- Type `skin <theme-name>` to switch themes
- Use `skin default` to return to default theme