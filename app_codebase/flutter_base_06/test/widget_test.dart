// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use the WidgetTester to find child widgets in the widget
// tree, read text, and verify that widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wf_template/app_init.dart';
import 'package:wf_template/core/navigation/app_drawer_registry.dart';
import 'package:wf_template/core/navigation/app_route_registry.dart';
import 'package:wf_template/modules/module_registry.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    resetAppRouteRegistry();
    resetAppDrawerRegistry();
    registerApplicationModules(appRouteSink, appDrawerSink);
    final router = buildAppGoRouter();

    await tester.pumpWidget(wfRootAppForTesting(router));

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
