{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    cargo # Rust builder
    rustc # Rust Compiler
    nodejs_24 # NoteJS version 24
    python3
    gcc
		docker
			blender
  ];

	virtualisation.docker = {
		enable = true;
		daemon.settings."insecure-registries" = [ "192.168.1.50:30500" ];
	};
}
