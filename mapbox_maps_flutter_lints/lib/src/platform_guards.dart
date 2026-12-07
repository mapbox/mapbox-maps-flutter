import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

import 'platform.dart';
import 'supported_on.dart';

/// The platforms that can reach code when a condition is true or false.
typedef _Outcome = ({Set<SdkPlatform> whenTrue, Set<SdkPlatform> whenFalse});

/// Computes the platforms that can run a node.
///
/// The analysis reads the platform checks that enclose the node: `if`
/// statements and elements, conditional expressions, `&&` and `||`, a
/// preceding `if` that exits, and `switch` on `defaultTargetPlatform`. An
/// enclosing declaration with `@SupportedOn` keeps only the platforms that it
/// lists.
///
/// A condition that the analysis does not understand removes no platform.
class PlatformGuards {
  /// Creates an analysis for the library that consists of [units].
  PlatformGuards(this._units);

  static const _maxVariableDepth = 5;

  final List<CompilationUnit> _units;

  Map<Element, List<Expression>?>? _initializers;

  /// Returns the platforms that can run [node].
  Set<SdkPlatform> platformsThatReach(AstNode node) {
    final reachable = SdkPlatform.all;
    AstNode child = node;
    for (var parent = node.parent; parent != null; parent = parent.parent) {
      switch (parent) {
        case IfStatement(:final thenStatement):
          _narrow(
            reachable,
            _ifOutcome(parent.expression, parent.caseClause),
            child,
            thenStatement,
            parent.elseStatement,
          );
        case IfElement(:final thenElement):
          _narrow(
            reachable,
            _ifOutcome(parent.expression, parent.caseClause),
            child,
            thenElement,
            parent.elseElement,
          );
        case ConditionalExpression(:final condition, :final thenExpression):
          _narrow(
            reachable,
            _evaluate(condition),
            child,
            thenExpression,
            parent.elseExpression,
          );
        case BinaryExpression(:final operator, :final leftOperand)
            when identical(child, parent.rightOperand):
          if (operator.type == TokenType.AMPERSAND_AMPERSAND) {
            reachable.retainAll(_evaluate(leftOperand).whenTrue);
          } else if (operator.type == TokenType.BAR_BAR) {
            reachable.retainAll(_evaluate(leftOperand).whenFalse);
          }
        case WhileStatement(:final condition, :final body)
            when identical(child, body):
          reachable.retainAll(_evaluate(condition).whenTrue);
        case ForStatement(
              forLoopParts: ForParts(:final condition?),
              :final body,
            )
            when identical(child, body):
          reachable.retainAll(_evaluate(condition).whenTrue);
        case Block(:final statements):
          _applyEarlyExits(reachable, statements, child);
        case SwitchMember(parent: final SwitchStatement statement):
          _applyEarlyExits(reachable, parent.statements, child);
          _applySwitchMember(reachable, statement, parent);
        case SwitchExpressionCase(parent: final SwitchExpression expression)
            when identical(child, parent.expression):
          if (_isDefaultTargetPlatform(expression.expression)) {
            final cases = expression.cases;
            final pattern = parent.guardedPattern.pattern;
            _retainTargets(
              reachable,
              _isCatchAll(pattern)
                  ? _remainingTargets([
                      for (final c in cases.take(cases.indexOf(parent)))
                        _definiteTargetsOf(c.guardedPattern),
                    ])
                  : _targetsOf(pattern),
            );
          }
        case AnnotatedNode():
          reachable.retainAll(SupportedOnReader.platformsSupportedBy(parent));
      }
      if (reachable.isEmpty) break;
      child = parent;
    }
    return reachable;
  }

  void _narrow(
    Set<SdkPlatform> reachable,
    _Outcome outcome,
    AstNode child,
    AstNode thenBranch,
    AstNode? elseBranch,
  ) {
    if (identical(child, thenBranch)) {
      reachable.retainAll(outcome.whenTrue);
    } else if (identical(child, elseBranch)) {
      reachable.retainAll(outcome.whenFalse);
    }
  }

