{
  pkgs,
  lib,
  ...
}: let
  # ---------------------------------------------------------------------------
  # Declarative CS2 config, shared by every Steam account on this machine.
  #
  # CS2 keeps settings per account (userdata/<id>/730/local/cfg/*.vcfg), but a
  # .cfg in the game's own cfg/ dir is shared. The activation script below
  # copies this file there as nix.cfg, and `+exec nix` in the Steam launch
  # options runs it on every start - so in-game menu changes are reset to
  # these values next launch. Change settings HERE, then rebuild.
  #
  # Seeded from the "M. Verstappen" account's settings (Dec 2026).
  # Video settings (resolution, 4:3, fullscreen, quality) are NOT cvars - they
  # live in each account's cs2_video.txt and are still set in-game.
  # ---------------------------------------------------------------------------
  convars = {
    # Mouse
    sensitivity = "1.5";
    zoom_sensitivity_ratio = "1";
    m_pitch = "0.022";
    m_yaw = "0.022";
    sensitivity_y_scale = "1";
    mouse_inverty = "false";

    # Crosshair (classic static, red, outlined)
    crosshair = "true";
    cl_crosshairstyle = "4";
    cl_crosshairsize = "2.5";
    cl_crosshairthickness = "0.5";
    cl_crosshair_gap = "2";
    cl_crosshair_length = "4";
    cl_crosshair_thickness = "1";
    cl_crosshairdot = "false";
    cl_crosshair_t = "false";
    cl_crosshairalpha = "200";
    cl_crosshaircolor_r = "255";
    cl_crosshaircolor_g = "0";
    cl_crosshaircolor_b = "0";
    cl_crosshaircolor_a = "255";
    cl_crosshair_drawoutline = "1";
    cl_crosshairoutline_r = "0";
    cl_crosshairoutline_g = "0";
    cl_crosshairoutline_b = "0";
    cl_crosshairoutline_a = "255";
    cl_crosshair_recoil = "false";
    cl_crosshair_sniper_width = "1";
    cl_crosshair_screen_height = "1024";
    cl_crosshair_dynamic_maxdist_splitratio = "0.3";
    cl_crosshair_dynamic_splitalpha_innermod = "1";
    cl_crosshair_dynamic_splitalpha_outermod = "0.5";
    cl_crosshair_dynamic_splitdist = "6";
    cl_crosshair_dynamic_spread_limit = "181";
    cl_crosshair_friendly_warning = "1";
    cl_ironsight_usecrosshaircolor = "false";
    cl_ironsight_dot_scale = "1";
    cl_grenadecrosshair_keepusercrosshair = "true";
    cl_grenadecrosshair_explosive = "true";
    cl_grenadecrosshair_flash = "true";
    cl_grenadecrosshair_smoke = "true";
    cl_grenadecrosshair_fire = "true";
    cl_grenadecrosshair_decoy = "true";
    cl_grenadecrosshairdelay_explosive = "0.5";
    cl_grenadecrosshairdelay_flash = "0.5";
    cl_grenadecrosshairdelay_smoke = "0.5";
    cl_grenadecrosshairdelay_fire = "0.5";
    cl_grenadecrosshairdelay_decoy = "0.5";

    # Viewmodel
    viewmodel_fov = "60";
    viewmodel_offset_x = "1";
    viewmodel_offset_y = "1";
    viewmodel_offset_z = "-1";
    viewmodel_presetpos = "1";
    cl_prefer_lefthanded = "false";

    # Gameplay / controls
    cl_sniper_auto_rezoom = "true";
    cl_sniper_delay_unscope = "false";
    cl_debounce_zoom = "true";
    cl_silencer_mode = "0";
    cl_use_opens_buy_menu = "false";
    cl_weapon_stealth_reload_toggle = "false";
    cl_inventory_radial_immediate_select = "true";
    cl_inventory_radial_tap_to_cycle = "true";
    cl_buywheel_nonumberpurchasing = "false";
    cl_buywheel_donate_key = "0";
    cl_buymenu_ct_nextround_low = "1400";
    cl_buymenu_ct_nextround_high = "5000";
    cl_buymenu_t_nextround_low = "1400";
    cl_buymenu_t_nextround_high = "5000";
    option_duck_method = "false"; # hold, not toggle
    option_speed_method = "false";
    hud_fastswitch = "0";
    cl_radial_radio_tap_to_ping = "true";
    input_button_code_is_scan_code_scd = "true";
    con_enable = "true";

    # HUD
    cl_hud_color = "0";
    hud_scaling = "1";
    hud_showtargetid = "true";
    cl_showloadout = "true";
    closecaption = "false";
    cl_teammate_colors_show = "1";
    cl_teamid_overhead_mode = "3";
    cl_color = "1";
    r_drawtracers_firstperson = "true";
    cl_hud_telemetry_frametime_show = "1";
    cl_hud_telemetry_ping_show = "1";
    cl_hud_telemetry_net_misdelivery_show = "1";

    # Radar
    cl_radar_always_centered = "true";
    cl_radar_rotate = "true";
    cl_radar_scale = "0.25";
    cl_radar_icon_scale_min = "0.6";
    cl_hud_radar_scale = "1";
    cl_radar_square_with_scoreboard = "true";

    # Audio
    volume = "0.8";
    snd_headphone_eq = "0";
    snd_spatialize_lerp = "0";
    snd_mute_losefocus = "true";
    snd_voipvolume = "1";
    voice_vox = "0"; # push-to-talk
    snd_menumusic_volume = "0.003166";
    snd_menumap_volume = "0.008886";
    snd_roundstart_volume = "0";
    snd_roundaction_volume = "0";
    snd_roundend_volume = "0.16";
    snd_mvp_volume = "0.16";
    snd_mapobjective_volume = "0.04";
    snd_tensecondwarning_volume = "0.04";
    snd_deathcamera_volume = "0.16";

    # Network / misc
    rate = "786432";
    mm_dedicated_search_maxping = "150";
    r_fullscreen_gamma = "2.2";
    engine_no_focus_sleep = "20";
  };

  # Binds that differ from CS2's defaults (game/csgo/cfg/user_keys_default.vcfg).
  # null = unbind. Applied after the unbinds, so order doesn't matter.
  binds = {
    "7" = null;
    "8" = null;
    "0" = null;
    "MWHEELDOWN" = null;
    "MOUSE3" = null;
    "MWHEELUP" = "+jump";
    "MOUSE4" = "player_ping";
    "x" = "+voicerecord";
    "c" = "slot7"; # flashbang
    "v" = "slot8"; # smoke
    "z" = "slot10"; # molotov
    "l" = "slot12"; # healthshot
    # practice-server helpers
    "n" = "noclip";
    "o" = "current_aim";
    "p" = "spawn_cycle";
    # Defaults, pinned explicitly: a since-removed Mouse 5 right-click toggle
    # could leave MOUSE2 unbound / MOUSE5 bound in the per-account vcfg.
    "MOUSE2" = "+attack2";
    "MOUSE5" = null;
  };

  cfgText = lib.concatStringsSep "\n" (
    ["// Generated by home-manager (home-manager/features/cs2.nix). Do not edit here."]
    ++ lib.mapAttrsToList (k: v: ''${k} "${v}"'') convars
    ++ lib.mapAttrsToList (k: _: ''unbind "${k}"'') (lib.filterAttrs (_: v: v == null) binds)
    ++ lib.mapAttrsToList (k: v: ''bind "${k}" "${v}"'') (lib.filterAttrs (_: v: v != null) binds)
    ++ [''echo "nix.cfg loaded"'' ""]
  );
  cfgFile = pkgs.writeText "cs2-nix.cfg" cfgText;
