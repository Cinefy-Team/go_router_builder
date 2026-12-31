// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:build/build.dart';
import 'package:collection/collection.dart';
import 'package:source_gen/source_gen.dart';
import 'package:source_helper/source_helper.dart';

import 'duplicate_path_severity.dart';
import 'inherited_routes.dart';
import 'route_config.dart';

const String _routeDataUrl = 'package:go_router/src/route_data.dart';

const Map<String, String> _annotations = <String, String>{
  'TypedGoRoute': 'GoRouteData',
  'TypedRelativeGoRoute': 'RelativeGoRouteData',
  'TypedShellRoute': 'ShellRouteData',
  'TypedStatefulShellBranch': 'StatefulShellBranchData',
  'TypedStatefulShellRoute': 'StatefulShellRouteData',
};

/// A [Generator] for classes annotated with a typed go route annotation.
class GoRouterGenerator extends Generator {
  /// Creates a new instance of [GoRouterGenerator].
  const GoRouterGenerator({this.duplicatePathSeverity = DuplicatePathSeverity.warning});

  /// How sibling routes that resolve to the same URL pattern are reported.
  final DuplicatePathSeverity duplicatePathSeverity;

  TypeChecker get _typeChecker => TypeChecker.any(<TypeChecker>[
    ..._annotations.keys.map(
      (String annotation) => TypeChecker.fromUrl('$_routeDataUrl#$annotation'),
    ),
    tabShellChecker,
  ]);

  @override
  FutureOr<String> generate(LibraryReader library, BuildStep buildStep) async {
    final values = <String>{};
    final getters = <String>{};

    generateForAnnotation(library, values, getters);

    if (values.isEmpty) {
      return '';
    }

    return <String>[
      '''
List<RouteBase> get \$appRoutes => [
${getters.map((String e) => "$e,").join('\n')}
    ];
''',
      ...values,
    ].join('\n\n');
  }

  /// Generates code for the `library` based on annotation.
  ///
  /// This public method is for testing purposes and should not be called
  /// directly.
  void generateForAnnotation(LibraryReader library, Set<String> values, Set<String> getters) {
    // Every annotation in the library contributes a top-level route to the
    // generated `$appRoutes`, so they all have to be built before their paths
    // can be compared against each other.
    final configs = <RouteBaseConfig>[];
    for (final AnnotatedElement annotatedElement in library.annotatedWith(_typeChecker)) {
      configs.add(
        _configForAnnotatedElement(annotatedElement.element, annotatedElement.annotation),
      );
    }

    _moveTabsIntoShells(library.element, configs);
    reportDuplicateRoutePaths(configs, duplicatePathSeverity);
    _checkChildRoutesHaveParents(library.element, configs);

    for (final config in configs) {
      final InfoIterable generatedValue = config.generateMembers();
      getters.add(generatedValue.routeGetterName);
      values.addAll(generatedValue.members);
    }
  }

  /// Moves every `@InShell` route under the `@TypedTabShell` it names, one
  /// branch each, in declaration order. The shell keeps its own position.
  void _moveTabsIntoShells(LibraryElement library, List<RouteBaseConfig> configs) {
    final shells = <Element, StatefulShellRouteConfig>{
      for (final RouteBaseConfig c in configs)
        if (c is StatefulShellRouteConfig) c.routeDataClass: c,
    };
    final tabbed = <Element>{};
    for (final ClassElement cls in inShellClassesOf(library)) {
      final ClassElement shellClass = inShellOf(cls)!;
      if (hasChildRouteAnnotation(cls)) {
        throw InvalidGenerationSourceError(
          '${cls.displayName} is both @InShell and @ChildRoute; a tab must be a root route.',
          element: cls,
        );
      }
      final RouteBaseConfig? route = configs.firstWhereOrNull(
        (RouteBaseConfig c) => c is GoRouteConfig && c.routeDataClass == cls,
      );
      if (route == null) {
        throw InvalidGenerationSourceError(
          '@InShell on ${cls.displayName} needs a @TypedGoRoute on the same class.',
          element: cls,
        );
      }
      addTabToShell(shells[shellClass]!, route);
      tabbed.add(cls);
    }
    for (final MapEntry<Element, StatefulShellRouteConfig> shell in shells.entries) {
      if (shell.value.children.isEmpty && _isTabShell(shell.key)) {
        throw InvalidGenerationSourceError(
          '@TypedTabShell on ${shell.key.displayName} has no tab: mark route classes with '
          '@InShell(${shell.key.displayName}).',
          element: shell.key,
        );
      }
    }
    configs.removeWhere((RouteBaseConfig c) => tabbed.contains(c.routeDataClass));
  }

  bool _isTabShell(Element e) => tabShellChecker.hasAnnotationOfExact(e);

  /// Every `@ChildRoute` class must be reached from a `@TypedGoRoute` in the
  /// same library through `extends`; otherwise it would silently get no route.
  void _checkChildRoutesHaveParents(LibraryElement library, List<RouteBaseConfig> configs) {
    final reached = <Element>{};
    void walk(RouteBaseConfig c) {
      reached.add(c.routeDataClass);
      c.children.forEach(walk);
    }

    configs.forEach(walk);
    for (final ClassElement c in childRouteClassesOf(library)) {
      if (!reached.contains(c)) {
        throw InvalidGenerationSourceError(
          '@ChildRoute class ${c.displayName} must extend, in the same library, a class annotated with '
          '@TypedGoRoute or another @ChildRoute (it extends "${c.supertype?.element.displayName}").',
          element: c,
        );
      }
    }
  }

  RouteBaseConfig _tabShellConfig(Element element) {
    final shellChecker = TypeChecker.fromUrl('$_routeDataUrl#StatefulShellRouteData');
    if (element is! ClassElement ||
        !element.allSupertypes.any((InterfaceType t) => shellChecker.isExactlyType(t))) {
      throw InvalidGenerationSourceError(
        'The @TypedTabShell annotation can only be applied to classes that extend `StatefulShellRouteData`.',
        element: element,
      );
    }
    return tabShellConfig(element);
  }

  RouteBaseConfig _configForAnnotatedElement(Element element, ConstantReader annotation) {
    final String typedAnnotation = annotation.objectValue.type!.toStringNonNullable();
    final String type = typedAnnotation.substring(0, typedAnnotation.indexOf('<'));
    if (type == 'TypedTabShell') {
      return _tabShellConfig(element);
    }
    final String routeData = _annotations[type]!;
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        'The @$type annotation can only be applied to classes.',
        element: element,
      );
    }

    final dataChecker = TypeChecker.fromUrl('$_routeDataUrl#$routeData');
    if (!element.allSupertypes.any((InterfaceType element) => dataChecker.isExactlyType(element))) {
      throw InvalidGenerationSourceError(
        'The @$type annotation can only be applied to classes that '
        'extend or implement `$routeData`.',
        element: element,
      );
    }

    return RouteBaseConfig.fromAnnotation(annotation, element);
  }
}
