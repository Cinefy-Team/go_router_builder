// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:source_gen/source_gen.dart';

const String _annotationsUrl = 'package:typed_route_annotations/typed_route_annotations.dart';

const TypeChecker _childRoute = TypeChecker.fromUrl('$_annotationsUrl#ChildRoute');
const TypeChecker _pathId = TypeChecker.fromUrl('$_annotationsUrl#PathId');
const TypeChecker _forwardTo = TypeChecker.fromUrl('$_annotationsUrl#ForwardTo');

/// Whether [element] is annotated with `@ChildRoute`.
bool hasChildRouteAnnotation(Element element) => _childRoute.hasAnnotationOfExact(element);

/// The `@ChildRoute` classes of [library].
Iterable<ClassElement> childRouteClassesOf(LibraryElement library) =>
    library.classes.where(hasChildRouteAnnotation);

/// The `@ChildRoute` classes that directly extend [parent], declared in the
/// same library, with static segments before parameter segments so a fixed
/// path such as `top` is matched before `:id`.
List<ClassElement> childRouteClasses(ClassElement parent) {
  final List<ClassElement> found = childRouteClassesOf(parent.library)
      .where((ClassElement c) => c.supertype?.element == parent)
      .toList();
  final statics = <ClassElement>[];
  final params = <ClassElement>[];
  for (final c in found) {
    (_idField(c) == null ? statics : params).add(c);
  }
  return <ClassElement>[...statics, ...params];
}

FieldElement? _idField(ClassElement cls) {
  final List<FieldElement> ids = cls.fields
      .where((FieldElement f) => !f.isStatic && _pathId.hasAnnotationOfExact(f))
      .toList();
  if (ids.length > 1) {
    throw InvalidGenerationSourceError(
      '${cls.displayName} has ${ids.length} @PathId fields; only one is allowed.',
      element: cls,
    );
  }
  return ids.isEmpty ? null : ids.single;
}

/// The path piece a `@ChildRoute` class contributes: its segment, or
/// `:field` for the `@PathId` field.
String childRoutePath(ClassElement cls) {
  final String? segment = _childRoute
      .firstAnnotationOfExact(cls)!
      .getField('segment')
      ?.toStringValue();
  final FieldElement? id = _idField(cls);
  if (segment != null && id != null) {
    throw InvalidGenerationSourceError(
      '${cls.displayName} has both a segment "$segment" and a @PathId; split it into two classes.',
      element: cls,
    );
  }
  if (segment == null && id == null) {
    throw InvalidGenerationSourceError(
      '@ChildRoute() on ${cls.displayName} needs a segment (@ChildRoute(\'x\')) or a @PathId field.',
      element: cls,
    );
  }
  if (!cls.methods.any(
    (MethodElement m) => m.displayName == 'build' || m.displayName == 'buildPage',
  )) {
    throw InvalidGenerationSourceError(
      '${cls.displayName} must declare its own build() or buildPage(); '
      'it would otherwise show its parent screen.',
      element: cls,
    );
  }
  return segment ?? ':${id!.displayName}';
}

/// Whether [cls] has an `onExit`, declared by itself or inherited.
bool hasInheritedOnExit(ClassElement cls) {
  final MethodElement? m = cls.lookUpMethod(name: 'onExit', library: cls.library);
  return m != null && m.enclosingElement?.displayName != 'GoRouteData';
}

/// The class named by `@ForwardTo` on [cls], if any.
ClassElement? forwardTargetOf(ClassElement cls) {
  final obj = _forwardTo.firstAnnotationOfExact(cls);
  if (obj == null) {
    return null;
  }
  final Element? target = obj.getField('target')?.toTypeValue()?.element;
  if (target is! ClassElement) {
    throw InvalidGenerationSourceError(
      '@ForwardTo on ${cls.displayName} needs a route class.',
      element: cls,
    );
  }
  if (target.supertype?.element != cls) {
    throw InvalidGenerationSourceError(
      '@ForwardTo(${target.displayName}) on ${cls.displayName}: the target must be a direct child '
      '(extend ${cls.displayName}).',
      element: cls,
    );
  }
  if (target.unnamedConstructor?.formalParameters.any((p) => p.isRequired) ?? true) {
    throw InvalidGenerationSourceError(
      '@ForwardTo target ${target.displayName} cannot need required arguments.',
      element: cls,
    );
  }
  return target;
}

const TypeChecker _tabShell = TypeChecker.fromUrl('$_annotationsUrl#TypedTabShell');
const TypeChecker _inShell = TypeChecker.fromUrl('$_annotationsUrl#InShell');

/// Checks for `@TypedTabShell` annotations, which the generator reads together
/// with the go_router ones.
const TypeChecker tabShellChecker = _tabShell;

const TypeChecker _typedGoRoute = TypeChecker.fromUrl(
  'package:go_router/src/route_data.dart#TypedGoRoute',
);

/// The class named by `@InShell` on [cls], or null when it has none.
ClassElement? inShellOf(ClassElement cls) {
  final obj = _inShell.firstAnnotationOfExact(cls);
  if (obj == null) {
    return null;
  }
  final Element? target = obj.getField('shell')?.toTypeValue()?.element;
  if (target is! ClassElement || !_tabShell.hasAnnotationOfExact(target)) {
    throw InvalidGenerationSourceError(
      '@InShell on ${cls.displayName} must name a @TypedTabShell class.',
      element: cls,
    );
  }
  return target;
}

/// The classes of [library] marked with `@InShell`, in declaration order.
Iterable<ClassElement> inShellClassesOf(LibraryElement library) =>
    library.classes.where(_inShell.hasAnnotationOfExact);

/// The tab classes that the `@TypedTabShell` class [shell] lists, in order.
///
/// Each one must be a `@TypedGoRoute` class marked with `@InShell(shell)`; the
/// tab is declared in any library, so this is checked from both sides.
List<ClassElement> tabsOf(ClassElement shell) {
  final List<DartObject>? listed = _tabShell
      .firstAnnotationOfExact(shell)
      ?.getField('tabs')
      ?.toListValue();
  final tabs = <ClassElement>[];
  for (final DartObject? entry in listed ?? const <DartObject>[]) {
    final Element? tab = entry?.toTypeValue()?.element;
    if (tab is! ClassElement) {
      throw InvalidGenerationSourceError(
        '@TypedTabShell on ${shell.displayName} lists something that is not a route class.',
        element: shell,
      );
    }
    if (!_typedGoRoute.hasAnnotationOfExact(tab)) {
      throw InvalidGenerationSourceError(
        'Tab ${tab.displayName} of ${shell.displayName} needs a @TypedGoRoute on its class.',
        element: shell,
      );
    }
    if (inShellOf(tab) != shell) {
      throw InvalidGenerationSourceError(
        'Tab ${tab.displayName} of ${shell.displayName} must be marked @InShell(${shell.displayName}).',
        element: shell,
      );
    }
    tabs.add(tab);
  }
  if (tabs.isEmpty) {
    throw InvalidGenerationSourceError(
      '@TypedTabShell on ${shell.displayName} has no tab: list the route classes in tabs.',
      element: shell,
    );
  }
  return tabs;
}
