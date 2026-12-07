# Sakura Cloud NixOS host

This host is an independent `nixosConfigurations.sakura` target. It does not
import the shared compute-server role, the existing `hare` account, shared
services, third-party SSH keys, or Nix cache trust configuration. The `sakura`
account has exactly one owner-approved SSH public key configured (ED25519
fingerprint `SHA256:huwfSMz5GYRkaQHxMHhjq1VoBCLEO6Xx+DUZX78iNhA`). The account
is in `wheel`; no passwordless sudo or additional privilege policy is
configured. Set its local password from the installer console so sudo can use
the default password prompt. SSH password and keyboard-interactive
authentication and root SSH login are disabled.

## Sakura Cloud layout

Use a regular (non-confidential) x86_64 server in the selected zone, with the
ordinary BIOS boot path. The NixOS configuration installs GRUB to `/dev/vda`
and does not use EFI variables. In the normal server creation form, attach one
blank VirtIO disk and a VirtIO NIC; the configuration assumes the boot disk is
`/dev/vda`. Do not proceed if the guest reports a different disk device without
first updating the host configuration to match.

The disk layout is a DOS/MBR partition table with one ext4 partition labelled
`nixos`, mounted as `/`. There is no swap or separate `/boot` partition.
Create a blank disk of an appropriate size for the intended workload; the
configuration itself does not create or format cloud resources.

## Installation

1. Download the current x86_64 minimal installer ISO from the official NixOS
   download page and verify its published checksum. In Sakura Cloud, create an
   ISO image slot large enough for the ISO (5, 10, or 20 GB), upload it using
   the displayed FTPS credentials, and mark the transfer complete. The ISO
   slot is a billable cloud resource.
2. In the Sakura Cloud control panel, create a regular server in the chosen
   zone, use a blank VirtIO disk and VirtIO NIC, insert the uploaded NixOS ISO,
   and start the server. Use the server console to boot the installer.
3. In the live installer console, confirm the target disk before running any
   partitioning command:

   ```sh
   lsblk -o NAME,SIZE,TYPE,MODEL,TRAN,FSTYPE,MOUNTPOINTS
   ```

   If, and only if, the intended blank VirtIO disk is `/dev/vda`, prepare it:

   ```sh
   parted /dev/vda --script mklabel msdos mkpart primary ext4 1MiB 100%
   mkfs.ext4 -L nixos /dev/vda1
   mount /dev/disk/by-label/nixos /mnt
   mkdir -p /mnt/etc/nixos
   ```

4. After mounting, make the repository revision containing this host
   available inside the installer. After the patch is published to the
   authoritative `master`, the checkout command is:

   ```sh
   git clone --branch master https://gitea.hareworks.net/Hare/cornflake.git /mnt/etc/nixos/cornflake
   ```

   This work has not pushed the patch, so until then transfer this worktree's
   patch or another approved revision instead. The checkout must also have
   access to every flake input described below.
5. Confirm that the checkout contains the single owner-approved public key in
   `hosts/sakura/nixos.nix` with fingerprint
   `SHA256:huwfSMz5GYRkaQHxMHhjq1VoBCLEO6Xx+DUZX78iNhA`. Do not copy keys from
   another host or user.
   The locked `yoi` source URL in the existing flake is SSH, so use the same
   pinned source over HTTPS for this install and later rebuilds. The verified
   Git revision is `4afbe53f35acd89f38d62fd7f9dcb0ad1f0a7e28`; the existing
   lock entry's expected source hash is
   `sha256-gdsOwfHkaoX4lAHcD3suE7/Z64NJrHHWqhSVwOgF800=`. From the flake root,
   set the fixed reference and check that the HTTPS source resolves to both
   the same revision and the same NAR hash before installing:

   ```sh
   cd /mnt/etc/nixos/cornflake
   YOI_REV=4afbe53f35acd89f38d62fd7f9dcb0ad1f0a7e28
   YOI_NAR_HASH=sha256-gdsOwfHkaoX4lAHcD3suE7/Z64NJrHHWqhSVwOgF800=
   YOI_URL="git+https://gitea.hareworks.net/Hare/yoi.git?rev=${YOI_REV}"
   set -euo pipefail

   test "$(jq -r '.nodes.yoi.locked.rev' flake.lock)" = "$YOI_REV"
   test "$(jq -r '.nodes.yoi.locked.narHash' flake.lock)" = "$YOI_NAR_HASH"
   nix flake metadata --json --no-write-lock-file \
     --override-input yoi "$YOI_URL" . |
     jq -e --arg rev "$YOI_REV" --arg narHash "$YOI_NAR_HASH" \
       '.locks.nodes.yoi.locked | select(.rev == $rev and .narHash == $narHash)' >/dev/null
   ```

   If either check fails, stop and resolve the source mismatch; do not accept
   a new revision or hash. `--override-input` already implies
   `--no-write-lock-file`; the explicit flag makes the no-lock-write intent
   visible. Record the lock checksum before installation and verify it again
   afterwards:

   ```sh
   LOCK_SHA=$(sha256sum flake.lock | cut -d' ' -f1)
   ```

   Install using that exact override:

   ```sh
   nixos-install --flake /mnt/etc/nixos/cornflake#sakura \
     --override-input yoi "$YOI_URL" \
     --no-write-lock-file
   test "$LOCK_SHA" = "$(sha256sum flake.lock | cut -d' ' -f1)"
   ```

