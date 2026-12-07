/// A platform that the Mapbox Maps SDK for Flutter runs on.
///
/// The value names match the `MapboxPlatform` enum of the SDK.
enum SdkPlatform {
  android('Android'),
  ios('iOS'),
  web('web');

  const SdkPlatform(this.displayName);

  /// The name shown in diagnostics.
  final String displayName;

  /// All platforms, as a new mutable set.
  static Set<SdkPlatform> get all => values.toSet();

  /// Returns the platform with the given enum value [name], or `null`.
  static SdkPlatform? tryParse(String? name) => values.asNameMap()[name];
}
