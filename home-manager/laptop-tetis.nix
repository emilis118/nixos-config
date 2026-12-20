# Dad's profile on `laptop`.
#
# Built like desktop-ieva.nix and, like it, deliberately not ./global, which
# is my account's i3 desktop. What is left is Plasma made to look like
# Windows, plus the three things he uses: the file manager, Firefox and
# OnlyOffice. Firefox itself (uBlock, and the default for PDFs and links) is
# set up system-wide in hosts/laptop, since it is the machine's only browser.
{
  pkgs,
  lib,
  osConfig,
  inputs,
  ...
}: let
  # Separate launchers for each OnlyOffice editor, as on Ieva's desktop. The
  # package only ships one .desktop file (the start page); --new:<kind> opens
  # a blank document of that kind straight away.
  officeEditor = kind: name: icon:
    pkgs.makeDesktopItem {
      name = "onlyoffice-${kind}";
      desktopName = name;
      exec = "onlyoffice-desktopeditors --new:${kind}";
      inherit icon;
      categories = ["Office"];
    };
  officeEditors = [
    (officeEditor "word" "Document" "x-office-document")
    (officeEditor "cell" "Spreadsheet" "x-office-spreadsheet")
    (officeEditor "slide" "Presentation" "x-office-presentation")
  ];

  # Desktop icons: each entry is the app's own .desktop file, copied into
  # ~/Desktop. `executable` because Plasma only runs a launcher from outside
  # the applications directories without an "untrusted program" prompt if
  # the file is executable.
  desktopIcons = {
    "org.kde.dolphin.desktop" = pkgs.kdePackages.dolphin; # file explorer
    "firefox.desktop" = osConfig.programs.firefox.finalPackage;
    "onlyoffice-desktopeditors.desktop" = pkgs.onlyoffice-desktopeditors;
    "onlyoffice-word.desktop" = builtins.elemAt officeEditors 0;
    "onlyoffice-cell.desktop" = builtins.elemAt officeEditors 1;
    "onlyoffice-slide.desktop" = builtins.elemAt officeEditors 2;
  };

  # pinned to the taskbar, left to right
  taskbarApps = [
    "org.kde.dolphin.desktop"
    "firefox.desktop"
    "onlyoffice-desktopeditors.desktop"
  ];
in {
  programs.home-manager.enable = true;

  home.username = "tetis";
  home.homeDirectory = "/home/tetis";
  home.stateVersion = "26.05";

  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
    ./features/onlyoffice.nix
  ];

  home.packages =
    [
      pkgs.fluent-icon-theme # Windows 11-style icons, see workspace below
    ]
    # in the app menu too, not just on the desktop
    ++ officeEditors;

  home.file = lib.mapAttrs' (file: pkg:
    lib.nameValuePair "Desktop/${file}" {
      source = "${pkg}/share/applications/${file}";
      executable = true;
    })
  desktopIcons;

  # Make Plasma feel like Windows. plasma-manager writes these keys into
  # Plasma's own config files on every switch and leaves every other key
  # alone (overrideConfig stays false), so anything he changes in System
  # Settings that isn't listed here sticks.
  programs.plasma = {
    enable = true;

    workspace = {
      colorScheme = "BreezeLight";
      iconTheme = "Fluent";
      cursor.theme = "Breeze_Light"; # white arrow, like Windows
      # single click selects, double click opens
      clickItemTo = "select";
    };

    # He's logged in automatically (hosts/laptop), so the lock screen would
    # be the one place he ever meets his password. Opening the lid or coming
    # back to an idle screen goes straight to the desktop; the screen still
    # blanks and the laptop still sleeps as before.
    kscreenlocker = {
      autoLock = false;
      lockOnResume = false;
    };

    # Windows-style taskbar: start menu and pinned apps on the left (the task
    # list fills the middle), tray and clock on the right, the show-desktop
    # sliver at the far end. Declaring panels makes plasma-manager rebuild
    # them at login whenever this list changes; it does so by deleting
    # plasma-org.kde.plasma.desktop-appletsrc, so any widgets added by hand
    # on the panel or desktop go with it then. The icons in ~/Desktop are
    # files and survive that.
    panels = [
      {
        location = "bottom";
        height = 44;
        floating = false;
        widgets = [
          "org.kde.plasma.kickoff"
          {
            iconTasks.launchers = map (app: "applications:${app}") taskbarApps;
          }
          "org.kde.plasma.systemtray" # wifi, battery, volume, keyboard layout
          {
            digitalClock.date = {
              enable = true;
              position = "belowTime";
            };
          }
          "org.kde.plasma.showdesktop"
        ];
      }
    ];

    # US and Lithuanian, the same pair as the system default in
    # global/base_config.nix. Win+Space switches (Plasma's own Meta+Alt+K
    # works too). No numlock setting: on a laptop keyboard that can turn
    # letter keys into digits.
    input.keyboard = {
      layouts = [
        {layout = "us";}
        {layout = "lt";}
      ];
      options = ["grp:win_space_toggle"];
    };
  };
}