  /// Returns the outcome of an `if` condition, with or without a case clause.
  _Outcome _ifOutcome(Expression expression, CaseClause? caseClause) {
    if (caseClause == null) return _evaluate(expression);
    final guarded = caseClause.guardedPattern;
    if (!_isDefaultTargetPlatform(expression)) return _unknown;
    final targets = _targetsOf(guarded.pattern);
    if (targets == null) return _unknown;
    final same = SdkPlatform.all;
    _retainTargets(same, targets);
    final different = SdkPlatform.all
      ..removeWhere((p) => p != SdkPlatform.web && same.contains(p));
    // A `when` clause can fail for a matching value.
    return (
      whenTrue: same,
      whenFalse: guarded.whenClause == null ? different : SdkPlatform.all,
    );
  }

  /// Applies each statement before [child] that stops the platforms that pass
  /// it: an `if` with one branch that always exits, and `assert`.
  void _applyEarlyExits(
    Set<SdkPlatform> reachable,
    List<Statement> statements,
    AstNode child,
  ) {
    for (final statement in statements) {
      if (identical(statement, child)) return;
      switch (statement) {
        case IfStatement(:final thenStatement, :final elseStatement):
          final thenExits = _alwaysExits(thenStatement);
          final elseExits =
              elseStatement != null && _alwaysExits(elseStatement);
          if (thenExits == elseExits) continue;
          final outcome = _ifOutcome(
            statement.expression,
            statement.caseClause,
          );
          reachable.retainAll(thenExits ? outcome.whenFalse : outcome.whenTrue);
        case AssertStatement(:final condition):
          reachable.retainAll(_evaluate(condition).whenTrue);
      }
    }
  }

  bool _alwaysExits(Statement statement) => switch (statement) {
    ReturnStatement() || BreakStatement() || ContinueStatement() => true,
    ExpressionStatement(:final expression) =>
      expression is ThrowExpression || expression is RethrowExpression,
    Block(:final statements) =>
      statements.isNotEmpty && _alwaysExits(statements.last),
    _ => false,
  };

  void _applySwitchMember(
    Set<SdkPlatform> reachable,
    SwitchStatement statement,
    SwitchMember member,
  ) {
    if (!_isDefaultTargetPlatform(statement.expression)) return;
    // Cases without statements share the body of the next case.
    final members = statement.members;
    var first = members.indexOf(member);
    while (first > 0 && members[first - 1].statements.isEmpty) {
      first--;
    }
    final earlier = [
      for (final previous in members.take(first))
        switch (previous) {
          SwitchPatternCase(:final guardedPattern) => _definiteTargetsOf(
            guardedPattern,
          ),
          SwitchCase(:final expression) => _targetOf(expression).toSetOrNull(),
          _ => null,
        },
    ];
    final targets = <String>{};
    for (final label in members.sublist(first, members.indexOf(member) + 1)) {
      final labelTargets = switch (label) {
        SwitchDefault() => _remainingTargets(earlier),
        SwitchPatternCase(:final guardedPattern)
            when _isCatchAll(guardedPattern.pattern) =>
          _remainingTargets(earlier),
        SwitchPatternCase() => _targetsOf(label.guardedPattern.pattern),
        SwitchCase() => _targetOf(label.expression).toSetOrNull(),
      };
      if (labelTargets == null) return;
      targets.addAll(labelTargets);
    }
    _retainTargets(reachable, targets);
  }

  /// Returns the `TargetPlatform` value names that [guarded] takes for sure.
  ///
  /// A `when` clause can fail, so a case with one takes no value for sure.
  Set<String>? _definiteTargetsOf(GuardedPattern guarded) =>
      guarded.whenClause == null ? _targetsOf(guarded.pattern) : null;

  bool _isCatchAll(DartPattern pattern) =>
      pattern is WildcardPattern && pattern.type == null;

  /// Returns the mobile `TargetPlatform` value names that none of the
  /// [earlier] cases take for sure.
  Set<String> _remainingTargets(List<Set<String>?> earlier) =>
      {'android', 'iOS'}
        ..removeAll(earlier.expand((targets) => targets ?? const <String>{}));

