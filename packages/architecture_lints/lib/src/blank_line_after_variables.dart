import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class BlankLineAfterVariables extends ArchitectureRule {
  BlankLineAfterVariables()
    : super(
        name: 'blank_line_after_variables',
        description:
            'A blank line follows a local variable, unless another variable '
            'comes next.',
        problem: 'There is no blank line between this and the variable above.',
        correction: 'Add one.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addBlock(this, visitor);
    registry.addSwitchCase(this, visitor);
    registry.addSwitchPatternCase(this, visitor);
    registry.addSwitchDefault(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final BlankLineAfterVariables rule;
  final RuleContext context;

  @override
  void visitBlock(Block node) => _check(node.statements);

  @override
  void visitSwitchCase(SwitchCase node) => _check(node.statements);

  @override
  void visitSwitchPatternCase(SwitchPatternCase node) =>
      _check(node.statements);

  @override
  void visitSwitchDefault(SwitchDefault node) => _check(node.statements);

  void _check(List<Statement> statements) {
    if (!context.isInLibDir) {
      return;
    }

    for (var i = 1; i < statements.length; i++) {
      final previous = statements[i - 1];
      final next = statements[i];

      if (_isVariable(previous) &&
          !_isVariable(next) &&
          !context.hasBlankLineBetween(previous, next)) {
        rule.reportAtToken(next.beginToken);
      }
    }
  }

  bool _isVariable(Statement statement) =>
      statement is VariableDeclarationStatement ||
      statement is PatternVariableDeclarationStatement;
}
