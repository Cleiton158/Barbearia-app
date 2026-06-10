import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecuperarSenhaPage extends StatefulWidget {
  const RecuperarSenhaPage({super.key});

  @override
  State<RecuperarSenhaPage> createState() => _RecuperarSenhaPageState();
}

class _RecuperarSenhaPageState extends State<RecuperarSenhaPage> {
  final emailController = TextEditingController();
  bool carregando = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> enviarLink() async {
    if (emailController.text.trim().isEmpty) {
      mostrarMensagem('Informe seu e-mail.');
      return;
    }

    if (!emailController.text.contains('@')) {
      mostrarMensagem('Digite um e-mail válido.');
      return;
    }

    try {
      setState(() {
        carregando = true;
      });

      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      mostrarMensagem('Link de recuperação enviado para seu e-mail.');

      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        mostrarMensagem('Nenhum usuário encontrado com este e-mail.');
      } else if (e.code == 'invalid-email') {
        mostrarMensagem('E-mail inválido.');
      } else {
        mostrarMensagem('Erro ao enviar link: ${e.message}');
      }
    } catch (e) {
      mostrarMensagem('Erro inesperado ao enviar link.');
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
    }
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
      ),
    );
  }

  InputDecoration campoDecoracao(String texto, IconData icone) {
    return InputDecoration(
      prefixIcon: Icon(
        icone,
        color: const Color(0xFFD4AF37),
      ),
      labelText: texto,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: const Color(0xFF1F1F1F),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Recuperar senha'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 30),

            const Icon(
              Icons.lock_reset,
              color: Color(0xFFD4AF37),
              size: 70,
            ),

            const SizedBox(height: 24),

            const Text(
              'Informe seu e-mail para receber o link de recuperação.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: campoDecoracao(
                'E-mail',
                Icons.email,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: carregando ? null : enviarLink,
                child: carregando
                    ? const CircularProgressIndicator(
                        color: Colors.black,
                      )
                    : const Text(
                        'ENVIAR LINK',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}