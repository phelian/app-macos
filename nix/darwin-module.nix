{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.immurok;
  pamModule = "${cfg.package}/lib/pam/pam_immurok.so";
in {
  options.programs.immurok = {
    enable = lib.mkEnableOption "the immurok menu bar app, imk CLI and PAM module";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix {};
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix {}";
      description = "The immurok package to install.";
    };

    sudoAuth = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to add pam_immurok to {file}`/etc/pam.d/sudo_local`,
        ahead of any other module nix-darwin puts there.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    security.pam.services.sudo_local.text = lib.mkIf cfg.sudoAuth (lib.mkBefore "auth sufficient ${pamModule}");

    system.activationScripts.postActivation.text = ''
      echo >&2 "installing immurok..."
      mkdir -p /usr/local/bin /usr/local/lib/pam
      install -m 755 ${cfg.package}/bin/imk /usr/local/bin/imk
      install -m 444 ${pamModule} /usr/local/lib/pam/pam_immurok.so
      if ! ${pkgs.diffutils}/bin/cmp --silent ${cfg.package}/Applications/immurok.app/Contents/MacOS/immurok /Applications/immurok.app/Contents/MacOS/immurok; then
        rm -rf /Applications/immurok.app
        cp -R ${cfg.package}/Applications/immurok.app /Applications/immurok.app
      fi
    '';
  };
}
