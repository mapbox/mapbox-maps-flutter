import 'package:meta/meta.dart';
import 'package:meta/meta_meta.dart';

/// A platform that the Mapbox Maps SDK for Flutter runs on.
@experimental
enum MapboxPlatform {
  /// Android.
  android,

  /// iOS.
  ios,

  /// Web.
  web,
}

/// Marks an API that only some platforms support.
///
/// The `mapbox_maps_flutter_lints` analyzer plugin reports each use of an
/// annotated API in a project that targets a platform that is not in
/// [platforms]. A use is not reported when a platform check (for example
/// `if (!kIsWeb)`) excludes the platform, or when the enclosing declaration
/// has an annotation that does not list the platform.
///
/// An API without the annotation is supported on all platforms. An annotation
/// on a class applies to all members of the class. When a member also has an
/// annotation, the member is supported on the platforms that both list.
///
/// An annotation applies only to the declaration that has it. It does not
/// apply to subtypes of an annotated type or to overrides of an annotated
/// member.
@experimental
@Target({
  TargetKind.classType,
  TargetKind.constructor,
  TargetKind.enumValue,
  TargetKind.extensionType,
  TargetKind.field,
  TargetKind.function,
  TargetKind.getter,
  TargetKind.method,
  TargetKind.mixinType,
  TargetKind.setter,
  TargetKind.topLevelVariable,
})
final class SupportedOn {
  /// Creates an annotation for an API that only [platforms] support.
  const SupportedOn(this.platforms, {this.planned = const {}, this.reason});

  /// The platforms that support the API.
  final Set<MapboxPlatform> platforms;

  /// The platforms that do not support the API now, but will in a later
  /// release. The diagnostic for these platforms says "not yet supported".
  final Set<MapboxPlatform> planned;

  /// An optional explanation or alternative, shown in the diagnostic.
  final String? reason;
}
