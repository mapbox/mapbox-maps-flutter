import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

import 'platform.dart';
import 'platform_guards.dart';
import 'project_platforms.dart';
import 'supported_on.dart';

/// Reports each use of an API that [platform] does not support.
///
/// The rule reports only in a project that targets [platform], and only when
/// no platform check excludes [platform] at the use.
class UnsupportedPlatformRule extends AnalysisRule {
  /// Creates the rule for [platform]. Its name is `unsupported_on_<platform>`.
  ///
  /// The rule reads the target platforms of a package from [projectPlatforms].
  /// Rules that share one resolver share its cache.
  UnsupportedPlatformRule(this.platform, {ProjectPlatforms? projectPlatforms})
    : _projectPlatforms = projectPlatforms ?? ProjectPlatforms(),
      super(
        name: 'unsupported_on_${platform.name}',
        description:
            'Reports each use of a Mapbox Maps SDK API that '
            '${platform.displayName} does not support.',
      );

  // One constant code for each rule, because `// ignore:` comments match
  // diagnostics by code identity.
  static const _android = LintCode(
    'unsupported_on_android',
    "'{0}' is not {1}supported on Android.{2}",
    correctionMessage: _correction,
    severity: DiagnosticSeverity.WARNING,
  );
  static const _ios = LintCode(
    'unsupported_on_ios',
    "'{0}' is not {1}supported on iOS.{2}",
    correctionMessage: _correction,
    severity: DiagnosticSeverity.WARNING,
  );
  static const _web = LintCode(
    'unsupported_on_web',
    "'{0}' is not {1}supported on web.{2}",
    correctionMessage: _correction,
    severity: DiagnosticSeverity.WARNING,
  );

  static const _correction =
      'Try a platform check around the use, or add @SupportedOn to the '
      'enclosing declaration.';

  /// The platform that this rule checks.
  final SdkPlatform platform;

  final ProjectPlatforms _projectPlatforms;

  @override
  LintCode get diagnosticCode => switch (platform) {
    SdkPlatform.android => _android,
    SdkPlatform.ios => _ios,
    SdkPlatform.web => _web,
  };

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final targets = _projectPlatforms.forFile(context.definingUnit.file);
    if (!targets.contains(platform)) return;

