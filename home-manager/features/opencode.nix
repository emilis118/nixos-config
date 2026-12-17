# opencode: coding agent that works in the directory you start it from
# (`opencode` in a project), pointed at the same gpt-oss-120b on the lab
# workstation that OpenClaw uses (llama-server, OpenAI-compatible at /v1).
# Qwen4 35B-A3B (the default) and DeepSeek 4.1 Flash are served from the
# same port with the same key, but the workstation runs only one model at a
# time (one launcher per model, all on :8080), so pick in /models whichever
# one is loaded.
#
# The API key is the same sops secret OpenClaw reads, `openclaw/api_key`
# (declared in hosts/work_pc and hosts/work_laptop configuration.nix). opencode substitutes `{file:...}` when
# it loads the config, so the key stays out of the nix store.
#
# Like OpenClaw, unreachable while NordVPN is up.
{
  osConfig,
  pkgs,
  lib,
  ...
}: let
  # Language servers, the same set nixvim runs (features/cli/neovim.nix),
  # minus marksman: opencode uses them to feed diagnostics back to the model
  # after an edit, which is little use for markdown. Keys are opencode's
  # built-in server ids, so these replace its defaults rather than add to them.
  # Store paths, not PATH lookups: nixvim's servers aren't on PATH, and
  # opencode's own downloads (switched off below) mostly don't run on NixOS.
  lspServers = {
    pyright = {
      command = ["${pkgs.pyright}/bin/pyright-langserver" "--stdio"];
      extensions = [".py" ".pyi"];
    };
    nixd = {
      command = [(lib.getExe pkgs.nixd)];
      extensions = [".nix"];
    };
    clangd = {
      command = ["${pkgs.clang-tools}/bin/clangd"];
      extensions = [".c" ".cc" ".cpp" ".cxx" ".h" ".hh" ".hpp" ".hxx"];
    };
    rust = {
      command = [(lib.getExe pkgs.rust-analyzer)];
      extensions = [".rs"];
    };
    lua-ls = {
      command = [(lib.getExe pkgs.lua-language-server)];
      extensions = [".lua"];
    };
  };
in {
  programs.opencode = {
    enable = true;

    # opencode would otherwise download any other built-in server it wants
    # (bash, yaml, ...) on first use; on NixOS those prebuilt binaries mostly
    # fail to start, so stick to the servers above.
    # NODE_EXTRA_CA_CERTS: trust the workstation's self-signed TLS cert (see
    # llama-workstation-cert.pem) for opencode only, not system-wide.
    package = pkgs.symlinkJoin {
      name = "opencode-${pkgs.opencode.version}";
      inherit (pkgs.opencode) meta version;
      paths = [pkgs.opencode];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/opencode \
          --set OPENCODE_DISABLE_LSP_DOWNLOAD true \
          --set NODE_EXTRA_CA_CERTS ${./llama-workstation-cert.pem}
      '';
    };

    settings = {
      lsp = lspServers;

      provider.workstation = {
        npm = "@ai-sdk/openai-compatible";
        name = "Lab workstation (llama.cpp)";
        options = {
          # HTTPS with a self-signed cert (see the wrapper above); plain http
          # on :8080 no longer answers.
          baseURL = "https://pccag4556.cern.ch:8080/v1";
          apiKey = "{file:${osConfig.sops.secrets."openclaw/api_key".path}}";
        };
        models."gpt-oss-120b" = {
          name = "gpt-oss 120B";
          tool_call = true;
          reasoning = true;
          # llama-server's n_ctx (`/props`); keep in step with openclaw.nix
          limit = {
            context = 131072;
            output = 8192;
          };
        };
        models."qwen4-35b-a3b" = {
          name = "Qwen4 35B-A3B";
          tool_call = true;
          # needs the server started with a matching context, e.g.
          # `start-qwen4.ps1 -Ctx 131072` (default is 32768); keep in step
          limit = {
            context = 131072;
            output = 16384;
          };
        };
        # id as the launcher's --alias sets it (llama-server ignores the
        # requested model when it serves only one, so a mismatch is harmless);
        # context must match its -c (`/props` -> n_ctx), keep in step. If it's
        # bigger than n_ctx, opencode doesn't compact in time and the request
        # fails once the window fills.
        models."deepseek-4.1-flash" = {
          name = "DeepSeek 4.1 Flash";
          tool_call = true;
          reasoning = true;
          limit = {
            context = 65536;
            output = 16384;
          };
        };
      };
      model = "workstation/qwen4-35b-a3b";
      # no small_model: only one model is loaded at a time, so titles and
      # summaries fall back to whichever model the session is using

      # nix owns the binary
      autoupdate = false;
      # work code: never upload a session to opencode.ai, even by accident
      share = "disabled";
    };
  };
}