  /// Returns the `TargetPlatform` value names that [pattern] matches.
  ///
  /// Returns `null` when the pattern can match other values.
  Set<String>? _targetsOf(DartPattern pattern) => switch (pattern) {
    ConstantPattern(:final expression) => _targetOf(expression).toSetOrNull(),
    ParenthesizedPattern(:final pattern) => _targetsOf(pattern),
    LogicalOrPattern(:final leftOperand, :final rightOperand) => switch ((
      _targetsOf(leftOperand),
      _targetsOf(rightOperand),
    )) {
      (final left?, final right?) => {...left, ...right},
      _ => null,
    },
    _ => null,
  };

  /// Keeps the platforms that can have one of the `TargetPlatform` [targets].
  ///
  /// The web platform stays, because `defaultTargetPlatform` on web is the
  /// operating system of the browser.
  void _retainTargets(Set<SdkPlatform> reachable, Set<String>? targets) {
    if (targets == null) return;
    reachable.retainAll({
      SdkPlatform.web,
      if (targets.contains('android')) SdkPlatform.android,
      if (targets.contains('iOS')) SdkPlatform.ios,
    });
  }

  _Outcome get _unknown =>
      (whenTrue: SdkPlatform.all, whenFalse: SdkPlatform.all);

  _Outcome _evaluate(Expression condition, [int depth = 0]) {
    final unknown = _unknown;
    switch (condition) {
      case ParenthesizedExpression(:final expression):
        return _evaluate(expression, depth);
      case PrefixExpression(:final operator, :final operand)
          when operator.type == TokenType.BANG:
        final inner = _evaluate(operand, depth);
        return (whenTrue: inner.whenFalse, whenFalse: inner.whenTrue);
      case BinaryExpression(:final operator, :final leftOperand):
        final rightOperand = condition.rightOperand;
        switch (operator.type) {
          case TokenType.AMPERSAND_AMPERSAND:
            final left = _evaluate(leftOperand, depth);
            final right = _evaluate(rightOperand, depth);
            return (
              whenTrue: left.whenTrue.intersection(right.whenTrue),
              whenFalse: left.whenFalse.union(right.whenFalse),
            );
          case TokenType.BAR_BAR:
            final left = _evaluate(leftOperand, depth);
            final right = _evaluate(rightOperand, depth);
            return (
              whenTrue: left.whenTrue.union(right.whenTrue),
              whenFalse: left.whenFalse.intersection(right.whenFalse),
            );
          case TokenType.EQ_EQ || TokenType.BANG_EQ:
            final target = _isDefaultTargetPlatform(leftOperand)
                ? _targetOf(rightOperand)
                : _isDefaultTargetPlatform(rightOperand)
                ? _targetOf(leftOperand)
                : null;
            if (target == null) return unknown;
            final same = SdkPlatform.all;
            _retainTargets(same, {target});
            final different = SdkPlatform.all
              ..removeWhere((p) => p != SdkPlatform.web && same.contains(p));
            return operator.type == TokenType.EQ_EQ
                ? (whenTrue: same, whenFalse: different)
                : (whenTrue: different, whenFalse: same);
          default:
            return unknown;
        }
    }

    final element = _referencedElement(condition);
    if (element == null) return unknown;
    final name = element.name;
    if (_isFrom(element, 'package:flutter/')) {
      if (name == 'kIsWeb') {
        return (
          whenTrue: {SdkPlatform.web},
          whenFalse: {SdkPlatform.android, SdkPlatform.ios},
        );
      }
      if (name == 'kIsWasm') {
        return (whenTrue: {SdkPlatform.web}, whenFalse: SdkPlatform.all);
      }
    }
    if (_isFrom(element, 'dart:io') &&
        element.enclosingElement?.name == 'Platform' &&
        name != null &&
        name.startsWith('is')) {
      final platform = switch (name) {
        'isAndroid' => SdkPlatform.android,
        'isIOS' => SdkPlatform.ios,
        _ => null,
      };
      return (
        whenTrue: {?platform},
        whenFalse: SdkPlatform.all..remove(platform),
      );
    }
    if (depth < _maxVariableDepth) {
      final values = _valuesOf(element);
      if (values != null && values.isNotEmpty) {
        // The variable can have any of its values, so keep a platform when
        // one value keeps it.
        final outcomes = [for (final v in values) _evaluate(v, depth + 1)];
        return (
          whenTrue: {for (final o in outcomes) ...o.whenTrue},
          whenFalse: {for (final o in outcomes) ...o.whenFalse},
        );
      }
    }
    return unknown;
  }

