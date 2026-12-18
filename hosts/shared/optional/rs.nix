# System-side half of home-manager/features/rs.nix (RuneScape / Jagex
# Launcher). Import on any host whose home-manager config includes that file.
{...}: {
  # Run AppImages when exec'd directly (binfmt -> appimage-run). The Jagex
  # Launcher self-updates and then restarts by exec'ing its own AppImage path;
  # without this the restart silently fails and the launcher just disappears
  # after every update. home-manager can't register binfmt handlers, so this
  # has to live at the system level.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