6. Set a strong local root password when the installer asks. Before rebooting,
   set the `sakura` account password from the installer console for local
   console login and password-prompted sudo:

   ```sh
   nixos-enter --root /mnt -c 'passwd sakura'
   nixos-enter --root /mnt -c 'id sakura'
   ```

   Confirm the `id` output contains `wheel`. This password does not enable SSH
   password authentication. Root remains available only through the cloud
   console. Shut down, detach the installer ISO, then boot from the disk.
7. From an authorized client, confirm the host key through a trusted channel
   before accepting it, then verify access as `sakura` using the approved
   private key. Keep SSH password authentication and root SSH disabled; use
   the cloud console for recovery.

## Rebuilds and verification

Keep the flake and its original `flake.lock` in `/etc/nixos/cornflake`. The
flake input declaration and lock entry remain the upstream SSH URL, locked to
the verified revision and NAR hash above. Because they are left unchanged,
pass the same HTTPS override on every flake command that evaluates this
project, including future rebuilds:

```sh
cd /etc/nixos/cornflake
YOI_REV=4afbe53f35acd89f38d62fd7f9dcb0ad1f0a7e28
YOI_NAR_HASH=sha256-gdsOwfHkaoX4lAHcD3suE7/Z64NJrHHWqhSVwOgF800=
YOI_URL="git+https://gitea.hareworks.net/Hare/yoi.git?rev=${YOI_REV}"
set -euo pipefail
LOCK_SHA=$(sha256sum flake.lock | cut -d' ' -f1)

nix flake show --no-write-lock-file --override-input yoi "$YOI_URL" .
nix eval --no-write-lock-file --override-input yoi "$YOI_URL" \
  .#nixosConfigurations.sakura.config.system.build.toplevel.drvPath --raw
nix build --no-write-lock-file --override-input yoi "$YOI_URL" \
  .#nixosConfigurations.sakura.config.system.build.toplevel \
  --no-link --print-out-paths
sudo nixos-rebuild switch --flake /etc/nixos/cornflake#sakura \
  --override-input yoi "$YOI_URL" --no-write-lock-file
test "$LOCK_SHA" = "$(sha256sum flake.lock | cut -d' ' -f1)"
```

The pinned URL and the checked `rev` plus `narHash` make this override select
the same source content on every run. The explicit no-write flag keeps the
repository lock file unchanged; do not run `nix flake update`, `nix flake
lock`, or `--commit-lock-file` as part of this install path.

After first boot, use the console or the approved SSH key to check:

```sh
id
sudo -v
sudo -l
sudo sshd -T | grep -E '^(permitrootlogin|passwordauthentication|kbdinteractiveauthentication) '
```

The account must be in `wheel`; `sudo -v` should request the local `sakura`
password. The SSH settings should report `permitrootlogin no`,
`passwordauthentication no`, and `kbdinteractiveauthentication no`. From the
authorized client, verify public-key access as `sakura`; root SSH and password
authentication should remain rejected.

The manual commands intentionally do not infer a device name from disk order.
They format the selected target disk and erase its existing partition table.
The actual disk path, size, and blank status must be checked in the console.

## Inputs, pricing, and coupon notes (checked 2026-12-03)

The `yoi` Git commit was fetched over HTTPS at the locked revision using a
non-interactive Git command with the credential helper disabled; the previous
README statement that the source was private or required SSH authentication
was incorrect. The NAR hash check above is required to confirm the HTTPS result
is byte-for-byte the same Nix source as the existing lock entry; it has not
been run in this Windows environment because Nix is unavailable and WSL could
not be started (`Wsl/EnumerateDistros/Service/E_ACCESSDENIED`).
The other locked flake sources must also be available from their public
upstreams or the local Nix store.

Sakura Cloud's official manual says uploaded ISO images are FTPS transfers,
with 5/10/20 GB upload areas, and that server installation from ISO is done in
normal mode with a blank disk. Its disk manual recommends VirtIO for modern
Linux guests. The standard server page does not enumerate a selectable boot
firmware setting; the BIOS/GRUB layout here follows the regular server path,
while the official confidential-VM manual specifically requires UEFI for that
special plan. Reconfirm the selected plan and boot behavior in the zone's
control panel before provisioning.

Server and disk prices vary by zone and size; ISO storage is also charged.
Check the live price breakdown before creating resources. The coupon for this
plan is separate from the earlier government-cloud campaign; do not use that
campaign's amount, zone, period, or eligible resources as the terms for this
coupon. Verify the currently held coupon's own official eligibility, target
zone, eligible resources, expiry, and balance before relying on it.

Official references:

- [NixOS downloads](https://nixos.org/download/)
- [Sakura Cloud server creation](https://manual.sakura.ad.jp/cloud/server/create-delete.html)
- [Sakura Cloud ISO images](https://manual.sakura.ad.jp/cloud/storage/isoimage.html)
- [Sakura Cloud disk creation](https://manual.sakura.ad.jp/cloud/storage/disk.html)
- [Sakura Cloud server prices](https://cloud.sakura.ad.jp/products/server/)
- [Confidential VM boot requirements](https://manual.sakura.ad.jp/cloud/server/confidential-vm-plan/about.html)
- [Nix flake metadata and input override options](https://nix.dev/manual/nix/2.36/command-ref/new-cli/nix3-flake-metadata)