  bool _isDefaultTargetPlatform(Expression expression) {
    final element = _referencedElement(expression);
    return element != null &&
        element.name == 'defaultTargetPlatform' &&
        _isFrom(element, 'package:flutter/');
  }

  /// Returns the value name when [expression] is a `TargetPlatform` value.
  String? _targetOf(Expression expression) {
    final element = _referencedElement(expression);
    return element?.enclosingElement?.name == 'TargetPlatform' &&
            _isFrom(element!, 'package:flutter/')
        ? element.name
        : null;
  }

  Element? _referencedElement(Expression expression) => switch (expression) {
    ParenthesizedExpression(:final expression) => _referencedElement(
      expression,
    ),
    SimpleIdentifier(:final element) => element,
    PrefixedIdentifier(:final identifier) => identifier.element,
    PropertyAccess(:final propertyName) => propertyName.element,
    DotShorthandPropertyAccess(:final propertyName) => propertyName.element,
    MethodInvocation(:final methodName, :final argumentList)
        when argumentList.arguments.isEmpty =>
      methodName.element,
    _ => null,
  };

  bool _isFrom(Element element, String uriPrefix) =>
      element.library?.uri.toString().startsWith(uriPrefix) ?? false;

  /// Returns the values of a `final` or `const` variable, or the returned
  /// expression of a getter or function without parameters, of the library.
  ///
  /// Returns `null` when a value is not known.
  List<Expression>? _valuesOf(Element element) {
    final initializers = _initializers ??= _collectInitializers();
    if (initializers[element] case final values?) return values;
    return element is PropertyAccessorElement
        ? initializers[element.variable]
        : null;
  }

  Map<Element, List<Expression>?> _collectInitializers() {
    final collector = _InitializerCollector();
    for (final unit in _units) {
      unit.accept(collector);
    }
    return collector.values;
  }
}

class _InitializerCollector extends RecursiveAstVisitor<void> {
  /// The values of each element. A `null` list marks an unknown value.
  final values = <Element, List<Expression>?>{};

  void _add(Element? element, Expression? value) {
    if (element == null) return;
    if (value == null) {
      values[element] = null;
    } else if (values.containsKey(element)) {
      values[element]?.add(value);
    } else {
      values[element] = [value];
    }
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final initializer = node.initializer;
    if (initializer != null && (node.isFinal || node.isConst)) {
      _add(node.declaredFragment?.element, initializer);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    final redirects = node.initializers.any(
      (i) => i is RedirectingConstructorInvocation,
    );
    if (node.factoryKeyword == null && !redirects) {
      for (final initializer in node.initializers) {
        if (initializer is ConstructorFieldInitializer) {
          final field = initializer.fieldName.element;
          if (field is FieldElement && field.isFinal) {
            _add(field, initializer.expression);
          }
        }
      }
      for (final parameter in node.parameters.parameters) {
        final element = parameter.declaredFragment?.element;
        if (element is FieldFormalParameterElement) _add(element.field, null);
      }
    }
    super.visitConstructorDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.isGetter ||
        (node.functionExpression.parameters?.parameters.isEmpty ?? false)) {
      _add(
        node.declaredFragment?.element,
        _returnedExpression(node.functionExpression.body),
      );
    }
    super.visitFunctionDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    // Only static members, because a subclass can override an instance member.
    if (node.isStatic &&
        (node.isGetter || (node.parameters?.parameters.isEmpty ?? false))) {
      _add(node.declaredFragment?.element, _returnedExpression(node.body));
    }
    super.visitMethodDeclaration(node);
  }

  Expression? _returnedExpression(FunctionBody body) => switch (body) {
    ExpressionFunctionBody(:final expression) => expression,
    BlockFunctionBody(
      block: Block(statements: [ReturnStatement(:final expression)]),
    ) =>
      expression,
    _ => null,
  };
}

extension on String? {
  Set<String>? toSetOrNull() => this == null ? null : {this!};
}
