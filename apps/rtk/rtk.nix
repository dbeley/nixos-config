{
  inputs,
  pkgs,
  ...
}:
let
  llm = inputs.llm-agents.packages.${pkgs.system};

  integrations = pkgs.runCommand "rtk-agent-integrations" { } ''
    export HOME=$TMPDIR XDG_CONFIG_HOME=$TMPDIR/.config
    mkdir -p $HOME/.pi/agent $out
    ${llm.rtk}/bin/rtk init -g --opencode --auto-patch >/dev/null
    ${llm.rtk}/bin/rtk init -g --agent pi --auto-patch >/dev/null
    install -Dm644 $HOME/.config/opencode/plugins/rtk.ts $out/opencode/rtk.ts
    install -Dm644 $HOME/.pi/agent/extensions/rtk.ts $out/pi/rtk.ts
  '';
in
{
  home.packages = [
    llm.rtk
  ];

  home.file = {
    ".config/opencode/plugins/rtk.ts".source = "${integrations}/opencode/rtk.ts";
    ".pi/agent/extensions/rtk.ts".source = "${integrations}/pi/rtk.ts";
  };

  xdg.configFile."rtk/config.toml".text = ''
    [tracking]
    enabled = true
    history_days = 90

    [display]
    colors = true
    emoji = true
    max_width = 120

    [filters]
    ignore_dirs = [
        ".git",
        "node_modules",
        "target",
        "__pycache__",
        ".venv",
        "vendor",
    ]
    ignore_files = [
        "*.lock",
        "*.min.js",
        "*.min.css",
    ]

    [tee]
    enabled = true
    mode = "failures"
    max_files = 20
    max_file_size = 1048576

    [telemetry]
    enabled = false

    [hooks]
    exclude_commands = ["ls", "find"]

    [limits]
    grep_max_results = 200
    grep_per_file = 25
    status_max_files = 15
    status_max_untracked = 10
    passthrough_max_chars = 2000
  '';
}
