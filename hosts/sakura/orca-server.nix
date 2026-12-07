{ pkgs, ... }:

let
  orcaServer = pkgs.stdenvNoCC.mkDerivation {
    pname = "orca-server";
    version = "1.4.293";

    src = pkgs.fetchurl {
      url = "https://github.com/stablyai/orca/releases/download/v1.4.293/orca-server-linux-x64.tar.gz";
      sha256 = "db6f9351eba18531fd1baf870ca836f80f0c394baaf55703fb3ba5b102673c03";
    };

    nativeBuildInputs = [
      pkgs.autoPatchelfHook
      pkgs.coreutils
      pkgs.gnutar
      pkgs.jq
    ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib ];
    dontUnpack = true;
    dontStrip = true;

    # autoPatchelfHook registers autoPatchelfPostFixup in postFixupHooks when
    # its setup hook is sourced. Append reconciliation in preFixup so it runs
    # after that patching hook and records the identity of the final files.
    preFixup = ''
      reconcileOrcadArtifactVersion() (
        set -eu

        local -a bundledNodes
        bundledNodes=( "$out"/runtimes/node-*/bin/node )
        if (( ''${#bundledNodes[@]} != 1 )); then
          echo "Expected one bundled Orca Node runtime, found ''${#bundledNodes[@]}." >&2
          return 1
        fi
        local node="''${bundledNodes[0]}"
        local server="$out/orcad/orcad-server.js"
        local versionFile="$out/orcad/.version"
        if [[ ! -x "$node" || ! -f "$server" || ! -f "$versionFile" ]]; then
          echo "The Orca server archive is missing its Node runtime, entry point, or version file." >&2
          return 1
        fi

        local upstreamVersion
        IFS= read -r upstreamVersion < "$versionFile"
        if [[ ! "$upstreamVersion" =~ ^([0-9]+\.[0-9]+\.[0-9]+)\+[a-f0-9]{12}$ ]]; then
          echo "The upstream Orca version file is invalid: $upstreamVersion" >&2
          return 1
        fi
        local versionBase="''${BASH_REMATCH[1]}"

        local nodeVersion
        nodeVersion="$("$node" --version)"
        if [[ ! "$nodeVersion" =~ ^v?([0-9]+\.[0-9]+\.[0-9]+)$ ]]; then
          echo "The bundled Orca Node version is invalid: $nodeVersion" >&2
          return 1
        fi
        local runtimeVersion="''${BASH_REMATCH[1]}"

        local tempDir
        tempDir="$(mktemp -d)"
        trap 'rm -rf -- "$tempDir"' EXIT
        mkdir -p "$tempDir"/{home,cache,config,data,state,runtime,user-data,tmp}
        local nonce="00000000-0000-4000-8000-000000000001"
        local responseFile="$tempDir/startup-preflight.json"

        "${pkgs.coreutils}/bin/timeout" --signal=TERM --kill-after=5s 180s \
          "${pkgs.coreutils}/bin/env" \
          HOME="$tempDir/home" \
          XDG_CACHE_HOME="$tempDir/cache" \
          XDG_CONFIG_HOME="$tempDir/config" \
          XDG_DATA_HOME="$tempDir/data" \
          XDG_STATE_HOME="$tempDir/state" \
          XDG_RUNTIME_DIR="$tempDir/runtime" \
          TMPDIR="$tempDir/tmp" \
          ORCA_USER_DATA="$tempDir/user-data" \
          ORCA_USER_DATA_PATH="$tempDir/user-data" \
          ORCA_BACKGROUND_LAUNCH=1 \
          "$node" "$server" --orcad-startup-preflight "$nonce" \
          > "$responseFile"

        "${pkgs.jq}/bin/jq" --exit-status --slurp \
          --arg nonce "$nonce" \
          --arg runtimeVersion "$runtimeVersion" \
          --arg versionBase "$versionBase" \
          'length == 1 and
            (.[0] | . as $response |
              ($response | type == "object") and
              $response.type == "orca_profile_state_ready" and
              $response.nonce == $nonce and
              $response.runtime == "node" and
              $response.runtimeVersion == $runtimeVersion and
              ($response.artifactVersion |
                type == "string" and
                test("^[0-9]+\\.[0-9]+\\.[0-9]+\\+[a-f0-9]{12}$") and
                startswith($versionBase + "+")))' \
          "$responseFile" > /dev/null

        local artifactVersion
        artifactVersion="$("${pkgs.jq}/bin/jq" --exit-status --raw-output '.artifactVersion' "$responseFile")"
        printf '%s\n' "$artifactVersion" > "$versionFile"
      )

      postFixupHooks+=(reconcileOrcadArtifactVersion)
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      ${pkgs.gnutar}/bin/tar -xzf "$src" --strip-components=1 -C "$out"
      runHook postInstall
    '';

    meta = {
      description = "Orca headless remote server and CLI";
      mainProgram = "orca-ide";
      platforms = [ "x86_64-linux" ];
    };
  };

  waitForTailscaleAddress = pkgs.writeShellScript "wait-for-orca-tailscale-address" ''
    set -eu
    mapfile -t tailscaleAddresses < <(
      ${pkgs.iproute2}/bin/ip -4 -o address show dev tailscale0 scope global 2>/dev/null \
        | while read -r _ _ _ address _; do
            printf '%s\n' "''${address%%/*}"
          done
    )
    if (( ''${#tailscaleAddresses[@]} != 1 )); then
      echo "Expected exactly one global IPv4 address on tailscale0; found ''${#tailscaleAddresses[@]}." >&2
      exit 1
    fi
    tailscaleAddress="''${tailscaleAddresses[0]}"
    if [[ ! "$tailscaleAddress" =~ ^100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
      echo "Refusing non-tailnet IPv4 address on tailscale0: $tailscaleAddress" >&2
      exit 1
    fi
    printf '%s\n' "Starting Orca on Tailscale IPv4 $tailscaleAddress." >&2
    exec ${orcaServer}/bin/orca-ide serve --supervise --bind "$tailscaleAddress" --port 6768 --pairing-address "$tailscaleAddress" --no-pairing --refuse-public
  '';
in
{
  users.users.sakura = {
    uid = 1000;
    linger = true;
  };

  environment.systemPackages = [ orcaServer ];

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 6768 ];

  systemd.services.orca-server = {
    description = "Orca headless remote server";
    wantedBy = [ "multi-user.target" ];
    wants = [
      "network-online.target"
      "tailscaled.service"
      "user@1000.service"
    ];
    after = [
      "network-online.target"
      "tailscaled.service"
      "user@1000.service"
    ];

    serviceConfig = {
      Type = "simple";
      User = "sakura";
      Group = "users";
      WorkingDirectory = "/home/sakura";
      Environment = [
        "HOME=/home/sakura"
        "XDG_RUNTIME_DIR=/run/user/1000"
        "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus"
        "PATH=/run/current-system/sw/bin:/home/sakura/.nix-profile/bin:/nix/var/nix/profiles/default/bin"
      ];
      ExecStart = "${waitForTailscaleAddress}";
      Restart = "on-failure";
      RestartSec = "5s";
      UMask = "0077";
    };
  };
}
