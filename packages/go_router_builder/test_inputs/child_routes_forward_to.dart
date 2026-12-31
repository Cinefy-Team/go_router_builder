// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $PreferencesRoute {}

mixin $PreferencesFormatsRoute {}

mixin $PreferencesGenresRoute {}

@TypedGoRoute<PreferencesRoute>(path: '/preferences')
@ForwardTo(PreferencesFormatsRoute)
class PreferencesRoute extends GoRouteData with $PreferencesRoute {
  const PreferencesRoute();
}

@ChildRoute('formats')
class PreferencesFormatsRoute extends PreferencesRoute with $PreferencesFormatsRoute {
  const PreferencesFormatsRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute('genres')
class PreferencesGenresRoute extends PreferencesRoute with $PreferencesGenresRoute {
  const PreferencesGenresRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}
