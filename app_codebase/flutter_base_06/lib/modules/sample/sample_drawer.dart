import 'package:flutter/material.dart';

import '../../core/navigation/contracts/register_drawer_contract.dart';

void registerSampleDrawer(AppDrawerSink drawer) {
  drawer.addDestinations(const [
    AppDrawerDestination(
      path: '/sample',
      label: 'Sample',
      icon: Icons.widgets_outlined,
      selectedIcon: Icons.widgets,
      appBarTitle: 'Sample module',
    ),
  ]);
}
