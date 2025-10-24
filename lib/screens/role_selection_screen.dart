import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Role')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 24),
            const Text(
              'Who are you?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Choose your role to continue'),
            const SizedBox(height: 24),
            _RoleCard(
              icon: Icons.restaurant,
              title: 'Customer',
              subtitle: 'Order food from nearby restaurants',
              onTap: () => Navigator.of(context).pushNamed(
                '/auth',
                arguments: const AuthScreenArgs(role: UserRole.customer),
              ),
            ),
            const SizedBox(height: 16),
            _RoleCard(
              icon: Icons.delivery_dining,
              title: 'Rider',
              subtitle: 'Deliver orders and earn money',
              onTap: () => Navigator.of(context).pushNamed(
                '/auth',
                arguments: const AuthScreenArgs(role: UserRole.rider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// UserRole and AuthScreenArgs are now defined in services/auth_service.dart

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Icon(icon, size: 28, color: Colors.orange),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
