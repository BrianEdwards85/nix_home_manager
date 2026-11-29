{ inputs, config, ... }:
let
  hm = config.flake.modules.homeManager;
  nx = config.flake.modules.nixos;
in
{
  # Settings for this server only. Shared settings live in modules/nixos.
  # dmz.free-side.us: a Raspberry Pi 4B on a microSD card that runs Docker and Traefik for the DMZ network. Like print (hosts/print.nix) it takes the shared
  # modules one by one instead of nixos-common, which brings the UEFI bootloader, NetworkManager and the Postgres port.
  flake.modules.nixos.dmz =
    { lib, ... }:
    {
      imports = [
        # Raspberry Pi's own kernel and firmware settings for the 4B
        inputs.nixos-hardware.nixosModules.raspberry-pi-4
        ../../hosts/dmz/hardware-configuration.nix
      ];

      # The Pi boots through U-Boot, which reads extlinux entries (what the generic aarch64 SD image does too)
      boot.loader.grub.enable = false;
      boot.loader.generic-extlinux-compatible.enable = true;
      boot.loader.generic-extlinux-compatible.configurationLimit = 10;

      # DHCP: the UDM keeps the address (and the name dmz.free-side.us points at it). No NetworkManager.
      networking.useDHCP = lib.mkDefault true;
      networking.enableIPv6 = false;

      # HTTP and HTTPS for Traefik. (SSH's port 22 is opened by ssh.nix.)
      networking.firewall.allowedTCPPorts = [
        80
        443
      ];

      # users.nix puts bedwards in this group, which only exists when NetworkManager is on
      users.groups.networkmanager = { };

      # No TPM on a Pi. With the systemd initrd, nixpkgs adds the module tpm-crb to the initrd, and the Pi's vendor kernel does not have it
      # (the same build failure as on print)
      boot.initrd.systemd.tpm2.enable = false;
      systemd.tpm2.enable = false;

      # The microSD card: /tmp is in RAM, and there is compressed swap in RAM
      boot.tmp.useTmpfs = true;
      zramSwap.enable = true;

      # Set once at install. Do NOT change it afterwards.
      system.stateVersion = "26.05";
    };

  # Built on nixos-unstable (flake.lib.mkNixosUnstable), as print is, so the Raspberry Pi board support and the kernel come from one nixpkgs
  flake.nixosConfigurations.dmz = config.flake.lib.mkNixosUnstable {
    name = "dmz";
    modules = with nx; [
      nix
      locale
      ssh
      users
      sops
      packages
      docker
      dmz
    ];
  };

  # bedwards's home-manager profile (the `hms` alias switches to it)
  flake.modules.homeManager.dmz = {
    imports = with hm; [
      common
    ];
    home.username = "bedwards";
  };

  flake.homeConfigurations.dmz = config.flake.lib.mkHome {
    name = "dmz";
    system = "aarch64-linux";
    modules = [ hm.dmz ];
  };
}
