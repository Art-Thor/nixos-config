# Apple Silicon support: Asahi kernel, m1n1/U-Boot, firmware, speakers, GPU.
{ inputs, ... }:
{
  imports = [ inputs.apple-silicon.nixosModules.apple-silicon-support ];

  hardware.asahi.enable = true;
  # Wi-Fi/Bluetooth firmware is unpacked from the ESP at boot (default), so no
  # proprietary blobs have to live in this repository.
  hardware.asahi.extractPeripheralFirmware = true;

  hardware.graphics.enable = true;

  # External monitor over USB-C (DisplayPort alt mode), ported from the Arch
  # fairydust-dp build: device tree wires the second display controller
  # (dcpext1) to "USB-C Right" (hpm2 / atcphy2), and the tipd driver reports
  # monitor hotplug to it. Only the RIGHT port carries video.
  # The kernel is then built locally (no binary cache): over an hour. When
  # nixos-apple-silicon bumps the kernel, check the patch still applies.
  boot.kernelPatches = [
    {
      name = "usb-c-right-displayport";
      patch = ../patches/usb-c-right-displayport.patch;
    }
  ];
}
