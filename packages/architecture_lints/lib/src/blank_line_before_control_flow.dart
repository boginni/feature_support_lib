import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class BlankLineBeforeControlFlow extends ArchitectureRule {
  BlankLineBeforeControlFlow()
    : super(
        name: 'blank_line_before_control_flow',
        description:
            'A blank line comes before every if, for, while, do, switch and '
            'try, unless it is the first in its block.',
        problem: "There is no blank line before this '{0}'.",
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

  final BlankLineBeforeControlFlow rule;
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
      final next = statements[i];

      if (_isControlFlow(next) &&
          !context.hasBlankLineBetween(statements[i - 1], next)) {
        rule.reportAtToken(
          next.beginToken,
          arguments: [next.beginToken.lexeme],
        );
      }
    }
  }

  bool _isControlFlow(Statement statement) =>
      statement is IfStatement ||
      statement is ForStatement ||
      statement is WhileStatement ||
      statement is DoStatement ||
      statement is SwitchStatement ||
      statement is TryStatement;
}
