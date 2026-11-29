{
  config,
  lib,
  pkgs,
  ...
}:

{
  # X keyboard layout options (shared with the console; no X server needed on Wayland).
  services.xserver.xkb.layout = "us";

  # Enable touchpad support.
  services.libinput.enable = true;

  # Enable uinput support for virtual input devices (e.g. Lan Mouse)
  hardware.uinput.enable = true;

  # Enable Intel CPU/GPU drivers & hardware graphics acceleration
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      vpl-gpu-rt
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
      intel-vaapi-driver
    ];
  };

  # Steam client & gaming integration
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # An Anime Games Launcher (Universal multi-game launcher for Honkai Star Rail, ZZZ, Genshin, etc.)
  programs.anime-games-launcher.enable = true;
  # Dedicated Honkai: Star Rail launcher
  programs.honkers-railway-launcher.enable = true;
  # Dedicated Zenless Zone Zero launcher
  programs.sleepy-launcher.enable = true;

  # Intel CPU temperature/throttling daemon
  services.thermald.enable = true;

  # Enable sound with Pipewire.
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enable the Hyprland window manager.
  programs.hyprland = {
    enable = true;
    withUWSM = false;
    # Prevent the NixOS module from triggering a custom recompile of Hyprland
    # while keeping withUWSM = false.
    package = pkgs.hyprland // { override = _: pkgs.hyprland; };
  };

  # Niri is an alternative session; keep the existing login default.
  programs.niri = {
    enable = true;
    package = pkgs.niri;
    useNautilus = false; # Keep Thunar and use the GTK portal's file chooser.
  };
  services.displayManager.defaultSession = "hyprland";

  # Keep plain Hyprland (not UWSM) and Niri's upstream systemd session launcher.
  services.displayManager.sessionPackages = lib.mkForce [
    (pkgs.runCommand "hyprland-sessions-only"
      {
        providedSessions = [ "hyprland" ];
      }
      ''
        mkdir -p $out/share/wayland-sessions
        cp ${pkgs.hyprland}/share/wayland-sessions/hyprland.desktop $out/share/wayland-sessions/
      ''
    )
    config.programs.niri.package
  ];

  # Enable dconf for system-wide configuration storage
  programs.dconf.enable = true;

  # Enable KDE Connect and open required firewall ports (TCP & UDP 1714:1764)
  programs.kdeconnect.enable = true;

  # Enable LocalSend (open firewall port 53317 TCP/UDP for LAN transfers)
  programs.localsend.enable = true;

  # Enable XDG Desktop Portals
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config.common = {
      default = "*";
      # The gnome portal's FileChooser delegates its dialog to Nautilus, which
      # this setup intentionally replaces with Thunar, so browser save prompts
      # fail silently under Hyprland (the niri session already routes
      # FileChooser to gtk via the config programs.niri generates).
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
    };
  };

  # Enable Thunar file manager and XFCE desktop integrations
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  services.gvfs.enable = true; # Mount, trash, and other file system features
  services.tumbler.enable = true; # Thumbnail support for images
  programs.xfconf.enable = true; # Thunar preference savings

  # Enable ly display manager.
  services.displayManager = {
    ly = {
      enable = true;
      # nixpkgs' Ly module reads `tty` for TTYPath but only defaults `x_vt`.
      settings.tty = 1;
    };
  };

  # Delay display manager restart to allow systemd shutdown to cleanly stop the service before it respawns.
  systemd.services.display-manager.serviceConfig = {
    RestartSec = lib.mkForce "3s";
  };

  # Enable Bluetooth.
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # Enable tuned for power profile management (replaces power-profiles-daemon).
  services.tuned.enable = true;
  # Enable Upower for battery/power management.
  services.upower.enable = true;

  # Enable Polkit for privilege management.
  security.polkit.enable = true;

  # Enable Gnome Keyring and libsecret
  services.gnome.gnome-keyring.enable = true;
  environment.systemPackages = with pkgs; [ libsecret ];
  security.pam.services.ly.enableGnomeKeyring = true;

  # Fonts configuration
  fonts = {
    enableDefaultPackages = false;
    packages = with pkgs; [
      nerd-fonts.fira-code
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      noto-fonts-color-emoji
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      twemoji-color-font
      roboto
    ];
    fontconfig = {
      defaultFonts = {
        monospace = [
          "JetBrainsMono Nerd Font"
          "FiraCode Nerd Font"
          "Symbols Nerd Font"
          "Noto Color Emoji"
          "Twitter Color Emoji"
        ];
        sansSerif = [
          "Roboto"
          "Noto Sans"
          "Noto Sans CJK SC"
          "Noto Sans CJK TC"
          "Noto Sans CJK JP"
          "Noto Sans CJK KR"
        ];
        serif = [
          "Noto Serif"
          "Noto Serif CJK SC"
          "Noto Serif CJK TC"
          "Noto Serif CJK JP"
          "Noto Serif CJK KR"
          "Roboto"
        ];
        emoji = [
          "Noto Color Emoji"
          "Twitter Color Emoji"
        ];
      };
    };
  };
}
