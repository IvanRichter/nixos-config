{ den, ... }:

let
  systemSettings = {
    cli.auto_update = false;
    models.default_reasoning_effort = "xhigh";

    # The same skills are linked into ~/.grok/skills
    compat.claude.skills = false;
  };
in
{
  den.aspects.grok = {
    nixos = { pkgs, ... }: {
      environment.etc."grok/managed_config.toml".source =
        (pkgs.formats.toml { }).generate "grok-managed-config.toml"
          systemSettings;
    };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.packages = [ pkgs.grok-build ];

        home.file.".grok/managed_config.toml".source =
          (pkgs.formats.toml { }).generate "grok-mcp-config.toml"
            {
              mcp_servers = lib.mapAttrs (
                name: server:
                lib.hm.mcp.transformMcpServer {
                  inherit server;
                  exclude = [ "type" ];
                  extraTransforms = [ (lib.hm.mcp.wrapEnvFilesCommand { inherit pkgs name; }) ];
                }
              ) config.programs.mcp.servers;
            };
      };
  };
}
