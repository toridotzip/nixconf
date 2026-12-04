{ config, ... }:

{
  age.secrets.syncthing-gui-thyme = {
    file = ../../secrets/syncthing-gui-thyme.age;
    owner = "etcvi";
    mode = "400";
  };

  systemd.services.syncthing.serviceConfig.UMask = "0002";

  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    guiAddress = "0.0.0.0:8384";
    guiPasswordFile = config.age.secrets.syncthing-gui-thyme.path;
    user = "etcvi";
    configDir = "/home/etcvi/syncthing/config";
    dataDir = "/home/etcvi/syncthing/data";
    settings = {
      devices = {
        "Parsley" = { id = "5JQVYOL-TIFMM2A-RABDUVG-QYKVFSF-HR6ZXKN-MWALM3B-AUGAWQG-WQABUAN"; };
        "Chervil" = { id = "3HM3JJW-HMTIBPJ-CVT5QFT-HT3GBTF-YNS3ZR6-27BC7SC-FD7B5W4-3TIQ4Q3"; };
        "Rosemary" = { id = "6ESAEBR-TMM5AGD-HYFDQCM-TJBWIL2-WIAAD4F-OVB2SYP-CZ63RU2-HFMP3QB"; };
      };
      folders = {
        "music" = {
          id = "xgmme-mfyey";
          path = "/mnt/extdisk/music/";
          type = "receiveonly";
          devices = [ "Parsley" ];
          ignorePerms = true;
        };
        "calibre" = {
          id = "jewod-t7g2z";
          path = "/mnt/extdisk/books/";
          type = "receiveonly";
          devices = [ "Parsley" "Chervil" ];
          ignorePerms = true;
        };
        "notes" = {
          id = "9y4fj-nqhtg";
          path = "/mnt/extdisk/notes/";
          type = "receiveonly";
          devices = [ "Parsley" "Chervil" "Rosemary" ];
          ignorePerms = true;
        };
      };
    };
  };
}
