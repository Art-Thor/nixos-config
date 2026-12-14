# Saved Wi-Fi networks, restored from the old Arch install.
# Passwords are not in the Nix store: they come from a root-only file,
# /etc/nixos/secrets/wifi.env, with lines like  KV173_PSK='...'
{ ... }:
let
  wpaNetwork = { id, uuid, ssid, pskVar }: {
    connection = {
      inherit id uuid;
      type = "wifi";
      autoconnect = true;
    };
    wifi = {
      mode = "infrastructure";
      inherit ssid;
    };
    wifi-security = {
      auth-alg = "open";
      key-mgmt = "wpa-psk";
      psk = "$" + pskVar;
    };
    ipv4.method = "auto";
    ipv6 = {
      addr-gen-mode = "default";
      method = "auto";
    };
  };
in
{
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ "/etc/nixos/secrets/wifi.env" ];
    profiles = {
      Kv173 = wpaNetwork {
        id = "Kv173";
        uuid = "1bfd89c6-7084-41c1-823b-b1202d8d3754";
        ssid = "Kv173";
        pskVar = "KV173_PSK";
      };
      iPhone12 = wpaNetwork {
        id = "iPhone (12)";
        uuid = "2cf0df52-9efd-46ac-9277-98b73c316502";
        ssid = "iPhone (12)";
        pskVar = "IPHONE12_PSK";
      };
    };
  };
}
