import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppMenu extends StatelessWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color.fromARGB(255, 55, 201, 130)),
            child: Text(
              'HealthConnect ',
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text("Agendamentos"),
            onTap: () => context.go('/appointments'),
          ),

          ListTile(
            leading: const Icon(Icons.local_hospital),
            title: const Text("Médicos"),
            onTap: () => context.go('/doctors'),
          ),

          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Pacientes"),
            onTap: () => context.go('/patients'),
          ),

          ListTile(
            leading: const Icon(Icons.health_and_safety),
            title: const Text("Especialidades"),
            onTap: () => context.go('/specialties'),
          ),
          
        ],
      ),
    );
  }
}
