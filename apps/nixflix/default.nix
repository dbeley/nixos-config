{
  config,
  domain,
  inputs,
  lib,
  pkgs,
  user,
  ...
}:
let
  inherit (config.sops) secrets;
in
{
  imports = [ inputs.nixflix.nixosModules.default ];
  fileSystems."/mnt/nfs" = {
    device = "omv.home:/";
    fsType = "nfs";
    options = [
      "_netdev"
      "nofail"
      "hard"
      "timeo=60"
      "retrans=3"
    ];
  };

  nixflix = {
    enable = true;
    mediaDir = "/mnt/nfs/WDC14_2/Nixflix";
    stateDir = "/data/.state";
    downloadsDir = "/mnt/nfs/WDC14_2/Downloads/Nixflix";
    mediaUsers = [ user ];
    theme = {
      enable = true;
      name = "aquamarine";
    };
    globals.libraryOwner = {
      inherit user;
      group = "media";
    };
    globals.uids = {
      qbittorrent = 274;
      sonarr = 274;
      radarr = 274;
      lidarr = 274;
    };
    serviceDependencies = [ "mnt-nfs.mount" ];

    nginx = {
      enable = true;
      domain = "${domain}";
      forceSSL = true;
      enableACME = true;
      addHostsEntries = true;
    };

    sonarr = {
      enable = true;
      config = {
        apiKey._secret = secrets."sonarr_api_key".path;
        hostConfig.password._secret = secrets."sonarr_password".path;
        mediaManagement = {
          setPermissionsLinux = true;
          chmodFolder = "775";
          chownGroup = "media";
          importExtraFiles = true;
          extraFileExtensions = "srt,ass,ssa,sub,vtt";
        };
      };
    };

    radarr = {
      enable = true;
      config = {
        apiKey._secret = secrets."radarr_api_key".path;
        hostConfig.password._secret = secrets."radarr_password".path;
        mediaManagement = {
          setPermissionsLinux = true;
          chmodFolder = "775";
          chownGroup = "media";
          importExtraFiles = true;
          extraFileExtensions = "srt,ass,ssa,sub,vtt";
        };
      };
    };

    lidarr = {
      enable = true;
      config = {
        apiKey._secret = secrets."lidarr_api_key".path;
        hostConfig.password._secret = secrets."lidarr_password".path;
      };
    };

    prowlarr = {
      enable = true;
      config = {
        apiKey._secret = secrets."prowlarr_api_key".path;
        hostConfig.password._secret = secrets."prowlarr_password".path;
        indexers = [
          {
            name = "RuTracker.org";
            tags = [ "flaresolverr" ];
            username._secret = secrets."rutracker_username".path;
            password._secret = secrets."rutracker_password".path;
          }
          {
            name = "The Pirate Bay";
          }
          {
            name = "1337x";
            tags = [ "flaresolverr" ];
          }
          # {
          #   name = "EZTV";
          # }
          {
            name = "LimeTorrents";
          }
          {
            name = "YTS";
          }
        ];
      };
    };

    jellyfin = {
      enable = true;
      apiKey._secret = secrets."jellyfin_api_key".path;
      users.admin = {
        mutable = false;
        policy.isAdministrator = true;
        password._secret = secrets."jellyfin_admin_password".path;
      };
      plugins = {
        "Subtitle Extract" = {
          enable = true;
          config.ExtractionDuringLibraryScan = true;
        };
        Trakt = {
          enable = true;
        };
        Simkl = {
          enable = true;
        };
        Webhook = {
          enable = true;
        };
      };
      libraries = {
        Movies = {
          enableRealtimeMonitor = true;
          enableTrickplayImageExtraction = false;
          extractTrickplayImagesDuringLibraryScan = false;
        };
        Shows = {
          enableRealtimeMonitor = true;
          enableTrickplayImageExtraction = false;
          extractTrickplayImagesDuringLibraryScan = false;
        };
        Music = {
          enableTrickplayImageExtraction = false;
          extractTrickplayImagesDuringLibraryScan = false;
        };
      };
    };

    navidrome = {
      enable = true;
      users = {
        admin = {
          userName = "admin";
          password._secret = secrets."navidrome_password".path;
          isAdmin = true;
        };
      };
      environmentFile = secrets."navidrome_env".path;
      plugins.lyrics.enable = true;
      settings = {
        MusicFolder = "/mnt/nfs/WDC14/Musique/";
        LastFM.Enabled = true;
        DefaultLanguage = "fr";
        DefaultReportRealPath = true;
      };
    };

    slskd = {
      enable = true;
      username._secret = secrets."slskd_username".path;
      password._secret = secrets."slskd_password".path;
      apiKey._secret = secrets."slskd_api_key".path;
      openFirewall = true;
      settings = {
        soulseek = {
          username._secret = secrets."slskd_soulseek_username".path;
          password._secret = secrets."slskd_soulseek_password".path;
        };
        shares.directories = [ "/mnt/nfs/WDC14/Musique" ];
        directories = {
          downloads = "/mnt/nfs/WDC14/Soulseek";
          incomplete = "/mnt/nfs/WDC14/Soulseek/incomplete";
        };
      };
    };

    torrentClients.qbittorrent = {
      enable = true;
      password._secret = secrets."qbittorrent_password".path;
      serverConfig.Preferences.WebUI = {
        Username = "admin";
        Password_PBKDF2 = "@ByteArray(VuvMO6udxeXWsDTCJiL4pw==:r5rg6+RmXxEsgUuFleFaxYQB2iUFL3QlFLa2/UBYu8aJ8xDYrLA5iD220MZp+713FgaTZybTCrc392rpoaCT0w==)";
      };
      serverConfig.BitTorrent.Session = {
        QueueingSystemEnabled = true;
        MaxActiveDownloads = 10;
        MaxActiveUploads = 40;
        MaxActiveTorrents = 50;
        IgnoreSlowTorrentsForQueueing = true;
        SlowTorrentsDownloadRate = 10;
        SlowTorrentsUploadRate = 10;
        SlowTorrentsInactivityTimer = 10;
      };
    };

    seerr = {
      enable = true;
      apiKey._secret = secrets."seerr_api_key".path;
      settings.network.trustProxy = true;
    };

    maintainerr = {
      enable = true;
    };

    recyclarr = {
      enable = true;
    };
    flaresolverr.enable = true;

    vpn = {
      enable = true;
      wgConfFile = secrets."mullvad_wg".path;
    };

    pinchflat = {
      enable = false;
      secretsFile = secrets."pinchflat_env".path;
    };
  };

  services.nginx.virtualHosts."bazarr.${domain}" = lib.mkIf config.nixflix.nginx.enable {
    inherit (config.nixflix.nginx) forceSSL;
    useACMEHost = if config.nixflix.nginx.enableACME then config.nixflix.nginx.domain else null;
    locations."/" = {
      proxyPass = "http://127.0.0.1:6767";
      recommendedProxySettings = true;
      proxyWebsockets = true;
      extraConfig = ''
        proxy_redirect off;
      '';
    };
  };

  networking.hosts =
    lib.mkIf (config.nixflix.reverseProxy.enable && config.nixflix.reverseProxy.addHostsEntries)
      {
        "127.0.0.1" = [ "bazarr.${domain}" ];
      };

  services.bazarr = {
    enable = true;
    dataDir = "${config.nixflix.stateDir}/bazarr";
    user = "bazarr";
    group = "media";

    settings = {
      analytics.enabled = false;
      general = {
        ip = "127.0.0.1";
        port = 6767;
        use_sonarr = true;
        use_radarr = true;
        use_jellyfin = true;
        # Always acquire external subtitles instead of treating embedded
        # (possibly PGS-only) tracks as sufficient.
        use_embedded_subs = false;
        use_scenename = true;
        utf8_encode = true;
        enabled_providers = [
          "opensubtitlescom"
          "subdl"
          "subf2m"
          "subsource"
          "yifysubtitles"
        ];
      };
      sonarr = {
        ip = "127.0.0.1";
        port = 8989;
        base_url = "/";
        apikey._secret = secrets."sonarr_api_key".path;
      };
      radarr = {
        ip = "127.0.0.1";
        port = 7878;
        base_url = "/";
        apikey._secret = secrets."radarr_api_key".path;
      };
      jellyfin = {
        url = "http://127.0.0.1:8096";
        apikey._secret = secrets."jellyfin_api_key".path;
        update_movie_library = true;
        update_series_library = true;
        refresh_method = "immediate";
      };
      opensubtitlescom = {
        username = "dbeley";
        password._secret = secrets."opensubtitles_password".path;
        use_hash = true;
      };
      subf2m = {
        user_agent = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
      };
      subdl = {
        api_key._secret = secrets."subdl_api_key".path;
      };
      subsource = {
        apikey._secret = secrets."subsource_api_key".path;
      };
      subsync = {
        use_subsync = true;
        use_subsync_threshold = true;
        subsync_threshold = 90;
        use_subsync_movie_threshold = true;
        subsync_movie_threshold = 85;
        auto_use_original_language = true;
        no_fix_framerate = false;
        max_offset_seconds = 120;
      };
    };
  };

  users = {
    # qbittorrent/sonarr/radarr/lidarr deliberately share uid 274, so the
    # duplicate-uid check has to be relaxed.
    enforceIdUniqueness = false;
    # nixflix's qbittorrent module tries to set this uid from
    # nixflix.globals.uids, but writes `mkForce { ... } // optionalAttrs ...`
    # (the uid ends up outside the mkForce and is dropped), so set it here too.
    users.qbittorrent = lib.mkForce {
      group = "media";
      isSystemUser = true;
      uid = 274;
    };
    groups.media = lib.mkForce {
      gid = config.nixflix.globals.gids.media;
      members = [ user ];
    };
  };

  systemd = {
    services = {
      nixflix-setup-dirs.script = lib.mkForce ''
        ${pkgs.systemd}/bin/systemd-tmpfiles --create --prefix=/data --prefix=/var
      '';

      # vpn-confinement hides /run/nscd, but nscd is restarted when
      # resolv.conf changes during boot, removing the directory while
      # qbittorrent's mount namespace is being set up. The '-' prefix makes
      # systemd ignore the path if it is temporarily missing.
      qbittorrent.serviceConfig.InaccessiblePaths = lib.mkForce [
        "-/run/nscd"
        "-/run/resolvconf"
      ];

      jellyfin.serviceConfig.UMask = "0002";

      bazarr = {
        after = [ "mnt-nfs.mount" ];
        requires = [ "mnt-nfs.mount" ];
        serviceConfig.UMask = "0002";
      };

      # slskd downloads must be writable by the human user (uid 1000)
      slskd.serviceConfig.UMask = "0000";

      wg.serviceConfig = {
        Restart = "on-failure";
        RestartSec = 30;
      };
    };
  };

  sops.secrets =
    lib.genAttrs
      [
        "sonarr_api_key"
        "sonarr_password"
        "radarr_api_key"
        "radarr_password"
        "lidarr_api_key"
        "lidarr_password"
        "prowlarr_api_key"
        "prowlarr_password"
        "jellyfin_api_key"
        "jellyfin_admin_password"
        "seerr_api_key"
        "qbittorrent_password"
        "rutracker_username"
        "rutracker_password"
        "mullvad_wg"
        "opensubtitles_password"
        "opensubtitles_api_key"
        "subdl_api_key"
        "subsource_api_key"
        "navidrome_password"
        "navidrome_env"
        "slskd_username"
        "slskd_password"
        "slskd_api_key"
        "slskd_soulseek_username"
        "slskd_soulseek_password"
        "pinchflat_env"
      ]
      (_: {
        sopsFile = ../../secrets/nixflix.yaml;
      });

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
