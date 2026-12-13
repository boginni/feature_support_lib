import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';
import 'source_location.dart';

class AvoidStaticClasses extends ArchitectureRule {
  AvoidStaticClasses()
    : super(
        name: 'avoid_static_classes',
        description:
            'A class can be created: it is never abstract final, nor made of '
            'static members alone.',
        problem: "Nothing can create a '{0}', so it cannot be injected.",
        correction:
            'Give it what its methods receive as fields, or receive it in a '
            'constructor.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addClassDeclaration(this, _Visitor(this, context));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidStaticClasses rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!context.isInLibDir || context.fileName == 'app_dependencies.dart') {
      return;
    }

    final isAbstractFinal =
        node.abstractKeyword != null && node.finalKeyword != null;

    if (isAbstractFinal || _hasOnlyStaticMembers(node)) {
      final name = node.namePart.typeName;

      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }

  bool _hasOnlyStaticMembers(ClassDeclaration node) {
    final isAlone =
        node.extendsClause == null &&
        node.implementsClause == null &&
        node.withClause == null;

    final areStatic = [
      for (final field in node.fieldDeclarations) field.isStatic,
      for (final method in node.methodDeclarations) method.isStatic,
    ];

    return isAlone && areStatic.isNotEmpty && !areStatic.contains(false);
  }
}
