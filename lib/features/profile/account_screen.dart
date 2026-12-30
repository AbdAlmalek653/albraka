import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../services/app_state.dart';
import '../../widgets/role_app_bar.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('سجل الدخول لعرض بيانات الحساب.')),
      );
    }

    return Scaffold(
      appBar: const RoleAppBar(title: 'الحساب'),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(
                      Icons.person_outline,
                      size: 38,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Chip(label: Text(user.role.arabicLabel)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _AccountDetail(label: 'رقم الهاتف', value: user.phone),
          _AccountDetail(label: 'البريد الإلكتروني', value: user.email),
        ],
      ),
    );
  }
}

class _AccountDetail extends StatelessWidget {
  final String label;
  final String value;

  const _AccountDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(title: Text(label), subtitle: Text(value)),
    );
  }
}
