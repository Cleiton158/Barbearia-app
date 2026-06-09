import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MeusAgendamentosPage extends StatelessWidget {
  const MeusAgendamentosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final usuarioAtual = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Meus Agendamentos'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: usuarioAtual == null
          ? const Center(
              child: Text(
                'Usuário não está logado.',
                style: TextStyle(color: Colors.white),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('agendamentos')
                  .where('clienteId', isEqualTo: usuarioAtual.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Erro ao carregar agendamentos.',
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
                      'Você ainda não possui agendamentos.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                final agendamentos = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: agendamentos.length,
                  itemBuilder: (context, index) {
                    final dados =
                        agendamentos[index].data() as Map<String, dynamic>;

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
                      child: ListTile(
                        leading: const Icon(
                          Icons.calendar_month,
                          color: Color(0xFFD4AF37),
                        ),
                        title: Text(
                          servico,
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '$barbeiro - $dataTexto às $horario\nStatus: $status',
                          style: const TextStyle(color: Colors.white70),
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