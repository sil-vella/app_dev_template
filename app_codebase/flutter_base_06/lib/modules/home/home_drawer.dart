import 'package:flutter/material.dart';

import '../../core/navigation/contracts/register_drawer_contract.dart';

void registerHomeDrawer(AppDrawerSink drawer) {
  drawer.addDestinations(const [
    AppDrawerDestination(
      path: '/',
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      appBarTitle: 'WF Template',
    ),
  ]);
}
