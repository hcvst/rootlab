{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    ../modules/common.nix
    (import ../modules/disko.nix { disk = "/dev/vda"; })
  ];

  # Hostname
  networking.hostName = "adroplet";

  # ZFS requires a unique host ID
  networking.hostId = "a7d90231";

  # Boot loader
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  # Required for ZFS on partitions (not whole disks)
  boot.zfs.devNodes = "/dev/disk/by-partlabel";

  # Network configuration - match any ethernet interface
  systemd.network = {
    enable = true;
    networks."10-main" = {
      matchConfig.Type = "ether";  # Match any ethernet interface
      DHCP = "ipv4";
      ipv6AcceptRAConfig.Token = "prefixstable";
    };
  };

  # Enable serial console for Digital Ocean console access
  boot.kernelParams = [ "console=ttyS0,115200" "console=tty1" ];
  boot.loader.grub.extraConfig = ''
    serial --unit=0 --speed=115200 --word=8 --parity=no --stop=1
    terminal_input serial console
    terminal_output serial console
  '';

  # QEMU guest agent (if running on a VM)
  services.qemuGuest.enable = true;
}
