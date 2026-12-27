{ config, pkgs, ... }:
{

imports = [
  ./hardware-configurations.nix # DO NOT REMOVE
  ../../modules/base.nix # DO NOT REMOVE
  ../../modules/lsp.nix # LSP
  ../../modules/builders.nix # Programming builders
	../../modules/misc.nix # Miscalanius
	../../modules/alias.nix # Aliases
	../../modules/gaming.nix # Gaming
];

  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    nvidiaSettings = true;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
  networking.hostName = "vodrech"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Experimental
  nix.settings.experimental-features = ["nix-command" "flakes"];

  time.timeZone = "Europe/Stockholm";
  i18n.defaultLocale = "en_US.UTF-8";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.vodrech = {
    isNormalUser = true;
    description = "Vodrech";
    uid=1000;
			extraGroups = [ "networkmanager" "wheel" "docker"];
    packages = with pkgs; [];
  };

  networking.firewall = {
    enable = true;
    backend = "nftables";
  };

  users.users.sandboxuser = {
    isNormalUser = true;
    uid = 1001; # Identifier
    description = "Sandbox user";  
  };

  networking.nftables.enable = true;
  networking.nftables.ruleset = ''
    table inet sandbox {
      chain input {
        type filter hook forward priority 0;
	policy drop;
	iif lo accept;

      }
      chain output {
        type filter hook output priority 0;
	policy accept;
        meta skuid 1001 drop;
      }
    }
  '';

  #Enable Wayland & Hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
		withUWSM = true;
  };

  security.polkit.enable = true;
  services.dbus.enable = true;


  services.greetd = {
    enable = true;
    settings = {
		  default_session = {
			  command = "uwsm start hyprland-uwsm.desktop";
				user = "vodrech";
			};
			greeter = {
			  command = "bmenu-run";
				user = "vodrech";
			};
    };
  };

  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
		HYPRLAND_CONFIG = "/home/vodrech/.config/hypr/hyprland.lua";
  };

	# Networking
	programs.firejail.enable = true;

  # $ nix search wget
  environment.systemPackages = with pkgs; [
    spotify
    cava # terminal audio visualizer
    mangohud # Gaming stats
		p7zip
  ];

  # Font
	fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.roboto-mono
  ];

  programs.gamemode = {
    enable = true;
  };

	xdg.portal = {
		enable = true;
		extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
		config = {
			common.default = [ "gtk" ];
			hyprland.default = [ "hyprland" "gtk" ];
		};
	};

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "sv_SE.UTF-8";
    LC_IDENTIFICATION = "sv_SE.UTF-8";
    LC_MEASUREMENT = "sv_SE.UTF-8";
    LC_MONETARY = "sv_SE.UTF-8";
    LC_NAME = "sv_SE.UTF-8";
    LC_NUMERIC = "sv_SE.UTF-8";
    LC_PAPER = "sv_SE.UTF-8";
    LC_TELEPHONE = "sv_SE.UTF-8";
    LC_TIME = "sv_SE.UTF-8";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  system.stateVersion = "25.11";

	# Maybe remove in future?
	documentation.doc.enable = false;
}
