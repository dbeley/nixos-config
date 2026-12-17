{
  config,
  lib,
  user,
  domain,
  ...
}:
{
  users.users.${user}.linger = true;

  networking.firewall.allowedTCPPorts = lib.mkForce (
    [
      80
      443
    ]
    ++ config.services.openssh.ports
  );

  services.nginx = {
    enable = true;
    virtualHosts."hermes.${domain}" = {
      useACMEHost = domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:9120";
        proxyWebsockets = true;
        recommendedProxySettings = true;
      };
    };
  };
}
