# 🌽❄

初回（`nh` 導入前）:

```
sudo nixos-rebuild switch --flake .#<host>

nix run .#home-manager -- switch --flake .#<username>@<host>
```

`nh` 導入後:

```
nh os switch -H <host>

nh home switch -c <username>@<host>
```