in {
  # Copy (not symlink) into the game dir: CS2 runs inside Steam's
  # pressure-vessel container, where a symlink into /nix/store may not resolve.
  # Skipped silently if CS2 isn't installed.
  home.activation.cs2Config = lib.hm.dag.entryAfter ["writeBoundary"] ''
    cs2cfg="$HOME/.local/share/Steam/steamapps/common/Counter-Strike Global Offensive/game/csgo/cfg"
    if [ -d "$cs2cfg" ]; then
      run install -m644 ${cfgFile} "$cs2cfg/nix.cfg"
    fi
  '';

  # MangoHud performance overlay. Toggle in-game with Right Shift+F12.
  # Using programs.mangohud instead of a bare package install so the config
  # below ships declaratively. It runs as a Vulkan layer inside CS2, enabled
  # from the Steam launch options (see the note at the bottom of this file).
  # The layer is named VK_LAYER_MANGOHUD_overlay_64_x86_64 in the nixpkgs build
  # (~/.nix-profile/share/vulkan/implicit_layer.d/MangoHud.x86_64.json), not
  # the upstream VK_LAYER_MANGOHUD_overlay_x86_64 - use that name in
  # VK_INSTANCE_LAYERS or the loader silently skips it.
  programs.mangohud = {
    enable = true;
    settings = {
      fps_limit = 0;
      cpu_stats = true;
      cpu_temp = true;
      gpu_stats = true;
      gpu_temp = true;
      ram = true;
      vram = true;
      frametime = true;
      frame_timing = true;
      # Small, top-left, semi-transparent so it stays out of the way.
      position = "top-left";
      font_size = 20;
      background_alpha = 0.4;
      toggle_hud = "Shift_R+F12";
    };
  };

  # rofi launcher: appears in the "apps" tab as "Counter-Strike 2".
  # `steam -applaunch 730` starts CS2 through Steam, which applies whatever
  # launch options are configured for the game in Steam (the gamescope +
  # mangohud wrapper - see below). i3 routes it to workspace 3 via the
  # `assign [class="cs2"]` rule in desktop.nix.
  # xdg.desktopEntries.cs2 = {
  #   name = "Counter-Strike 2";
  #   exec = "steam -applaunch 730";
  #   icon = "steam";
  #   categories = ["Game"];
  # };

  # ---------------------------------------------------------------------------
  # ONE-TIME MANUAL STEP (Steam substitutes %command% at launch, so this can't
  # live in the .desktop exec - it must go in Steam's per-game field):
  #
  #   Steam -> CS2 -> gear/Properties -> General -> Launch Options, paste:
  #
  #   SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=pipewire VK_INSTANCE_LAYERS=VK_LAYER_VALVE_steam_overlay_64:VK_LAYER_MANGOHUD_overlay_64_x86_64 ENABLE_VK_LAYER_VALVE_steam_overlay_1=0 gamemoderun %command% -novid -nojoy -high +fps_max 250 +fps_max_ui 64 +exec nix
  #
  # (One line - Steam's field takes it verbatim, so no backslash continuation.)
  #
  # NO gamescope: nested gamescope on the NVIDIA proprietary driver under X11
  #   runs headless here (game has audio + GPU load but never maps a visible
  #   window), so CS2 wouldn't show up. Without gamescope, CS2 opens as a
  #   normal window (class "cs2") that i3 routes to workspace 3 via the
  #   `assign [class="cs2"]` rule in desktop.nix - the setup that worked before.
  #
  # env: SDL_VIDEODRIVER=x11 keeps SDL off Wayland on this X11/i3 session;
  #   SDL_AUDIODRIVER=pipewire routes audio via pipewire. (Old
  #   PROTON_NO_FSYNC/ESYNC dropped - CS2 is native, no Proton.)
  #
  # MangoHud + Steam overlay: VK_INSTANCE_LAYERS enables MangoHud's Vulkan
  #   layer (it reads the programs.mangohud config above) AND forces Steam's
  #   overlay layer to load before it. MangoHud 0.8.3 (what nixos-26.05 ships)
  #   breaks the Steam overlay when its layer sits directly in front of
  #   Steam's: the overlay goes invisible/unclickable and swallows input
  #   (flightlessmango/MangoHud#2049). ENABLE_VK_LAYER_VALVE_steam_overlay_1=0
  #   stops Steam's layer also loading implicitly in the old order.
  #   Fixed in MangoHud 0.8.4 - once nixpkgs has it, plain MANGOHUD=1 in place
  #   of those two vars is enough again.
  #
  # 4:3 STRETCHED: set Aspect Ratio 4:3 + a 4:3 resolution and Fullscreen in
  #   CS2's own Video settings. The stretch to fill the 16:9 panel is done by
  #   the NVIDIA driver's flat-panel scaling (set "Force Full GPU scaling" once
  #   in nvidia-settings -> X Server Display Config -> Advanced, if bars show).
  # gamemoderun applies the gamemode CPU/scheduler tweaks enabled in steam.nix.
  # CS2 args (after %command%): -novid skips the intro, -nojoy disables the
  #   joystick subsystem (minor perf/startup win), -high raises priority,
  #   +fps_max 250 caps the engine in-game, +fps_max_ui 64 caps menus/UI
  #   (default 120) so the GPU idles in the main menu. +exec nix runs the
  #   declarative config from the top of this file.
  # ---------------------------------------------------------------------------

  # ---------------------------------------------------------------------------
  # ONE-TIME MANUAL STEP (also a Steam client setting, so also not expressible
  # here):
  #
  #   Steam -> Settings -> Downloads -> uncheck "Enable Shader Pre-Caching"
  #
  # This is what caused the hour-long "processing Vulkan shaders" screen on
  # every CS2 launch. It is Steam's fossilize pass, NOT the NVIDIA driver's own
  # shader cache (that one is configured via __GL_SHADER_DISK_CACHE* in the
  # host configuration.nix, and works fine).
  #
  # Why it never converged, from ~/.local/share/Steam/logs/shader_log.txt:
  #   fossilize_replay only writes its progress marker
  #   (shadercache/730/fozpipelinesv6/replay_cache.<hash>.foz) on CLEAN
  #   COMPLETION. Skipping the screen kills the process, so an hour of work is
  #   discarded and the next launch restarts from zero. The log showed one
  #   "completed" line in a week and ~10 "Considering it killed" lines; the
  #   replay_cache sat unchanged at 782 KB while steam_pipeline_cache.foz grew
  #   to 5.7 GB. Letting it finish once does not fix it either - Valve keeps
  #   pushing new crowd-sourced pipelines for CS2, so there is always fresh
  #   work within days, and 5.7 GB of replay on a 1070 is roughly that hour.
  #
  # Nothing is lost by disabling it: on the NVIDIA proprietary driver the
  # precompiled output largely lands in directories the game never reads
  # (ValveSoftware/steam-for-linux#9803). CS2 compiles its pipelines at runtime
  # into the driver cache instead, which persists because SKIP_CLEANUP stops
  # the driver evicting it. Expect some shader hitching for the first session
  # or two while that cache fills, then nothing.
  #
  # After disabling, ~/.local/share/Steam/steamapps/shadercache/ (~8.9 GB, of
  # which 5.5 GB is CS2's fozpipelinesv6) can be deleted to reclaim the space.
  # ---------------------------------------------------------------------------
}
