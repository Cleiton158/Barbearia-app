import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServicosPage extends StatelessWidget {
  const ServicosPage({super.key});

  Future<void> criarServicosPadrao() async {
    final servicosRef =
        FirebaseFirestore.instance.collection('servicos');

    final snapshot = await servicosRef.get();

    if (snapshot.docs.isNotEmpty) return;

    await servicosRef.add({
      'nome': 'Corte Masculino',
      'preco': 30.00,
      'duracao': '30 min',
      'icone': 'content_cut',
    });

    await servicosRef.add({
      'nome': 'Barba',
      'preco': 20.00,
      'duracao': '20 min',
      'icone': 'face',
    });

    await servicosRef.add({
      'nome': 'Corte + Barba',
      'preco': 45.00,
      'duracao': '50 min',
      'icone': 'star',
    });

    await servicosRef.add({
      'nome': 'Corte Infantil',
      'preco': 25.00,
      'duracao': '30 min',
      'icone': 'child_care',
    });
  }

  IconData escolherIcone(String icone) {
    switch (icone) {
      case 'face':
        return Icons.face;
      case 'star':
        return Icons.star;
      case 'child_care':
        return Icons.child_care;
      default:
        return Icons.content_cut;
    }
  }

  String formatarPreco(dynamic preco) {
    final valor = (preco ?? 0).toDouble();
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    criarServicosPadrao();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Serviços'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('servicos')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar serviços.',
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
                'Nenhum serviço cadastrado.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final servicos = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: servicos.length,
            itemBuilder: (context, index) {
              final dados =
                  servicos[index].data() as Map<String, dynamic>;

              final nome = dados['nome'] ?? 'Serviço';
              final preco = formatarPreco(dados['preco']);
              final duracao = dados['duracao'] ?? '';
              final icone = escolherIcone(dados['icone'] ?? '');

              return Card(
                color: Colors.grey.shade900,
                margin: const EdgeInsets.only(bottom: 15),
                child: ListTile(
                  leading: Icon(
                    icone,
                    color: const Color(0xFFD4AF37),
                  ),
                  title: Text(
                    nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    duracao,
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                  trailing: Text(
                    preco,
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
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