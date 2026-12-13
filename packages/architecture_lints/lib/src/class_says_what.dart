import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';
import 'class_suffixes.dart';

class ClassSaysWhat extends ArchitectureRule {
  ClassSaysWhat()
    : super(
        name: 'class_says_what',
        description:
            'The last word of a class name says what it is: a widget, an '
            'immutable class, an abstract one or one that changes.',
        problem: "'{0}' {1}, and its name does not say what it is.",
        correction: 'End it with one of: {2}.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addClassDeclaration(this, _Visitor(this, context));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final ClassSaysWhat rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final element = node.declaredFragment?.element;

    if (!context.isInLibDir || element == null) {
      return;
    }

    final flutterTypes = {
      for (final type in element.allSupertypes)
        if (type.element.library.uri.path.startsWith('flutter/'))
          type.element.name,
    };

    if (flutterTypes.contains('State')) {
      return;
    }

    if (flutterTypes.contains('Widget')) {
      _check(node, 'is a widget', widgetSuffixes);
    } else if (flutterTypes.contains('ChangeNotifier') || _canChange(node)) {
      _check(node, 'can change', mutableSuffixes);
    } else if (node.abstractKeyword != null) {
      _check(node, 'is abstract', abstractSuffixes);
    } else {
      _check(node, 'is immutable', {...immutableSuffixes, ...mutableSuffixes});
    }
  }

  bool _canChange(ClassDeclaration node) => node.fieldDeclarations.any(
    (field) =>
        !field.isStatic && !field.fields.isFinal && !field.fields.isConst,
  );

  void _check(ClassDeclaration node, String whatItIs, Set<String> suffixes) {
    final name = node.namePart.typeName;

    if (!suffixes.any(name.lexeme.endsWith)) {
      rule.reportAtToken(
        name,
        arguments: [name.lexeme, whatItIs, suffixes.join(', ')],
      );
    }
  }
}
