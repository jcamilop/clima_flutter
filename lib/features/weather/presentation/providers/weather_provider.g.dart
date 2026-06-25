// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$httpClientHash() => r'dfe3f72a5e29202f2884341067f3d1c1e87b7ad0';

/// See also [httpClient].
@ProviderFor(httpClient)
final httpClientProvider = AutoDisposeProvider<Client>.internal(
  httpClient,
  name: r'httpClientProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$httpClientHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HttpClientRef = AutoDisposeProviderRef<Client>;
String _$weatherRemoteDatasourceHash() =>
    r'9ad5a2fcdfc296fd0f1906cbd81fa83e12a5453b';

/// See also [weatherRemoteDatasource].
@ProviderFor(weatherRemoteDatasource)
final weatherRemoteDatasourceProvider =
    AutoDisposeProvider<WeatherRemoteDatasource>.internal(
      weatherRemoteDatasource,
      name: r'weatherRemoteDatasourceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$weatherRemoteDatasourceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WeatherRemoteDatasourceRef =
    AutoDisposeProviderRef<WeatherRemoteDatasource>;
String _$weatherRepositoryHash() => r'b1da882f9730336704f863781b952ab025c5d625';

/// See also [weatherRepository].
@ProviderFor(weatherRepository)
final weatherRepositoryProvider =
    AutoDisposeProvider<WeatherRepository>.internal(
      weatherRepository,
      name: r'weatherRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$weatherRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WeatherRepositoryRef = AutoDisposeProviderRef<WeatherRepository>;
String _$getWeatherHash() => r'efa4c8b09079c301a7b00789e37a6efa4c08763c';

/// See also [getWeather].
@ProviderFor(getWeather)
final getWeatherProvider = AutoDisposeProvider<GetWeather>.internal(
  getWeather,
  name: r'getWeatherProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getWeatherHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetWeatherRef = AutoDisposeProviderRef<GetWeather>;
String _$weatherHash() => r'92b6979762660417345c3d6994962ee090f60c14';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [weather].
@ProviderFor(weather)
const weatherProvider = WeatherFamily();

/// See also [weather].
class WeatherFamily extends Family<AsyncValue<Weather>> {
  /// See also [weather].
  const WeatherFamily();

  /// See also [weather].
  WeatherProvider call(String city) {
    return WeatherProvider(city);
  }

  @override
  WeatherProvider getProviderOverride(covariant WeatherProvider provider) {
    return call(provider.city);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'weatherProvider';
}

/// See also [weather].
class WeatherProvider extends AutoDisposeFutureProvider<Weather> {
  /// See also [weather].
  WeatherProvider(String city)
    : this._internal(
        (ref) => weather(ref as WeatherRef, city),
        from: weatherProvider,
        name: r'weatherProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$weatherHash,
        dependencies: WeatherFamily._dependencies,
        allTransitiveDependencies: WeatherFamily._allTransitiveDependencies,
        city: city,
      );

  WeatherProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.city,
  }) : super.internal();

  final String city;

  @override
  Override overrideWith(
    FutureOr<Weather> Function(WeatherRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: WeatherProvider._internal(
        (ref) => create(ref as WeatherRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        city: city,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Weather> createElement() {
    return _WeatherProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is WeatherProvider && other.city == city;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, city.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin WeatherRef on AutoDisposeFutureProviderRef<Weather> {
  /// The parameter `city` of this provider.
  String get city;
}

class _WeatherProviderElement extends AutoDisposeFutureProviderElement<Weather>
    with WeatherRef {
  _WeatherProviderElement(super.provider);

  @override
  String get city => (origin as WeatherProvider).city;
}

String _$weatherMessageHash() => r'76f7967eef94215ffa871734b7a32028c54c3950';

/// See also [weatherMessage].
@ProviderFor(weatherMessage)
final weatherMessageProvider =
    AutoDisposeFutureProvider<WeatherMessage>.internal(
      weatherMessage,
      name: r'weatherMessageProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$weatherMessageHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WeatherMessageRef = AutoDisposeFutureProviderRef<WeatherMessage>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
