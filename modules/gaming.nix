{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
		# Game Launcher (Override for now)
		(lutris.override {
      lutris-unwrapped = lutris-unwrapped.overrideAttrs (old: {
        # gnome-desktop 51 removed RRScreen; fall back instead of crashing
        postPatch = (old.postPatch or "") + ''
          substituteInPlace lutris/util/display.py \
            --replace-fail "except GLib.Error:" "except (GLib.Error, AttributeError):"
        '';
      });
    }) # Game Launcher
		wineWow64Packages.staging
    winetricks # Gaming
    bolt-launcher # Jagex launcer 3rd party
		vesktop # Discord
  ];

	programs.steam = {
	enable = true;
		remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
		dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
		localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
	};
}
