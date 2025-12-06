import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationSidebar extends StatelessWidget {
  const NavigationSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildNavItem('Categories and Tags', () {
            context.push('/categories');
          }),
          _buildNavItem('Payment methods', () {
            context.push('/payment-methods');
          }),
          _buildNavItem('Transactions', () {
            context.push('/transactions');
          }),
          _buildNavItem('Group', () {
            context.push('/group');
          }),
          _buildNavItem('Recurrence', () {}),
          _buildNavItem('Import', () {
            context.push('/import');
          }),
          _buildNavItem('Your Dashboard', () {
            context.push('/dashboard');
          }),
        ],
      ),
    );
  }

  Widget _buildNavItem(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
