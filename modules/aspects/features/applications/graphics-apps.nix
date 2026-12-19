{ den, ... }:

{
  den.aspects.graphics-apps = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          gimp
          fontforge-gtk
          graphite
          glaxnimate
          drawio
          upscaler
          upscayl-ncnn
          loupe
          darktable
          digikam
          libheif
          rawtherapee
        ];
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        digikamSystemDefaults = pkgs.writeText "digikam_systemrc" ''
          [System]
          enableAIAutoTools=false
          enableAesthetic=false
          enableAutoTags=false
          enableFaceEngine=false
        '';
      in
      {
        xdg.mimeApps.defaultApplications = lib.genAttrs [
          "image/avif"
          "image/bmp"
          "image/gif"
          "image/heif"
          "image/jpeg"
          "image/jxl"
          "image/png"
          "image/tiff"
          "image/webp"
        ] (_: [ "org.gnome.Loupe.desktop" ]);

        # Seeded once so digiKam starts without its model download prompt
        home.activation.digikamSystemDefaults = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          rc=${lib.escapeShellArg "${config.xdg.configHome}/digikam_systemrc"}
          if [ ! -e "$rc" ]; then
            run install -D -m 600 ${digikamSystemDefaults} "$rc"
          fi
        '';
      };
  };
}
