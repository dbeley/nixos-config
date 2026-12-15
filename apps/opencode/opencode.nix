{
  inputs,
  pkgs,
  ...
}:
let
  llm = inputs.llm-agents.packages.${pkgs.system};
in
{
  home.packages = [
    llm.opencode2
  ];
  xdg.configFile = {
    "opencode/opencode.json" = {
      force = true;
      text = builtins.toJSON {
        "$schema" = "https://opencode.ai/config.json";
        share = "disabled";

        permissions = [
          {
            action = "*";
            resource = "*";
            effect = "allow";
          }
        ];

        model = "opencode-go/deepseek-v4.1-flash";

        tool_output = {
          max_lines = 1200;
          max_bytes = 40960;
        };

        compaction = {
          auto = true;
          keep.tokens = 16000;
        };

        mcp.servers.nixos = {
          type = "local";
          command = [ "${pkgs.mcp-nixos}/bin/mcp-nixos" ];
        };

        command = {
          last30days = {
            description = "Research any topic across Reddit, X, YouTube, TikTok, HN, Polymarket, GitHub, and the web";
            template = "Run the last30days skill to research this topic across all available sources: {{input}}";
          };
        };
      };
    };
    "opencode/cli.json" = {
      force = true;
      text = builtins.toJSON {
        "$schema" = "https://opencode.ai/v2/cli.json";
        theme.name = "system";
        diffs.wrap = "word";
        session = {
          sidebar = "auto";
          scrollbar = false;
          thinking = "hide";
        };
        animations = true;
        attention = {
          enabled = true;
          notifications = true;
          sound = false;
        };
      };
    };
  };
}
