# opencode: coding agent that works in the directory you start it from
# (`opencode` in a project), pointed at the same gpt-oss-120b on the lab
# workstation that OpenClaw uses (llama-server, OpenAI-compatible at /v1).
#
# The API key is the same sops secret OpenClaw reads, `openclaw/api_key`
# (hosts/work_pc/configuration.nix). opencode substitutes `{file:...}` when
# it loads the config, so the key stays out of the nix store.
#
# Like OpenClaw, unreachable while NordVPN is up.
{osConfig, ...}: {
  programs.opencode = {
    enable = true;
    settings = {
      provider.workstation = {
        npm = "@ai-sdk/openai-compatible";
        name = "Lab workstation (llama.cpp)";
        options = {
          baseURL = "http://pccag4556.cern.ch:8080/v1";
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
      };
      model = "workstation/gpt-oss-120b";
      small_model = "workstation/gpt-oss-120b";

      # nix owns the binary
      autoupdate = false;
      # work code: never upload a session to opencode.ai, even by accident
      share = "disabled";
    };
  };
}
