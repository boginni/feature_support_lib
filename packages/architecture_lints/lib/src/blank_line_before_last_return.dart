import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class BlankLineBeforeLastReturn extends ArchitectureRule {
  BlankLineBeforeLastReturn()
    : super(
        name: 'blank_line_before_last_return',
        description:
            'A blank line comes before the return that ends a method or a '
            'closure, unless it is all there is.',
        problem: 'There is no blank line before this last return.',
        correction: 'Add one.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addBlockFunctionBody(this, _Visitor(this, context));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final BlankLineBeforeLastReturn rule;
  final RuleContext context;

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    final statements = node.block.statements;

    if (!context.isInLibDir ||
        statements.length < 2 ||
        statements.last is! ReturnStatement) {
      return;
    }

    final previous = statements[statements.length - 2];

    if (!context.hasBlankLineBetween(previous, statements.last)) {
      rule.reportAtToken(statements.last.beginToken);
    }
  }
}
