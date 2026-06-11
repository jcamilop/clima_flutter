Map<String, dynamic> get mockWeatherJson => {
      'location': {
        'name': 'Madrid',
        'country': 'Spain',
      },
      'current': {
        'temp_c': 22.0,
        'feelslike_c': 20.5,
        'condition': {
          'text': 'Sunny',
          'icon': '//cdn.weatherapi.com/weather/64x64/day/113.png',
        },
        'humidity': 45,
        'wind_kph': 12.6,
        'uv': 6.0,
        'vis_km': 10.0,
        'last_updated': '2026-05-27 15:00',
      },
      'forecast': {
        'forecastday': [
          {
            'date': '2026-05-27',
            'day': {
              'maxtemp_c': 28.0,
              'mintemp_c': 15.0,
              'maxwind_kph': 20.0,
              'avghumidity': 50,
              'uv': 7.0,
              'condition': {
                'text': 'Sunny',
                'icon': '//cdn.weatherapi.com/weather/64x64/day/113.png',
              },
            },
            'hour': [
              {
                'time': '2026-05-27 12:00',
                'temp_c': 22.0,
                'wind_kph': 12.0,
                'humidity': 45,
                'condition': {
                  'text': 'Sunny',
                  'icon': '//cdn.weatherapi.com/weather/64x64/day/113.png',
                },
              },
            ],
          },
          {
            'date': '2026-05-28',
            'day': {
              'maxtemp_c': 26.0,
              'mintemp_c': 14.0,
              'maxwind_kph': 18.0,
              'avghumidity': 55,
              'uv': 6.0,
              'condition': {
                'text': 'Partly cloudy',
                'icon': '//cdn.weatherapi.com/weather/64x64/day/116.png',
              },
            },
            'hour': [
              {
                'time': '2026-05-28 00:00',
                'temp_c': 16.0,
                'wind_kph': 10.0,
                'humidity': 60,
                'condition': {
                  'text': 'Clear',
                  'icon': '//cdn.weatherapi.com/weather/64x64/night/113.png',
                },
              },
            ],
          },
        ],
      },
    };

Map<String, dynamic> get mockMinimalWeatherJson => {
      'location': {'name': 'Test', 'country': 'Testland'},
      'current': {
        'temp_c': 15.0,
        'feelslike_c': 13.0,
        'condition': {'text': 'Cloudy', 'icon': '//cdn/116.png'},
        'humidity': 70,
        'wind_kph': 5.0,
        'uv': 2.0,
        'vis_km': 8.0,
        'last_updated': '2026-01-01 00:00',
      },
      'forecast': {'forecastday': []},
    };

Map<String, dynamic> get mockErrorJson => {
      'error': {'message': 'No matching location found.', 'code': 1006},
    };

List<Map<String, dynamic>> get mockSearchResults => [
      {
        'id': 1,
        'name': 'Madrid',
        'region': 'Madrid',
        'country': 'Spain',
        'lat': 40.42,
        'lon': -3.70,
        'url': 'madrid-madrid-spain',
      },
      {
        'id': 2,
        'name': 'Madrid',
        'region': 'Cundinamarca',
        'country': 'Colombia',
        'lat': 4.73,
        'lon': -74.07,
        'url': 'madrid-cundinamarca-colombia',
      },
    ];
