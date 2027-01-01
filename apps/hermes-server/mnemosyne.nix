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
  systemd.user.services.hermes-gateway.Service = {
    ExecStart = lib.mkForce "${hermesAgent}/bin/hermes gateway run";
    Environment = [
      # Sleep/consolidation summaries go through Hermes' auxiliary
      # `compression` slot; 15s (the default) is too tight for that call.
      "MNEMOSYNE_HOST_LLM_TIMEOUT=60"
    ];
  };

  home = {
    # Mnemosyne reads config.yaml first (config.yaml > env vars > defaults), so
    # the declaration of settings has to live in the file, not in the unit env.
    # host_llm_enabled routes sleep-time summarization through the host's
    # auxiliary LLM (registered by the Hermes plugin) instead of falling back
    # to AAAK compression for lack of a remote endpoint or local GGUF.
    # The multilingual embedder matches the existing vector store and must stay
    # pinned here: dropping it falls back to the English-only BAAI/bge-small.
    file.".hermes/mnemosyne/config.yaml".text = ''
      # Managed by nixos-config — apps/hermes-server/mnemosyne.nix
      # This file is a read-only store symlink: edit the Nix module, not
      # `mnemosyne config set`.
      embedding_model: sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2
      llm_enabled: true
      host_llm_enabled: true
    '';

    file.".hermes/plugins/mnemosyne".source =
      "${mnemosyne-hermes}/${python.sitePackages}/mnemosyne_hermes";

    packages = [
      hermesAgent
      mnemosyne
    ];
  };
}
