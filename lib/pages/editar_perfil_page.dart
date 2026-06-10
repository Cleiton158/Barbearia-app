import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditarPerfilPage extends StatefulWidget {
  EditarPerfilPage({super.key});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final nomeController = TextEditingController();
  final telefoneController = TextEditingController();

  bool carregando = true;
  bool salvando = false;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) return;

    final documento = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .get();

    final dados = documento.data();

    if (dados != null) {
      nomeController.text = dados['nome'] ?? '';
      telefoneController.text = dados['telefone'] ?? '';
    }

    setState(() {
      carregando = false;
    });
  }

  Future<void> salvarPerfil() async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) return;

    setState(() {
      salvando = true;
    });

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .update({
      'nome': nomeController.text.trim(),
      'telefone': telefoneController.text.trim(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil atualizado com sucesso!'),
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    telefoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nomeController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nome',
                labelStyle: const TextStyle(
                  color: Colors.white70,
                ),
                filled: true,
                fillColor: const Color(0xFF1F1F1F),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: telefoneController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Telefone',
                labelStyle: const TextStyle(
                  color: Colors.white70,
                ),
                filled: true,
                fillColor: const Color(0xFF1F1F1F),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                ),
                onPressed: salvando ? null : salvarPerfil,
                child: salvando
                    ? const CircularProgressIndicator(
                        color: Colors.black,
                      )
                    : const Text(
                        'SALVAR ALTERAÇÕES',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}