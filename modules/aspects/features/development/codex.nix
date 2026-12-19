{ den, ... }:

let
  systemSettings = {
    analytics.enabled = false;
    feedback.enabled = false;
    check_for_update_on_startup = false;
    model_reasoning_effort = "max";
    plan_mode_reasoning_effort = "max";
    service_tier = "default";
    web_search = "live";

    features = {
      memories = true;
      multi_agent_v2 = true;
    };

    memories = {
      generate_memories = true;
      use_memories = true;
    };

    plugins."github@openai-curated".enabled = true;
  };
in
{
  den.aspects.codex = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [
        pkgs.chatgpt
        pkgs.codex-security
      ];

      environment.etc."codex/config.toml".source =
        (pkgs.formats.toml { }).generate "codex-config.toml"
          systemSettings;
    };

    homeManager.programs.codex = {
      enable = true;
      enableMcpIntegration = true;

      # Merge shared MCP servers while preserving settings managed by Codex
      mutableSettings = true;
    };
  };
}
