{
  # Tailscale, for reaching a machine that sits behind someone else's router
  # (Dad's laptop) from mine, with nothing set up on that router. Both ends
  # import this; what may be reached over it (sshd on the laptop) is opened by
  # the host itself, on the tailscale interface only.
  #
  # Join each machine once:
  #
  #   sudo tailscale up --accept-dns=false
  #
  # --accept-dns=false leaves the machine's own DNS alone. On amd-desktop
  # that is blocky (optional/blocky.nix), which Tailscale would otherwise
  # route around; on the laptop it means his internet never depends on
  # tailscaled being up. MagicDNS names don't resolve then, so reach a peer
  # by its address: `tailscale ip -4 tetis-laptop` looks it up from
  # tailscaled itself, no DNS involved, and the `tetis` ssh alias
  # (home-manager/features/cli/ssh.nix) does that for you. The flag is
  # remembered, and a later
  # `tailscale up` without it refuses to run rather than quietly reverting it.
  services.tailscale = {
    enable = true;
    # UDP port for direct connections. Without it traffic still flows, only
    # relayed through Tailscale's servers.
    openFirewall = true;
  };
}
