{ den, ... }:

{
  den.aspects.gws.homeManager =
    { lib, pkgs, ... }:

    let
      # Config dirs match the repo dev shells, so each org needs one login
      mkGwsProfile =
        {
          name,
          configDir,
          project,
        }:
        pkgs.writeShellApplication {
          inherit name;
          runtimeInputs = [ pkgs.gws ];
          text = ''
            unset GOOGLE_WORKSPACE_CLI_TOKEN GOOGLE_WORKSPACE_CLI_CREDENTIALS_FILE \
              GOOGLE_WORKSPACE_CLI_CLIENT_ID GOOGLE_WORKSPACE_CLI_CLIENT_SECRET
            export GOOGLE_WORKSPACE_CLI_CONFIG_DIR="''${XDG_CONFIG_HOME:-$HOME/.config}/${configDir}"
            export GOOGLE_WORKSPACE_PROJECT_ID=${lib.escapeShellArg project}

            # Prevent gws from falling back to gcloud ADC
            export GOOGLE_APPLICATION_CREDENTIALS="$GOOGLE_WORKSPACE_CLI_CONFIG_DIR/credentials.json"
            exec gws "$@"
          '';
        };

      gwsHappyEnd = mkGwsProfile {
        name = "gws-he";
        configDir = "gws-happyend";
        project = "he-platform-prd";
      };

      gwsAnriku = mkGwsProfile {
        name = "gws-anriku";
        configDir = "gws-anriku";
        project = "anriku-platform-shared";
      };
    in
    {
      home.packages = [
        gwsHappyEnd
        gwsAnriku
      ];
    };
}
