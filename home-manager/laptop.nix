# My account on `laptop`, which is Dad's machine now: admin only (sudo,
# rebuilds), reached over ssh through Tailscale. The same shell-only profile
# as desktop.nix and daq-laptop.nix rather than roles/personal: the
# i3/rofi/polybar/dunst tooling has no session to run in here, and dunst
# would fight Plasma over the notification bus.
{
  programs.home-manager.enable = true;

  home.username = "emilis";
  home.homeDirectory = "/home/emilis";
  # what ./global had set for this account; keep it for the existing home
  home.stateVersion = "25.05";

  imports = [
    ./features/cli
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    # `nh` reads this; clone the repo there if you want to rebuild from the
    # machine itself instead of `nixos-rebuild --target-host`
    FLAKE = "/home/emilis/00_projects/nixos-config";
  };
}
