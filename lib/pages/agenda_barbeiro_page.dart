import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AgendaBarbeiroPage extends StatelessWidget {
  const AgendaBarbeiroPage({super.key});

  Future<void> atualizarStatus(String id, String novoStatus) async {
    await FirebaseFirestore.instance
        .collection('agendamentos')
        .doc(id)
        .update({
      'status': novoStatus,
    });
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
              final status = dados['status'] ?? '';

              return Card(
                color: const Color(0xFF1F1F1F),
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.schedule,
                          color: Color(0xFFD4AF37),
                        ),
                        title: Text(
                          '$dataTexto às $horario',
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Cliente: $cliente\nBarbeiro: $barbeiro\nServiço: $servico\nStatus: $status',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4AF37),
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () {
                                atualizarStatus(
                                  documento.id,
                                  'Confirmado',
                                );
                              },
                              child: const Text('Confirmar'),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                                side: const BorderSide(
                                  color: Colors.redAccent,
                                ),
                              ),
                              onPressed: () {
                                atualizarStatus(
                                  documento.id,
                                  'Cancelado',
                                );
                              },
                              child: const Text('Cancelar'),
                            ),
                          ),
                        ],
                      ),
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