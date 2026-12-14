# Partitions of this machine. The LUKS UUID is chosen in advance and applied by
# install-nixos.sh (cryptsetup luksFormat --uuid), so the system built before
# the install is exactly the one that gets installed.
{ lib, ... }:
let
  btrfsOptions = subvol: [
    "subvol=${subvol}"
    "compress=zstd:1"
    "noatime"
  ];
in
{
  boot.initrd.luks.devices.root.device = "/dev/disk/by-uuid/4fc9a904-93ac-4f87-90c0-de4d471bf4b3";

  fileSystems."/" = {
    device = "/dev/mapper/root";
    fsType = "btrfs";
    options = btrfsOptions "@";
  };

  fileSystems."/home" = {
    device = "/dev/mapper/root";
    fsType = "btrfs";
    options = btrfsOptions "@home";
  };

  fileSystems."/nix" = {
    device = "/dev/mapper/root";
    fsType = "btrfs";
    options = btrfsOptions "@nix";
  };

  fileSystems."/var/log" = {
    device = "/dev/mapper/root";
    fsType = "btrfs";
    options = btrfsOptions "@log";
    neededForBoot = true;
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/6821-1397";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
}
