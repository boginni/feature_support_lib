import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class RecordsInRecordsFolder extends ArchitectureRule {
  RecordsInRecordsFolder()
    : super(
        name: 'records_in_records_folder',
        description:
            'A class ending in Record is in a records folder, and nothing '
            'else is.',
        problem: "'{0}' {1}.",
        correction: 'Move it.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addClassDeclaration(this, _Visitor(this, context));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final RecordsInRecordsFolder rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!context.isInLibDir) {
      return;
    }

    final name = node.namePart.typeName;
    final isRecord = name.lexeme.endsWith('Record');
    final isInRecords = context.path.contains(RegExp(r'/records/[^/]+$'));

    if (isRecord && !isInRecords) {
      rule.reportAtToken(
        name,
        arguments: [name.lexeme, 'is a record outside a records folder'],
      );
    }

    if (!isRecord && isInRecords) {
      rule.reportAtToken(
        name,
        arguments: [name.lexeme, 'is in a records folder and is no record'],
      );
    }
  }
}
