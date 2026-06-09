import 'package:flutter/material.dart';
import 'agenda_barbeiro_page.dart';

class HomeBarbeiroPage extends StatelessWidget {
  const HomeBarbeiroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Painel do Barbeiro'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Text(
                    'Agendamentos Hoje',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '12',
                    style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _BarberCard(
              icon: Icons.calendar_month,
              title: 'Agenda do Dia',
              subtitle: 'Visualizar atendimentos',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AgendaBarbeiroPage(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _BarberCard(
              icon: Icons.access_time,
              title: 'Horários',
              subtitle: 'Gerenciar disponibilidade',
              onTap: () {},
            ),

            const SizedBox(height: 15),

            _BarberCard(
              icon: Icons.content_cut,
              title: 'Serviços',
              subtitle: 'Gerenciar serviços',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _BarberCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BarberCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: const Color(0xFFD4AF37),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Color(0xFFD4AF37),
        ),
      ),
    );
  }
}