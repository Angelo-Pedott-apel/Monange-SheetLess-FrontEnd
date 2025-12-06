import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../models/group.dart';
import '../../providers/categories_provider.dart';
import '../../providers/payment_methods_provider.dart';
import '../../providers/transactions_provider.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProv = context.watch<GroupProvider>();
    final groups = groupProv.groups;
    final current = groupProv.selectedGroup;

    String avatarText = '?';
    if (auth.user != null) {
      final name = auth.user!.name;
      if (name.isNotEmpty) {
        avatarText = name.trim().split(' ').map((s) => s.isNotEmpty ? s[0] : '').take(2).join();
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: CircleAvatar(child: Text(avatarText)),
        ),

        // Groups dropdown
        if (groups.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: DropdownButton<Group>(
              value: current,
              underline: const SizedBox.shrink(),
              items: groups
                  .map((g) => DropdownMenuItem(
                        value: g,
                        child: Text(g.name),
                      ))
                  .toList(),
              onChanged: (g) {
                if (g == null) return;

                // Read all providers before entering async context
                final groupProv = context.read<GroupProvider>();
                final catProv = context.read<CategoriesProvider>();
                final paymentProv = context.read<PaymentMethodsProvider>();
                final transactionProv = context.read<TransactionsProvider>();

                groupProv.selectGroup(g);

                Future.wait([
                  catProv.loadCategories(g.id),
                  paymentProv.loadMethods(g.id),
                ]).then((_) {
                  transactionProv.loadTransactions();
                }).catchError((e) {});
              },
            ),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}
