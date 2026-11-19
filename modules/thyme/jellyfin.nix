{ ... }:

{
  services.jellyfin = {
    enable = true;
    dataDir = "/mnt/extdisk/jellyfin/data/";
    cacheDir = "/mnt/extdisk/jellyfin/cache/";
  };
}
