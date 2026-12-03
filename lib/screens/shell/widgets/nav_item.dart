import 'package:flutter/material.dart';

class NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;
  const NavItem(this.label, this.icon, this.activeIcon, this.page);
}
