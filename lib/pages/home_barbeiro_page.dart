import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'agenda_barbeiro_page.dart';
import 'login_page.dart';
import 'relatorios_page.dart';
import 'financeiro_page.dart';

class HomeBarbeiroPage extends StatelessWidget {
  const HomeBarbeiroPage({super.key});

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

  String dataHojeTexto() {
    final hoje = DateTime.now();
    return '${hoje.day}/${hoje.month}/${hoje.year}';
  }

  @override
  Widget build(BuildContext context) {
    final hojeTexto = dataHojeTexto();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Painel do Barbeiro'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('agendamentos')
                  .where('dataTexto', isEqualTo: hojeTexto)
                  .snapshots(),
              builder: (context, snapshot) {
                String quantidade = '0';

                if (snapshot.hasData) {
                  final agendamentosValidos = snapshot.data!.docs.where(
                    (doc) {
                      final dados = doc.data() as Map<String, dynamic>;
                      return dados['status'] != 'Cancelado';
                    },
                  ).length;

                  quantidade = agendamentosValidos.toString();
                }

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Agendamentos Hoje',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        quantidade,
                        style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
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
              icon: Icons.bar_chart,
              title: 'Relatórios',
              subtitle: 'Resumo dos agendamentos',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RelatoriosPage(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _BarberCard(
              icon: Icons.attach_money,
              title: 'Financeiro',
              subtitle: 'Faturamento e serviços concluídos',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FinanceiroPage(),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(18),
        leading: Icon(
          icon,
          color: const Color(0xFFD4AF37),
          size: 32,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white70,
          ),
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