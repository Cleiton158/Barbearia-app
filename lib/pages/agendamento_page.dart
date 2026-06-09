import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AgendamentoPage extends StatefulWidget {
  const AgendamentoPage({super.key});

  @override
  State<AgendamentoPage> createState() => _AgendamentoPageState();
}

class _AgendamentoPageState extends State<AgendamentoPage> {
  String? barbeiro;
  String? servico;
  String? horario;
  DateTime? dataSelecionada;

  bool carregando = false;

  Future<void> escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (data != null) {
      setState(() {
        dataSelecionada = data;
      });
    }
  }

  Future<void> confirmarAgendamento() async {
    if (barbeiro == null ||
        servico == null ||
        horario == null ||
        dataSelecionada == null) {
      mostrarMensagem('Preencha todos os campos.');
      return;
    }

    final usuarioAtual = FirebaseAuth.instance.currentUser;

    if (usuarioAtual == null) {
      mostrarMensagem('Usuário não está logado.');
      return;
    }

    try {
      setState(() {
        carregando = true;
      });

      final dadosUsuario = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuarioAtual.uid)
          .get();

      final nomeCliente = dadosUsuario.data()?['nome'] ?? 'Cliente';

      await FirebaseFirestore.instance.collection('agendamentos').add({
        'clienteId': usuarioAtual.uid,
        'clienteNome': nomeCliente,
        'barbeiro': barbeiro,
        'servico': servico,
        'data': Timestamp.fromDate(dataSelecionada!),
        'dataTexto':
            '${dataSelecionada!.day}/${dataSelecionada!.month}/${dataSelecionada!.year}',
        'horario': horario,
        'status': 'Agendado',
        'criadoEm': Timestamp.now(),
      });

      mostrarMensagem('Agendamento realizado com sucesso!');

      setState(() {
        barbeiro = null;
        servico = null;
        horario = null;
        dataSelecionada = null;
      });
    } catch (e) {
      mostrarMensagem('Erro ao salvar agendamento.');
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

  String formatarData() {
    if (dataSelecionada == null) {
      return 'Selecionar data';
    }

    return '${dataSelecionada!.day}/${dataSelecionada!.month}/${dataSelecionada!.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Agendar Horário'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1F1F1F),
                value: barbeiro,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Barbeiro',
                  Icons.content_cut,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'João',
                    child: Text('João'),
                  ),
                  DropdownMenuItem(
                    value: 'Carlos',
                    child: Text('Carlos'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    barbeiro = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1F1F1F),
                value: servico,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Serviço',
                  Icons.spa,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Corte',
                    child: Text('Corte'),
                  ),
                  DropdownMenuItem(
                    value: 'Barba',
                    child: Text('Barba'),
                  ),
                  DropdownMenuItem(
                    value: 'Corte + Barba',
                    child: Text('Corte + Barba'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    servico = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD4AF37),
                    side: const BorderSide(
                      color: Color(0xFFD4AF37),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: escolherData,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(formatarData()),
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1F1F1F),
                value: horario,
                style: const TextStyle(color: Colors.white),
                decoration: campoDecoracao(
                  'Horário',
                  Icons.access_time,
                ),
                items: const [
                  DropdownMenuItem(
                    value: '09:00',
                    child: Text('09:00'),
                  ),
                  DropdownMenuItem(
                    value: '10:00',
                    child: Text('10:00'),
                  ),
                  DropdownMenuItem(
                    value: '11:00',
                    child: Text('11:00'),
                  ),
                  DropdownMenuItem(
                    value: '14:00',
                    child: Text('14:00'),
                  ),
                  DropdownMenuItem(
                    value: '15:00',
                    child: Text('15:00'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    horario = value;
                  });
                },
              ),

              const SizedBox(height: 30),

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
                  onPressed: carregando ? null : confirmarAgendamento,
                  child: carregando
                      ? const CircularProgressIndicator(
                          color: Colors.black,
                        )
                      : const Text(
                          'CONFIRMAR AGENDAMENTO',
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