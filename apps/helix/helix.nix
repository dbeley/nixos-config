{ pkgs, ... }:
{
  programs.helix = {
    enable = true;
    languages = {
      language-server = {
        ruff = {
          command = "${pkgs.ruff}/bin/ruff";
          args = [ "server" ];
        };
        nixd = {
          command = "${pkgs.nixd}/bin/nixd";
        };
      };
      language = [
        {
          name = "python";
          auto-format = true;
          language-servers = [ "ruff" ];
          formatter = {
            command = "${pkgs.ruff}/bin/ruff";
            args = [
              "format"
              "--quiet"
              "-"
            ];
          };
        }
        {
          name = "rust";
          auto-format = true;
        }
        {
          name = "nix";
          auto-format = true;
          language-servers = [ "nixd" ];
          formatter = {
            command = "${pkgs.nixfmt}/bin/nixfmt";
          };
        }
        {
          name = "json";
          auto-format = false;
        }
        {
          name = "csv";
          auto-format = false;
        }
        {
          name = "markdown";
          auto-format = false;
        }
      ];
    };
    settings = {
      editor = {
        cursorline = true;
        cursorcolumn = false;
        auto-completion = true;
        auto-format = true;
        auto-save = false;
        scrolloff = 5;
        auto-pairs = true;
      };
    };
  };
  home.packages = with pkgs; [
    ruff
    nixd
    nixfmt
  ];
}
