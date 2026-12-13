import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'words_without_noun.dart';

class PrivateMethodSaysWhat extends ArchitectureRule {
  PrivateMethodSaysWhat()
    : super(
        name: 'private_method_says_what',
        description: 'The name of a private method has at least two words.',
        problem: "'{0}' does not say what it acts on.",
        correction:
            "Add it: '_saveSettings' for '_save', '_noteLabel' for '_label'. "
            'A public method can be one word, as what it is called on says it '
            '(presets.save).',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addMethodDeclaration(this, _Visitor(this, context));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final PrivateMethodSaysWhat rule;
  final RuleContext context;

  static final _secondWord = RegExp('[A-Z]');

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final name = node.name.lexeme;
    final isPrivateMethod =
        name.startsWith('_') && !node.isGetter && !node.isSetter;

    if (context.isInLibDir &&
        isPrivateMethod &&
        !_secondWord.hasMatch(name) &&
        !wordsFineAlone.contains(name.substring(1))) {
      rule.reportAtToken(node.name, arguments: [name]);
    }
  }
}
