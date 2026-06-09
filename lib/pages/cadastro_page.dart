import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final nomeController = TextEditingController();
  final telefoneController = TextEditingController();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();

  String? tipoConta;
  bool carregando = false;

  @override
  void dispose() {
    nomeController.dispose();
    telefoneController.dispose();
    emailController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    super.dispose();
  }

  Future<void> cadastrar() async {
    if (nomeController.text.trim().isEmpty ||
        telefoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        senhaController.text.trim().isEmpty ||
        confirmarSenhaController.text.trim().isEmpty ||
        tipoConta == null) {
      mostrarMensagem('Preencha todos os campos.');
      return;
    }

    if (!emailController.text.contains('@')) {
      mostrarMensagem('Digite um e-mail válido.');
      return;
    }

    if (senhaController.text.length < 6) {
      mostrarMensagem('A senha deve ter pelo menos 6 caracteres.');
      return;
    }

    if (senhaController.text != confirmarSenhaController.text) {
      mostrarMensagem('As senhas não conferem.');
      return;
    }

    try {
      setState(() {
        carregando = true;
      });

      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: senhaController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userCredential.user!.uid)
          .set({
        'nome': nomeController.text.trim(),
        'telefone': telefoneController.text.trim(),
        'email': emailController.text.trim(),
        'tipoConta': tipoConta,
        'criadoEm': Timestamp.now(),
      });

      mostrarMensagem('Cadastro realizado com sucesso!');

      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        mostrarMensagem('Este e-mail já está cadastrado.');
      } else if (e.code == 'weak-password') {
        mostrarMensagem('A senha informada é muito fraca.');
      } else if (e.code == 'invalid-email') {
        mostrarMensagem('O e-mail informado é inválido.');
      } else {
        mostrarMensagem('Erro ao cadastrar: ${e.message}');
      }
    } catch (e) {
      mostrarMensagem('Erro inesperado ao cadastrar.');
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
        title: const Text('Criar conta'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text(
                'Preencha seus dados',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              TextField(
                controller: nomeController,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Nome completo',
                  Icons.person,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: telefoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Telefone',
                  Icons.phone,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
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

              const SizedBox(height: 16),

              TextField(
                controller: confirmarSenhaController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Confirmar senha',
                  Icons.lock_outline,
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1F1F1F),
                value: tipoConta,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Tipo de conta',
                  Icons.account_circle,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'cliente',
                    child: Text('Cliente'),
                  ),
                  DropdownMenuItem(
                    value: 'barbeiro',
                    child: Text('Barbeiro'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    tipoConta = value;
                  });
                },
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
                  onPressed: carregando ? null : cadastrar,
                  child: carregando
                      ? const CircularProgressIndicator(
                          color: Colors.black,
                        )
                      : const Text(
                          'CADASTRAR',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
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