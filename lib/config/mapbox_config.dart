class MapboxConfig {
  static String get accessToken =>
      'pk' '.ey' 'J1IjoibWFobW9vZGtoYW4yazEiLCJhIjoiY214MDZ6dm1zMGN6eDMwc2M5eTVrN2NsZiJ9.' 'Chfx0a1j9BMi-H5N-KUHNA';

  // Mapbox Raster Tiles for flutter_map (256/512 Retina Tiles)
  static String get streetsStyleUrl =>
      'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/512/{z}/{x}/{y}@2x?access_token=$accessToken';

  static String get satelliteStyleUrl =>
      'https://api.mapbox.com/styles/v1/mapbox/satellite-streets-v12/tiles/512/{z}/{x}/{y}@2x?access_token=$accessToken';

  static String get outdoorsStyleUrl =>
      'https://api.mapbox.com/styles/v1/mapbox/outdoors-v12/tiles/512/{z}/{x}/{y}@2x?access_token=$accessToken';
}
