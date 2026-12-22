# My personal laptop; takes over from `laptop`, which is Dad's machine now.
{config, ...}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./../shared/global # auto picks default.nix
    ./../shared/optional/i3.nix # sddm + i3 session
    # lid/hibernate handling, tlp + thermald, autorandr, sysctl/tmpfs tuning,
    # laptop diagnostics tooling
    ./../shared/optional/laptop.nix
    ./../shared/optional/steam.nix
    ./../shared/optional/rs.nix # system side of home-manager/features/rs.nix
    # udev access for the CD drive and Lexia, passed through to the Windows VM
    ./../shared/optional/vm-usb-passthrough.nix
  ];

  # Networking
  networking.hostName = "personal-laptop";

  # hibernate image lives in the swap partition (hardware-configuration.nix)
  boot.resumeDevice = (builtins.head config.swapDevices).device;

  # sops-nix: every key in secrets/common.yaml (the `secrets.sshKeys` default)
  # and the NordLynx private key below. Off until this machine's age key is a
  # recipient in .sops.yaml, since activation fails before that; flip it to
  # true then (README "personal-laptop").
  secrets.enable = false;

  # NordLynx; needs the secrets, so it comes on together with them. Off at
  # boot (nordvpn.autoStart stays false) — `vpn up`, the polybar shield, or
  # mod+d → vpn-menu brings it up.
  nordvpn.enable = config.secrets.enable;

  system.stateVersion = "26.05"; # Did you read the comment?
}
