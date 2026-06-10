import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FinanceiroPage extends StatelessWidget {
  const FinanceiroPage({super.key});

  double precoServico(String servico) {
    switch (servico) {
      case 'Corte Masculino':
      case 'Corte':
        return 30.00;
      case 'Barba':
        return 20.00;
      case 'Corte + Barba':
        return 45.00;
      case 'Corte Infantil':
        return 25.00;
      default:
        return 0.00;
    }
  }

  String formatarDinheiro(double valor) {
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Financeiro'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('agendamentos')
            .where('status', isEqualTo: 'Concluído')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar financeiro.',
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

          final agendamentos = snapshot.data!.docs;

          double faturamentoTotal = 0;

          for (var doc in agendamentos) {
            final dados = doc.data() as Map<String, dynamic>;
            final servico = dados['servico'] ?? '';
            faturamentoTotal += precoServico(servico);
          }

          final totalServicos = agendamentos.length;
          final ticketMedio =
              totalServicos == 0 ? 0 : faturamentoTotal / totalServicos;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _FinanceiroCard(
                  titulo: 'Faturamento Total',
                  valor: formatarDinheiro(faturamentoTotal),
                  icone: Icons.attach_money,
                ),
                _FinanceiroCard(
                  titulo: 'Serviços Concluídos',
                  valor: totalServicos.toString(),
                  icone: Icons.done_all,
                ),
                _FinanceiroCard(
                  titulo: 'Ticket Médio',
                  valor: formatarDinheiro(ticketMedio.toDouble()),
                  icone: Icons.trending_up,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FinanceiroCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;

  const _FinanceiroCard({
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
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}