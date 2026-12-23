import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import 'platform.dart';

/// The platforms that do not support an API.
///
/// [planned] is the subset of [unsupported] that will support the API in a
/// later release.
typedef PlatformGap = ({
  Set<SdkPlatform> unsupported,
  Set<SdkPlatform> planned,
  String? reason,
});

/// The content of a `@SupportedOn` annotation.
typedef PlatformAnnotation = ({
  Set<SdkPlatform> supported,
  Set<SdkPlatform> planned,
  String? reason,
});

/// Reads the `@SupportedOn` annotations of the Mapbox Maps SDK.
abstract final class SupportedOnReader {
  static const _annotationName = 'SupportedOn';
  static const _annotationPackage =
      'package:mapbox_maps_flutter_platform_interface/';

  /// Returns the platform gap that applies to a use of [element].
  ///
  /// The result merges the annotation on the element, on the variable of an
  /// accessor, and on the enclosing type. A platform is supported only when all
  /// of these annotations list it. Returns `null` when all platforms are
  /// supported.
  static PlatformGap? platformGapOf(Element element) {
    final supported = SdkPlatform.all;
    final planned = <SdkPlatform>{};
    String? reason;
    void collect(Element? annotated) {
      if (annotated == null) return;
      for (final annotation in annotated.metadata.annotations) {
        final support = _read(annotation);
        if (support == null) continue;
        supported.retainAll(support.supported);
        planned.addAll(support.planned);
        reason ??= support.reason;
      }
    }

    collect(element);
    if (element is PropertyAccessorElement) collect(element.variable);
    final enclosing = element.enclosingElement;
    if (enclosing is InstanceElement) collect(enclosing);

    final unsupported = SdkPlatform.all.difference(supported);
    if (unsupported.isEmpty) return null;
    return (
      unsupported: unsupported,
      planned: planned.intersection(unsupported),
      reason: reason,
    );
  }

  /// Returns the annotation on [element] itself, or on the variable of an
  /// accessor.
  ///
  /// An annotation on the enclosing type does not count. Returns `null` when
  /// there is no annotation.
  static PlatformAnnotation? ownAnnotationOf(Element element) {
    PlatformAnnotation? result;
    void collect(Element? annotated) {
      if (annotated == null) return;
      for (final annotation in annotated.metadata.annotations) {
        final support = _read(annotation);
        if (support == null) continue;
        final current = result;
        result = current == null
            ? support
            : (
                supported: current.supported.intersection(support.supported),
                planned: current.planned.union(support.planned),
                reason: current.reason ?? support.reason,
              );
      }
    }

    collect(element);
    if (element is PropertyAccessorElement) collect(element.variable);
    return result;
  }

  /// Returns the platforms that the annotations of [node] list as supported.
  ///
  /// Returns all platforms when [node] has no annotation.
  static Set<SdkPlatform> platformsSupportedBy(AnnotatedNode node) {
    final supported = SdkPlatform.all;
    for (final annotation in node.metadata) {
      final element = annotation.elementAnnotation;
      final support = element == null ? null : _read(element);
      if (support != null) supported.retainAll(support.supported);
    }
    return supported;
  }

  static PlatformAnnotation? _read(ElementAnnotation annotation) {
    final constructor = annotation.element;
    if (constructor is! ConstructorElement) return null;
    if (constructor.enclosingElement.name != _annotationName) return null;
    final uri = constructor.library.uri.toString();
    if (!uri.startsWith(_annotationPackage)) return null;

    final value = annotation.computeConstantValue();
    Set<SdkPlatform> platformsIn(String field) => {
      for (final entry in value?.getField(field)?.toSetValue() ?? const {})
        ?SdkPlatform.tryParse(entry.variable?.name),
    };
    return (
      supported: platformsIn('platforms'),
      planned: platformsIn('planned'),
      reason: value?.getField('reason')?.toStringValue(),
    );
  }
}
