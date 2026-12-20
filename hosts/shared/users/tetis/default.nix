{
  # Dad's account on `laptop`. Plasma with autologin, and no `wheel`: the
  # machine is administered from the emilis account over ssh, the same split
  # as users/ieva on `desktop`. sshd only lets emilis in (hosts/laptop), and
  # with autologin and no lock screen he only meets this password if he logs
  # out.
  users.users.tetis = {
    isNormalUser = true;
    description = "Tėtis";
    # Only used the first time the account is created, and it lands in the
    # world-readable nix store. Set his real one on the machine with
    # `sudo passwd tetis`.
    initialPassword = "123456";
    home = "/home/tetis";
    # change wifi networks without asking me for the admin password
    extraGroups = ["networkmanager"];
  };
}
