{
  config,
  lib,
  pkgs,
  ...
}:
let
  servicePath = lib.concatStringsSep ":" [
    "${toString config.home.profileDirectory}/bin"
    "/run/current-system/sw/bin"
  ];

  browserExecutable = "${pkgs.chromium}/bin/chromium";
in
{
  home.packages = [
    pkgs.agent-browser
    pkgs.docker
    pkgs.nodejs
    pkgs.ripgrep
    pkgs.chromium
  ];

  systemd.user.services.hermes-gateway = {
    Unit = {
      Description = "Hermes Agent Gateway";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Install.WantedBy = [ "default.target" ];
    Service = {
      Environment = [
        "HERMES_HOME=%h/.hermes"
        "PATH=${servicePath}"
        "AGENT_BROWSER_EXECUTABLE_PATH=${browserExecutable}"
      ];
      EnvironmentFile = config.sops.secrets."hermes_webui_env".path;
      WorkingDirectory = "%h/.hermes";
      ExecStart = "${pkgs.hermes-agent}/bin/hermes gateway run";
      Restart = "always";
      RestartSec = 5;
      TimeoutStopSec = 210;
    };
  };

  sops.secrets."hermes_webui_env" = {
    sopsFile = ../../secrets/agents.yaml;
  };
}
