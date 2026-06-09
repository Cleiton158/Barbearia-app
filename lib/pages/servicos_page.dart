import 'package:flutter/material.dart';

class ServicosPage extends StatelessWidget {
  const ServicosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Serviços'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _ServicoCard(
            nome: 'Corte Masculino',
            preco: 'R\$ 30,00',
            icone: Icons.content_cut,
          ),
          _ServicoCard(
            nome: 'Barba',
            preco: 'R\$ 20,00',
            icone: Icons.face,
          ),
          _ServicoCard(
            nome: 'Corte + Barba',
            preco: 'R\$ 45,00',
            icone: Icons.star,
          ),
          _ServicoCard(
            nome: 'Corte Infantil',
            preco: 'R\$ 25,00',
            icone: Icons.child_care,
          ),
        ],
      ),
    );
  }
}

class _ServicoCard extends StatelessWidget {
  final String nome;
  final String preco;
  final IconData icone;

  const _ServicoCard({
    required this.nome,
    required this.preco,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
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
        trailing: Text(
          preco,
          style: const TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}