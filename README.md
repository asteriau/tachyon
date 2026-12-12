<div align="center">
    <img src="assets/repo/header.svg" width="100%" alt="tachyon, a shell that's not crappy. Probably.">
</div>

# About 🐇

A shell that's not crappy. Probably. It's in the header why are you reading this.

See an overview of the flake outputs by running
`nix flake show github:asteriau/tachyon`.

> [!WARNING]
> Tachyon only runs on Hyprland, and only installs through Nix for now.
>
> This is just the standalone shell. My personal flake is at
> [asteriau/dotfiles](https://github.com/asteriau/dotfiles).

## 💻 Desktop preview

<details>
<summary>🌙</summary>

![Dark Mode Preview](assets/repo/preview-dark.png)

</details>

# 📦 Installation

Add the flake to your inputs and turn on the Home Manager module:

```nix
# flake.nix
{
  inputs.tachyon = {
    url = "github:asteriau/tachyon";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}

# home.nix
{inputs, ...}: {
  imports = [inputs.tachyon.homeManagerModules.default];

  programs.tachyon.enable = true;
}
```

This installs the shell and its fonts, and starts it with your graphical session.

Not using Home Manager? Install it to your profile instead, and start `tachyon`
from your Hyprland config:

```console
nix profile install github:asteriau/tachyon
```

Or just try it without installing anything:

```console
nix run github:asteriau/tachyon
```

## ⌨️ Keybinds

Tachyon doesn't bind any keys itself. Every action is a `global` called
`tachyon:<action>`, so bind the ones you want in your Hyprland config:

```lua
hl.bind("SUPER + Slash", hl.dsp.global("tachyon:cheatsheet"), { description = "Shell: Toggle cheatsheet" })
```

The actions are `super`, `launcher`, `clipboard`, `sidebar`, `player`, `session`, `cheatsheet`, `region`, `record`, `record-screen`, `screenshot`, `screenshot-save`, `emoji`, `lock`, `settings` and `reload`.

Once the cheatsheet is bound, <kbd>Super</kbd> + <kbd>/</kbd> shows all your keybinds,
grouped by the part of the description before the colon.

Or just use [my dotfiles](https://github.com/asteriau/dotfiles).

# 🛣️ Roadmap

Things I want to get done eventually

- [x] Logout menu
- [x] Login menu (the lock screen doubles as one)
- [ ] Cross distro installation (probably doable via nix)
- [ ] Alt tab menu (kind of like end-4's window overview)
- [ ] Quick toggle editor for the sidebar
- [ ] A more user friendly & modular way to make custom theme presets
- [ ] Refactor and document everything properly so ppl can add new modules easily

# 💾 Resources

Other configurations or places from where I learned and copied:

- [QuickShell docs](https://quickshell.org/docs/v0.3.2/types/) where everything starts
- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) design inspo and misc code snippets
- [paradise-theme/paradise](https://github.com/paradise-theme/paradise) the theme used throughout the shell
- [fufexan/dotfiles](https://github.com/fufexan/dotfiles) the goat (he thanks more people there btw)

There surely are more but I tend to forget. Regardless, I am thankful to all of them. <3
