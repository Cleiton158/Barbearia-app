import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_page.dart';
import 'agendamento_page.dart';
import 'meus_agendamentos_page.dart';
import 'perfil_cliente_page.dart';
import 'servicos_page.dart';

class HomeClientePage extends StatelessWidget {
  const HomeClientePage({super.key});

  Future<void> sair(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Área do Cliente'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => sair(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'Bem-vindo!',
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            _MenuCard(
              icon: Icons.calendar_month,
              title: 'Agendar Horário',
              subtitle: 'Escolha serviço, barbeiro e horário',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AgendamentoPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _MenuCard(
              icon: Icons.content_cut,
              title: 'Serviços',
              subtitle: 'Conheça nossos serviços e preços',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ServicosPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _MenuCard(
              icon: Icons.history,
              title: 'Meus Agendamentos',
              subtitle: 'Veja seus horários marcados',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MeusAgendamentosPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _MenuCard(
              icon: Icons.person,
              title: 'Meu Perfil',
              subtitle: 'Dados da sua conta',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PerfilClientePage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(18),
        leading: Icon(
          icon,
          color: const Color(0xFFD4AF37),
          size: 34,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Color(0xFFD4AF37),
          size: 18,
        ),
      ),
    );
  }
}