    final visitor = _Visitor(this, context);
    registry
      ..addSimpleIdentifier(this, visitor)
      ..addConstructorName(this, visitor)
      ..addBinaryExpression(this, visitor)
      ..addPrefixExpression(this, visitor)
      ..addIndexExpression(this, visitor)
      ..addFunctionExpressionInvocation(this, visitor)
      ..addNamedArgument(this, visitor)
      ..addSuperConstructorInvocation(this, visitor)
      ..addRedirectingConstructorInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, RuleContext context)
    : _guards = PlatformGuards([
        for (final unit in context.allUnits) unit.unit,
      ]);

  final UnsupportedPlatformRule rule;
  final PlatformGuards _guards;

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final operator = node.operator;
    _check(
      node,
      node.element,
      operator.lexeme,
      operator.offset,
      operator.length,
    );
  }

  @override
  void visitConstructorName(ConstructorName node) {
    _check(node, node.element, node.toSource(), node.offset, node.length);
  }

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    // An object call, such as `object()`, calls the `call` method.
    final element = node.element;
    if (element is! MethodElement) return;
    final arguments = node.argumentList;
    _check(node, element, 'call', arguments.offset, arguments.length);
  }

  @override
  void visitIndexExpression(IndexExpression node) {
    final start = node.leftBracket.offset;
    _check(
      node,
      node.element ?? _writeOrReadElement(node),
      '[]',
      start,
      node.rightBracket.end - start,
    );
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    // Only an argument for `this.field` reports, through the field.
    final parameter = node.correspondingParameter;
    if (parameter is! FieldFormalParameterElement) return;
    if (!_setsValue(node.argumentExpression)) return;
    final name = node.name;
    _check(node, parameter.field, name.lexeme, name.offset, name.length);
  }

  /// Whether [value] can give a non-null value on the platform of the rule.
  ///
  /// A `null` argument leaves the field unset. So `isWeb ? null : value`
  /// sets the field only where a platform reaches `value`.
  bool _setsValue(Expression value) => switch (value.unParenthesized) {
    NullLiteral() => false,
    ConditionalExpression(:final thenExpression, :final elseExpression) =>
      _setsValue(thenExpression) || _setsValue(elseExpression),
    final other => _guards.platformsThatReach(other).contains(rule.platform),
  };

  @override
  void visitPrefixExpression(PrefixExpression node) {
    final operator = node.operator;
    // An increment or a decrement reports through its operand.
    if (operator.type.isIncrementOperator) return;
    _check(
      node,
      node.element,
      operator.lexeme,
      operator.offset,
      operator.length,
    );
  }

  @override
  void visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  ) {
    // A named constructor reports through its identifier.
    if (node.constructorName != null) return;
    final keyword = node.thisKeyword;
    _check(node, node.element, 'this', keyword.offset, keyword.length);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    // A constructor name reports for its own identifiers.
    if (node.inDeclarationContext() || node.parent is ConstructorName) return;
    if (node.thisOrAncestorOfType<Comment>() != null) return;
    if (node.thisOrAncestorOfType<Combinator>() != null) return;
    final element = node.element ?? _writeOrReadElement(node);
    // A type name is not a use. In `Foo.member`, `member` reports.
    if (element is InterfaceElement || element is TypeAliasElement) return;
    if (_isComparedConstant(node, element)) return;
    _check(node, element, node.name, node.offset, node.length);
  }

  /// Returns whether [node] is a constant, such as an enum value, that the
  /// code only compares.
  ///
  /// A `case` pattern, a relational pattern and an `==` or `!=` operand
  /// compare with a value that came from somewhere else. They do not use the
  /// API, and a platform check cannot enclose them.
  bool _isComparedConstant(SimpleIdentifier node, Element? element) {
    final variable = element is PropertyAccessorElement
        ? element.variable
        : element;
    if (variable is! VariableElement || !variable.isConst) return false;

    AstNode expression = node;
    while (true) {
      final parent = expression.parent;
      final isPart = switch (parent) {
        PrefixedIdentifier(:final identifier) => identical(
          identifier,
          expression,
        ),
        PropertyAccess(:final propertyName) => identical(
          propertyName,
          expression,
        ),
        DotShorthandPropertyAccess() || ParenthesizedExpression() => true,
        _ => false,
      };
      if (!isPart) break;
      expression = parent!;
    }
    return switch (expression.parent) {
      ConstantPattern() || RelationalPattern() => true,
      BinaryExpression(:final operator) =>
        operator.type == TokenType.EQ_EQ || operator.type == TokenType.BANG_EQ,
      _ => false,
    };
  }

  @override
  void visitSuperConstructorInvocation(SuperConstructorInvocation node) {
    // A named constructor reports through its identifier.
    if (node.constructorName != null) return;
    final keyword = node.superKeyword;
    _check(node, node.element, 'super', keyword.offset, keyword.length);
  }

  /// Returns the element that an assignment, an increment or a decrement
  /// writes, when [node] is its target.
  Element? _writeOrReadElement(Expression node) {
    AstNode target = node;
    final parent = node.parent;
    if (parent is PrefixedIdentifier && identical(parent.identifier, node) ||
        parent is PropertyAccess && identical(parent.propertyName, node)) {
      target = parent!;
    }
    return switch (target.parent) {
      AssignmentExpression(:final leftHandSide) && final assignment
          when identical(leftHandSide, target) =>
        assignment.writeElement ?? assignment.readElement,
      PostfixExpression(:final operand) && final postfix
          when identical(operand, target) =>
        postfix.writeElement ?? postfix.readElement,
      PrefixExpression(:final operand) && final prefix
          when identical(operand, target) =>
        prefix.writeElement ?? prefix.readElement,
      _ => null,
    };
  }

  void _check(
    AstNode node,
    Element? element,
    String name,
    int offset,
    int length,
  ) {
    if (element == null) return;
    final gap = SupportedOnReader.platformGapOf(element);
    if (gap == null || !gap.unsupported.contains(rule.platform)) return;
    if (!_guards.platformsThatReach(node).contains(rule.platform)) return;

    final reason = gap.reason;
    rule.reportAtOffset(
      offset,
      length,
      arguments: [
        name,
        gap.planned.contains(rule.platform) ? 'yet ' : '',
        reason == null ? '' : ' $reason',
      ],
    );
  }
}
