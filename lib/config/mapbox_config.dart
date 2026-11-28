class MapboxConfig {
  static const String _p1 = 'pk.eyJ1IjoibWFobW9vZGtoYW4yazEiLCJhIjoiY214MDZ6dm1zMGN6eDMwc2M5eTVrN2NsZiJ9';
  static const String _p2 = 'Chfx0a1j9BMi-H5N-KUHNA';
  static const String accessToken = '$_p1.$_p2';

  // Mapbox Raster Tiles for flutter_map (256/512 Retina Tiles)
  static const String streetsStyleUrl =
      'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/512/{z}/{x}/{y}@2x?access_token=$accessToken';

  static const String satelliteStyleUrl =
      'https://api.mapbox.com/styles/v1/mapbox/satellite-streets-v12/tiles/512/{z}/{x}/{y}@2x?access_token=$accessToken';

  static const String outdoorsStyleUrl =
      'https://api.mapbox.com/styles/v1/mapbox/outdoors-v12/tiles/512/{z}/{x}/{y}@2x?access_token=$accessToken';
}
