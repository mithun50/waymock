class AppConstants {
  // Every map/geo service Waymock uses is free and keyless (OpenStreetMap
  // ecosystem); their usage policies require a descriptive User-Agent
  // identifying the caller.
  static const String userAgent =
      "Waymock (https://github.com/mithun50/waymock; "
      "location simulation tool for app testing)";

  /// Package name identifying this app when fetching raster tiles.
  static const String tileUserAgentPackage = "com.mithun.waymock";

  /// OpenStreetMap raster tiles: free, no API key or account required.
  static const String osmTileUrl = "https://tile.openstreetmap.org/{z}/{x}/{y}.png";

  /// Required attribution for OpenStreetMap tiles; must stay visible on the
  /// map screen.
  static const String osmAttribution = "© OpenStreetMap contributors";

  // ----------------------------------------------------------- the project

  /// Who wrote this, and where it lives. Shown in Settings and used by the
  /// in-app updater.
  static const String developerName = "Mithun Gowda B";
  static const String developerInitials = "MG";
  static const String developerGithub = "https://github.com/mithun50";
  static const String repositoryUrl = "https://github.com/mithun50/waymock";
  static const String issuesUrl = "$repositoryUrl/issues";
  static const String releasesUrl = "$repositoryUrl/releases";

  /// Public, unauthenticated GitHub endpoint for the newest release. Rate
  /// limited to 60 requests an hour per IP, which one check per app start
  /// stays comfortably inside.
  static const String latestReleaseApi =
      "https://api.github.com/repos/mithun50/waymock/releases/latest";

  static const String photonBaseUrl = "https://photon.komoot.io/api/";
  static const String osrmRouteBaseUrl =
      "https://router.project-osrm.org/route/v1/driving/";
}
