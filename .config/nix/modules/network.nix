{
  pkgs,
  hostname,
  ...
}: {
  networking = {
    hostName = hostname;
    networkmanager.enable = true;

    # Happ's TUN is IPv4-only, so IPv6 bypasses the proxy. The upstream IPv6
    # path times out on blocked sites; disable it to keep traffic in the TUN.
    enableIPv6 = false;

    # enableIPv6 only sets the all/default sysctls. NetworkManager re-enables
    # IPv6 per link when it brings an interface up (profiles commonly have
    # ipv6.method = auto), so v6 still bypasses the IPv4-only proxy TUN.
    # Force it off on every NM event, including after reconnects. A rebuild
    # does not re-trigger it for an already-up link; reconnect or reboot once.
    networkmanager.dispatcherScripts = [
      {
        source = pkgs.writeText "disable-ipv6" ''
          #!/bin/sh
          ${pkgs.procps}/bin/sysctl -w "net.ipv6.conf.$1.disable_ipv6=1" >/dev/null 2>&1 || true
        '';
      }
    ];

    firewall = {
      enable = true;
      # 2234: Nicotine+ (Soulseek) listening port, must accept inbound peer
      # connections or transfers fall back to indirect and time out.
      allowedTCPPorts = [22 2234];
      allowedUDPPorts = [];
    };
  };

  services.dbus.packages = [pkgs.networkmanager];

  programs.amnezia-vpn.enable = true;

  environment.systemPackages = with pkgs; [
    dnsutils
    wireguard-tools
  ];
}
