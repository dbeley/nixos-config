{
  lib,
  inputs,
  pkgs,
  ...
}:
let
  python = pkgs.python3;

  mnemosyne = python.pkgs.buildPythonPackage {
    pname = "mnemosyne-memory";
    version =
      let
        m = builtins.match ".*__version__ = \"([^\"]+)\".*" (
          builtins.readFile "${inputs.mnemosyne}/mnemosyne/__init__.py"
        );
      in
      if m == null then
        throw "cannot extract mnemosyne-memory version from mnemosyne input"
      else
        builtins.head m;
    src = inputs.mnemosyne;
    pyproject = true;

    build-system = with python.pkgs; [
      setuptools
      wheel
    ];

    dependencies = with python.pkgs; [
      pyyaml
      fastembed
      sqlite-vec
    ];

    doCheck = false;
  };

  mnemosyne-hermes = python.pkgs.buildPythonPackage {
    pname = "mnemosyne-hermes";
    version =
      let
        m = builtins.match ".*name = \"mnemosyne-hermes\"\nversion = \"([^\"]+)\".*" (
          builtins.readFile "${inputs.mnemosyne}/integrations/hermes/pyproject.toml"
        );
      in
      if m == null then
        throw "cannot extract mnemosyne-hermes version from mnemosyne input"
      else
        builtins.head m;
    src = inputs.mnemosyne;
    pyproject = true;

    postUnpack = ''
      sourceRoot="$sourceRoot/integrations/hermes"
    '';

    build-system = with python.pkgs; [
      setuptools
    ];

    dependencies = [
      mnemosyne
    ];

    doCheck = false;
  };

  hermesAgent = pkgs.hermes-agent.withPythonPackages (_: [
    mnemosyne
    mnemosyne-hermes
  ]);
in
{
  systemd.user.services.hermes-gateway.Service.ExecStart =
    lib.mkForce "${hermesAgent}/bin/hermes gateway run";

  home.file.".hermes/plugins/mnemosyne" = {
    source = "${mnemosyne-hermes}/${python.sitePackages}/mnemosyne_hermes";
  };

  home.packages = [
    hermesAgent
    mnemosyne
  ];
}
