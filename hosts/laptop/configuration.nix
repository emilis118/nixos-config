# Dad's laptop (i5-8250U), formerly my personal one; it stays at his home.
# `tetis` is his account: autologin into Plasma with a browser and an office
# suite, nothing else. Mine stays only to
# administer it, from afar over Tailscale. The same split as desktop/ieva and
# daq-laptop/cryolab; my home profile (home-manager/laptop.nix) is just the
# shell.
{
  config,
  lib,
  pkgs,
  ...
}: let
  # Public halves of the ssh keys allowed in as me: `ssh/tetis_laptop` from
  # secrets/common.yaml, which sops-nix installs on my machines
  # (`ssh-keygen -y -f ~/.ssh/tetis_laptop` prints it; README "laptop").
  # While this is empty, sshd takes my account password instead (still only
  # over Tailscale, see below); a key here switches password logins off on
  # the next rebuild.
  adminKeys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINrWv+gzR6LinR1j2Oe7b5gPUDlFnBPWay67TljxMCrn emilis -> tetis-laptop"];
in {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./../shared/global # auto picks default.nix
    ./../shared/optional/kde.nix # plasma 6 on wayland + sddm (brings dolphin)
    # lid suspend-then-hibernate, thermald, firmware, sysctl/tmpfs tuning
    ./../shared/optional/laptop.nix
    ./../shared/optional/tailscale.nix # my way in, see sshd below
    ./../shared/users/tetis # emilis comes from shared/global
  ];

  # Networking. Also the machine's name in the tailnet, which is what
  # `tailscale ip -4 tetis-laptop` looks up.
  networking.hostName = "tetis-laptop";

  # hibernate image lives in the swap partition (hardware-configuration.nix)
  boot.resumeDevice = "/dev/disk/by-uuid/3ee88bae-d698-4c4c-830d-78c04bc11729";

  # optional/laptop.nix brings TLP, but Plasma turns on power-profiles-daemon
  # (the power-mode switch in its battery applet), and that module refuses to
  # evaluate alongside TLP. The applet is the one he can actually use.
  services.tlp.enable = lib.mkForce false;

  # Video decoding on the UHD 620 instead of the CPU. Without a VA-API driver
  # Firefox decodes YouTube in software, which on four 15 W cores means fan
  # noise and a flat battery. iHD covers this generation (Kaby Lake R).
  hardware.graphics = {
    enable = true;
    extraPackages = [pkgs.intel-media-driver];
  };

  # He lives in Lithuania: local time and Lithuanian formats (dates, euro, A4,
  # decimal comma), with the interface itself left in English
  # (i18n.defaultLocale from global/locale.nix). Forced because
  # global/locale.nix sets the same options for the machines in France.
  time.timeZone = lib.mkForce "Europe/Vilnius";
  i18n.extraLocaleSettings = lib.mkForce (lib.genAttrs [
    "LC_ADDRESS"
    "LC_IDENTIFICATION"
    "LC_MEASUREMENT"
    "LC_MONETARY"
    "LC_NAME"
    "LC_NUMERIC"
    "LC_PAPER"
    "LC_TELEPHONE"
    "LC_TIME"
  ] (_: "lt_LT.UTF-8"));

  # Plasma's own apps, trimmed to what he'd open: the music player, the help
  # browser and okular (Firefox opens PDFs, see below) go. Dolphin, gwenview
  # for photos, ark for zips, spectacle for screenshots he can send me, and
  # konsole for when I'm at the keyboard all stay.
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    khelpcenter
    okular
  ];

  # Boot straight into his Plasma session: the laptop stays at home, so a
  # password would only get in his way (his profile turns the lock screen off
  # for the same reason). defaultSession stays what plasma6 sets ("plasma",
  # the Wayland one).
  services.displayManager.autoLogin = {
    enable = true;
    user = "tetis";
  };
  # If he ever logs out, his is the only account to click: mine is hidden
  # from the user list, and SDDM's "Other..." still takes a typed username.
  services.displayManager.hiddenUsers = ["nobody" "emilis"];
  # Autologin means PAM never sees a password, so kwallet can't be unlocked
  # at login and Plasma would ask him for a wallet password instead. Switched
  # off as on `desktop` and daq-laptop (see the comment there); plasma-nm
  # then keeps wifi passwords in plain text under ~/.config.
  environment.etc."xdg/kwalletrc".text = ''
    [Wallet]
    Enabled=false
  '';
  security.pam.services.login.kwallet.enable = lib.mkForce false;
  security.pam.services.kde.kwallet.enable = lib.mkForce false;

  # Firefox: the web, and PDFs in its built-in viewer. The policies are
  # system-wide (/etc/firefox/policies), so they hold in any profile.
  # uBlock Origin is force-installed so it can't be switched off by
  # accident: most of what goes wrong on a parent's computer starts with
  # a scam ad.
  programs.firefox = {
    enable = true;
    policies = {
      ExtensionSettings."uBlock0@raymondhill.net" = {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
        installation_mode = "force_installed";
      };
      EnableTrackingProtection = {
        Value = true;
        Cryptomining = true;
        Fingerprinting = true;
      };
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      FirefoxHome = {
        SponsoredTopSites = false;
        SponsoredPocket = false;
      };
    };
  };

  # System defaults (/etc/xdg/mimeapps.list) rather than home-manager's, for
  # the same reason as on `desktop`: Plasma's "Default Applications" page
  # needs to be able to write over them.
  xdg.mime.defaultApplications = let
    firefox = ["firefox.desktop"];
  in {
    "application/pdf" = firefox;
    "text/html" = firefox;
    "x-scheme-handler/http" = firefox;
    "x-scheme-handler/https" = firefox;
  };

  # Remote maintenance: sshd for me only, and only over the tailnet
  # (optional/tailscale.nix). Port 22 is not opened on wifi or ethernet
  # (openFirewall = false), only on the tailscale interface. After joining
  # the tailnet, turn off key expiry for this machine in the Tailscale admin
  # console, or it drops off after 180 days and so does my way in.
  # Rebuild from my own machine (`tetis` is the ssh alias from
  # home-manager/features/cli/ssh.nix):
  #   nixos-rebuild switch --flake .#laptop --target-host tetis --sudo --ask-sudo-password
  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = adminKeys == [];
      KbdInteractiveAuthentication = false;
      # his account is never meant to be logged into from outside
      AllowUsers = ["emilis"];
    };
  };
  users.users.emilis.openssh.authorizedKeys.keys = adminKeys;
  networking.firewall.interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts = [22];

  # No secrets.enable and no nordvpn: sops would put my ssh keys and the
  # NordLynx key on his machine. The laptop's age key is also out of
  # .sops.yaml.

  system.stateVersion = "24.11"; # Did you read the comment?
}
