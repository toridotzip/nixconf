{ ... }:

{
  services.paperless = {
    enable = true;
    dataDir = "/var/lib/paperless";
    mediaDir = "/mnt/extdisk/documents/media/";
    consumptionDir = "/mnt/extdisk/documents/consume/";
    consumptionDirIsPublic = true;
    address = "0.0.0.0";
    port = 28981;
    settings = {
      PAPERLESS_ADMIN_USER = "etcvi";
      PAPERLESS_OCR_LANGUAGE = "deu+eng";
      PAPERLESS_OCR_SKIP_ARCHIVE_FILE = "with_text";
    };
  };
}
