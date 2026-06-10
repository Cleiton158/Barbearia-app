import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AgendaBarbeiroPage extends StatelessWidget {
  const AgendaBarbeiroPage({super.key});

  Future<void> atualizarStatus(
    BuildContext context,
    String id,
    String novoStatus,
  ) async {
    await FirebaseFirestore.instance
        .collection('agendamentos')
        .doc(id)
        .update({
      'status': novoStatus,
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status atualizado para $novoStatus.'),
        ),
      );
    }
  }

  Color corStatus(String status) {
    if (status == 'Confirmado') return Colors.greenAccent;
    if (status == 'Cancelado') return Colors.redAccent;
    if (status == 'Concluído') return Colors.blueAccent;
    return const Color(0xFFD4AF37);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Agenda do Barbeiro'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('agendamentos')
            .orderBy('data')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar agenda.',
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

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum agendamento encontrado.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final agendamentos = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: agendamentos.length,
            itemBuilder: (context, index) {
              final documento = agendamentos[index];
              final dados = documento.data() as Map<String, dynamic>;

              final cliente = dados['clienteNome'] ?? 'Cliente';
              final servico = dados['servico'] ?? '';
              final barbeiro = dados['barbeiro'] ?? '';
              final dataTexto = dados['dataTexto'] ?? '';
              final horario = dados['horario'] ?? '';
              final status = dados['status'] ?? 'Agendado';

              final mostrarAcoes =
                  status != 'Cancelado' && status != 'Concluído';

              return Card(
                color: const Color(0xFF1F1F1F),
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.schedule,
                          color: Color(0xFFD4AF37),
                          size: 34,
                        ),
                        title: Text(
                          '$dataTexto às $horario',
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Cliente: $cliente\nBarbeiro: $barbeiro\nServiço: $servico',
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: corStatus(status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: corStatus(status),
                          ),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: corStatus(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      if (mostrarAcoes) ...[
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFFD4AF37),
                                  foregroundColor: Colors.black,
                                ),
                                onPressed: () {
                                  atualizarStatus(
                                    context,
                                    documento.id,
                                    'Confirmado',
                                  );
                                },
                                child: const Text('Confirmar'),
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  atualizarStatus(
                                    context,
                                    documento.id,
                                    'Concluído',
                                  );
                                },
                                child: const Text('Concluir'),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(
                                color: Colors.redAccent,
                              ),
                            ),
                            onPressed: () {
                              atualizarStatus(
                                context,
                                documento.id,
                                'Cancelado',
                              );
                            },
                            child: const Text('Cancelar'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}