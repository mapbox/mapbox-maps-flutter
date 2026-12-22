# mapbox_maps_flutter_lints

> **Experimental.** The rules, the messages and the setup can change in each release.

An analyzer plugin for the Mapbox Maps SDK for Flutter.
The plugin gives a warning when your app uses an API that one of its target platforms does not support.

## Install

The plugin needs Dart 3.12 or later.

Add the plugin to the `analysis_options.yaml` file of your app:

```yaml
plugins:
  mapbox_maps_flutter_lints: ^3.39.0-SNAPSHOT-12-22--06-35.git-086829f
```

Use the same version as your `mapbox_maps_flutter` dependency.
Restart the analysis server of your IDE after you change this file.

To see the warnings on the command line, run `dart analyze`.
`flutter analyze` does not show plugin diagnostics on Flutter 3.49 and earlier.

## Rules

| Rule | Reports |
| --- | --- |
| `unsupported_on_android` | A use of an API that Android does not support. |
| `unsupported_on_ios` | A use of an API that iOS does not support. |
| `unsupported_on_web` | A use of an API that web does not support. |

For a platform in the `planned` set of the annotation, the message says "not yet supported". The `reason` text of the annotation follows the message.

A comparison with a constant is not a use. The plugin gives no warning for a constant, such as an enum value, in a `case` pattern or on one side of `==` or `!=`.

## Platform checks the plugin understands

The plugin gives no warning for a platform when a platform check stops that platform before the use.
The plugin understands these checks:

- `kIsWeb` and `kIsWasm` from `package:flutter/foundation.dart`.
- `Platform.isAndroid` and `Platform.isIOS` from `dart:io`.
- `defaultTargetPlatform == TargetPlatform.x` and `!=`.
  On web, `defaultTargetPlatform` is the operating system of the browser, so this check does not stop web.
- `switch` on `defaultTargetPlatform`, as a statement or an expression.
  A `default` or `_` case gets only the platforms that the cases before it do not take.
- `if (defaultTargetPlatform case TargetPlatform.x)`.
- `!`, `&&`, `||` and parentheses.
- The condition of `if` statements, collection `if`, `?:`, `while` and `for`.
- An `if` before the use that always exits (`return`, `throw`, `break` or `continue`) in one branch.
- `assert(condition)` before the use.
- Closures inside a checked block.
- A `final`, `const` or `late final` variable with an initializer, in the same library.
- A `final` field that each constructor sets in its initializer list, in the same library.
- A top-level or static getter, or a function without parameters, that returns one expression, in the same library.
- `@SupportedOn` on an enclosing declaration.

The plugin does not understand these checks, so the warning stays:

- Variables, getters and functions from a different library.
- Variables that are not `final`.
- Instance getters and methods.
- A `case` with a `when` clause, for the cases after it.
- The body of a `do` loop, because the body runs once before the condition.

## Known limits

- An implicit `super()` call, in a constructor without an initializer list or in a class without a constructor, does not report.
