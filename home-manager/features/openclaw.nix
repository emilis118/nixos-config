# OpenClaw, used from the terminal only, talking to gpt-oss:120b on the lab
# workstation (pccag4556:8080). That port is llama.cpp's `llama-server`
# (its own web UI at /, OpenAI-compatible API at /v1, `--api-key` auth;
# /health is the one unauthenticated endpoint), not Open WebUI or Ollama.
#
# The gateway still runs (systemd user service `openclaw-gateway`) because
# every client goes through it, but it listens on loopback only and has no
# chat channels configured. Use it with `openclaw tui` or
# `openclaw agent --message "..."`.
#
# openclaw.json is generated from `config` below and is read-only (nix mode):
# change it here and rebuild, `openclaw config set` will refuse.
#
# Secrets, both in sops and declared in hosts/work_pc/configuration.nix:
# `openclaw/gateway_token` (see gateway.auth below) and the llama-server API
# key `openclaw/api_key`. The gateway wrapper reads the file at
# startup into the env var below, so the key never lands in the nix store.
#
# The workstation is CERN-internal: unreachable while NordVPN is up.
{
  inputs,
  osConfig,
  ...
}: let
  keyVar = "OPENCLAW_WORKSTATION_API_KEY";
  model = "gpt-oss-120b";
in {
  imports = [inputs.nix-openclaw.homeManagerModules.openclaw];

  programs.openclaw = {
    enable = true;

    environment.${keyVar} = osConfig.sops.secrets."openclaw/api_key".path;

    config = {
      gateway = {
        mode = "local";
        bind = "loopback";
        # Without a fixed token the gateway makes up a new one each start
        # (it can't write it into the read-only config) and the CLI fails
        # with "Missing gateway auth token". Both sides read it from the
        # sops file through the provider below, so it's never in the store.
        auth = {
          mode = "token";
          token = {
            source = "file";
            provider = "gatewaytoken";
            id = "value";
          };
        };
      };

      secrets.providers.gatewaytoken = {
        source = "file";
        path = osConfig.sops.secrets."openclaw/gateway_token".path;
        mode = "singleValue";
      };

      models.providers.workstation = {
        # Sent as `Authorization: Bearer`, which is what llama-server's
        # --api-key checks. Tool calls need llama-server started with --jinja.
        api = "openai-completions";
        # HTTPS with a self-signed cert, trusted by the gateway service below.
        baseUrl = "https://pccag4556.cern.ch:8080/v1";
        apiKey = {
          source = "env";
          provider = "default";
          id = keyVar;
        };
        # id as /v1/models reports it. contextWindow is the server's n_ctx
        # (`/props` -> default_generation_settings.n_ctx); if llama-server is
        # restarted with a bigger -c, raise it here too, or OpenClaw keeps
        # compacting at the old size. Tool calls work (--jinja is on,
        # chat_template_caps.supports_tool_calls).
        models = [
          {
            id = model;
            name = "gpt-oss 120B (workstation)";
            reasoning = true;
            input = ["text"];
            contextWindow = 131072;
            maxTokens = 8192;
          }
        ];
      };

      agents.defaults.model.primary = "workstation/${model}";
    };
  };

  # Upstream's unit has no [Install] section, so nothing starts it and
  # `openclaw tui` finds no gateway. Start it with the user session.
  systemd.user.services.openclaw-gateway.Install.WantedBy = ["default.target"];

  # llama-server on the workstation speaks HTTPS with a self-signed cert. The
  # gateway makes the model calls, so trust that cert there (and only there).
  systemd.user.services.openclaw-gateway.Service.Environment = [
    "NODE_EXTRA_CA_CERTS=${./llama-workstation-cert.pem}"
  ];
}
