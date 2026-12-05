# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      inputs.umbriel.nixosModules.default
    ];

  # ===========================================================================
  # Base system (stock NixOS settings)
  # ===========================================================================

  # Use the systemd-boot EFI boot loader.

  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
    };
  };

  # this is to allow unfree packages
  nixpkgs.config.allowUnfree = true;

  networking.hostName = "cat"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."alder" = {
    isNormalUser = true;
    description = "alder";
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

  # ===========================================================================
  # Custom configuration (my changes)
  # ===========================================================================

  # --- Nix settings ---------------------------------------------------------
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # --- Desktop: compositor and login screen ---------------------------------
  environment.etc."noctalia-greeter/cafe-at-night_00_3840x2160.png".source =
    ./wallpapers/cafe-at-night_00_3840x2160.png;

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor.size = 24;
      keyboard.layout = "us";
      appearance.wallpaper = {
        path = "/etc/noctalia-greeter/cafe-at-night_00_3840x2160.png";
        fill_mode = "fit";
        blur = 0.15;
        tint = 0.0;
      };
    };
    cursorTheme = {
      package = pkgs.nordzy-cursor-theme;
      name = "Nordzy-catppuccin-mocha-lavender";
    };
  };
  
  # --- Grub theme -----------------------------------------------------------

  boot.loader.grub.theme = "${inputs.tokyo-night-grub}/tokyo-night";

  # --- Programs -------------------------------------------------------------
  programs.fish.enable = true;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
  programs.git.enable = true;
  programs.steam.enable = true;
  programs.umbriel.enable = true;

  # --- Services -------------------------------------------------------------
  services.flatpak.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  # --- Packages -------------------------------------------------------------
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    # Core util
    vim 
    wget
    unzip
    ripgrep
    fd
    flatpak
    efibootmgr

    # Desktop apps
    kitty
    thunar
    vesktop
    obs-studio
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Cursor
    nordzy-cursor-theme

    # Build tools and Neovim treesitter
    gcc
    gnumake
    tree-sitter

    # Rust development
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    lldb
    vscode-extensions.vadimcn.vscode-lldb.adapter
  ];

  fonts.packages = with pkgs; [
    maple-mono.NF
  ];

  # --- Default applications -------------------------------------------------
  xdg.mime.defaultApplications = {
    "inode/directory" = "thunar.desktop";
    "text/html" = "zen-beta.desktop";
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
  };

  # --- Environment variables ------------------------------------------------
  environment.sessionVariables = {
    # cursor
    XCURSOR_THEME = "Nordzy-catppuccin-mocha-lavender";
    XCURSOR_SIZE = "24";

    # rust
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };
}
