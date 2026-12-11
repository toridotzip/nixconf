{ pkgs, ... }:
let
  mkTheLoungePackage = { pname, version, hash }:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname version;

      src = pkgs.fetchurl {
        url = "https://registry.npmjs.org/${pname}/-/${pname}-${version}.tgz";
        inherit hash;
      };

      installPhase = ''
        runHook preInstall
        mkdir -p $out/lib/node_modules/${pname}
        cp -r . $out/lib/node_modules/${pname}/
        runHook postInstall
      '';
    };
in
{
  services.thelounge = {
    enable = true;
    extraConfig = {
      prefetch = true;
      prefetchMaxImageSize = "20480";
      leaveMessage = "bye :)";
      fileUpload = {
        enable = true;
        maxFileSize = 51200;
        baseUrl = "https://bark.rye.onl";
      };
    };
    plugins = map mkTheLoungePackage [
      {
        pname = "thelounge-theme-chord";
        version = "1.2.1";
        hash = "sha256-uwfqi/zqSbQ19DPC402B3uRQ1XgEBwZp15jSy9z4EXA=";
      }
      {
        pname = "thelounge-theme-lurker";
        version = "1.0.15";
        hash = "sha256-a222/Z6N6meoRchMgphlNi587Dh6qtu2HS1IYQqk19E=";
      }
    ];
  };
}
