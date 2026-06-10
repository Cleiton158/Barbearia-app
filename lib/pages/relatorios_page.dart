import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RelatoriosPage extends StatelessWidget {
  const RelatoriosPage({super.key});

  int contarPorStatus(List<QueryDocumentSnapshot> docs, String status) {
    return docs.where((doc) {
      final dados = doc.data() as Map<String, dynamic>;
      return dados['status'] == status;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Relatórios'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('agendamentos')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar relatórios.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFD4AF37),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          final total = docs.length;
          final agendados = contarPorStatus(docs, 'Agendado');
          final confirmados = contarPorStatus(docs, 'Confirmado');
          final concluidos = contarPorStatus(docs, 'Concluído');
          final cancelados = contarPorStatus(docs, 'Cancelado');

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _RelatorioCard(
                  titulo: 'Total de Agendamentos',
                  valor: total.toString(),
                  icone: Icons.list_alt,
                ),
                _RelatorioCard(
                  titulo: 'Agendados',
                  valor: agendados.toString(),
                  icone: Icons.schedule,
                ),
                _RelatorioCard(
                  titulo: 'Confirmados',
                  valor: confirmados.toString(),
                  icone: Icons.check_circle,
                ),
                _RelatorioCard(
                  titulo: 'Concluídos',
                  valor: concluidos.toString(),
                  icone: Icons.done_all,
                ),
                _RelatorioCard(
                  titulo: 'Cancelados',
                  valor: cancelados.toString(),
                  icone: Icons.cancel,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RelatorioCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;

  const _RelatorioCard({
    required this.titulo,
    required this.valor,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(
          icone,
          color: const Color(0xFFD4AF37),
          size: 32,
        ),
        title: Text(
          titulo,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Text(
          valor,
          style: const TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}