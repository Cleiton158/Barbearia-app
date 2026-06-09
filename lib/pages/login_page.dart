import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'cadastro_page.dart';
import 'recuperar_senha_page.dart';
import 'home_cliente_page.dart';
import 'home_barbeiro_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();

  bool carregando = false;

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  bool validarCampos() {
    if (emailController.text.trim().isEmpty ||
        senhaController.text.trim().isEmpty) {
      mostrarMensagem('Preencha o e-mail e a senha.');
      return false;
    }

    if (!emailController.text.contains('@')) {
      mostrarMensagem('Digite um e-mail válido.');
      return false;
    }

    return true;
  }

  Future<void> entrar() async {
    if (!validarCampos()) return;

    try {
      setState(() {
        carregando = true;
      });

      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: senhaController.text.trim(),
      );

      DocumentSnapshot usuario = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userCredential.user!.uid)
          .get();

      if (!usuario.exists) {
        mostrarMensagem('Dados do usuário não encontrados.');
        return;
      }

      final dados = usuario.data() as Map<String, dynamic>;
      final tipoConta = dados['tipoConta'];

      if (!mounted) return;

      if (tipoConta == 'cliente') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeClientePage(),
          ),
        );
      } else if (tipoConta == 'barbeiro') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeBarbeiroPage(),
          ),
        );
      } else {
        mostrarMensagem('Tipo de conta inválido.');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        mostrarMensagem('Usuário não encontrado.');
      } else if (e.code == 'wrong-password') {
        mostrarMensagem('Senha incorreta.');
      } else if (e.code == 'invalid-email') {
        mostrarMensagem('E-mail inválido.');
      } else if (e.code == 'invalid-credential') {
        mostrarMensagem('E-mail ou senha incorretos.');
      } else {
        mostrarMensagem('Erro ao entrar: ${e.message}');
      }
    } catch (e) {
      mostrarMensagem('Erro inesperado ao entrar.');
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
      labelStyle: const TextStyle(
        color: Colors.white70,
      ),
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset(
                'assets/images/Real1.png',
                height: 250,
              ),

              const SizedBox(height: 20),

              const Text(
                'BARBEARIA',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Seu estilo começa aqui',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 40),

              TextField(
                controller: emailController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.emailAddress,
                decoration: campoDecoracao(
                  'E-mail',
                  Icons.email,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: senhaController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Senha',
                  Icons.lock,
                ),
              ),

              const SizedBox(height: 25),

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
                  onPressed: carregando ? null : entrar,
                  child: carregando
                      ? const CircularProgressIndicator(
                          color: Colors.black,
                        )
                      : const Text(
                          'ENTRAR',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CadastroPage(),
                    ),
                  );
                },
                child: const Text(
                  'Criar conta',
                  style: TextStyle(
                    color: Color(0xFFD4AF37),
                  ),
                ),
              ),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RecuperarSenhaPage(),
                    ),
                  );
                },
                child: const Text(
                  'Esqueci minha senha',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}