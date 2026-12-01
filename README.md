# 🌽❄

初回（`nh` 導入前）:

```
sudo nixos-rebuild switch --flake .#<host>

nix run .#home-manager -- switch --flake .#<username>@<host>
```

`nh` 導入後:

```
nh os switch

nh home switch
```

## 計算機サーバー（amy / shuttle）の新規インストール

1. NixOS の minimal ISO で USB を作って起動する
2. ライブ環境で鍵を入れて SSH を開ける:

   ```
   git clone https://gitea.hareworks.net/Hare/cornflake && cd cornflake
   mkdir -p ~/.ssh && cat keys/*.pub >> ~/.ssh/authorized_keys
   ip a   # この IP をメイン PC に伝える
   ```

3. メイン PC から `ssh nixos@<IP>` で入り、エージェントに以下をやらせる:
   - ディスクのパーティション作成とマウント（`/mnt`, `/mnt/boot`）
   - `nixos-generate-config --root /mnt --show-hardware-config > hosts/<host>/hardware-configuration.nix`
   - `hosts/<host>/nixos.nix` にブートローダー設定を追加（UEFI なら `boot.loader.systemd-boot.enable = true;`）
   - `git add -A`（flake は git 管理外のファイルを読まない）
   - `sudo nixos-install --flake .#<host>`
   - 再起動後 `ssh hare@<IP>`、追加したファイルをコミットして push
