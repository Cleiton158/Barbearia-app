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
  bool carregandoHorarios = false;

  final List<String> todosHorarios = [
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
  ];

  List<String> horariosDisponiveis = [
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
  ];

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
        horario = null;
      });

      await buscarHorariosDisponiveis();
    }
  }

  Future<void> buscarHorariosDisponiveis() async {
    if (barbeiro == null || dataSelecionada == null) {
      setState(() {
        horariosDisponiveis = todosHorarios;
      });
      return;
    }

    try {
      setState(() {
        carregandoHorarios = true;
      });

      final dataTexto =
          '${dataSelecionada!.day}/${dataSelecionada!.month}/${dataSelecionada!.year}';

      final agendamentos = await FirebaseFirestore.instance
          .collection('agendamentos')
          .where('barbeiro', isEqualTo: barbeiro)
          .where('dataTexto', isEqualTo: dataTexto)
          .get();

      final horariosOcupados = agendamentos.docs
          .where((doc) => doc['status'] != 'Cancelado')
          .map((doc) => doc['horario'].toString())
          .toList();

      setState(() {
        horariosDisponiveis = todosHorarios
            .where((hora) => !horariosOcupados.contains(hora))
            .toList();

        if (!horariosDisponiveis.contains(horario)) {
          horario = null;
        }
      });
    } catch (e) {
      mostrarMensagem('Erro ao buscar horários disponíveis.');
    } finally {
      if (mounted) {
        setState(() {
          carregandoHorarios = false;
        });
      }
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

      final dataTexto =
          '${dataSelecionada!.day}/${dataSelecionada!.month}/${dataSelecionada!.year}';

      final conflito = await FirebaseFirestore.instance
          .collection('agendamentos')
          .where('barbeiro', isEqualTo: barbeiro)
          .where('dataTexto', isEqualTo: dataTexto)
          .where('horario', isEqualTo: horario)
          .get();

      final existeConflito = conflito.docs.any(
        (doc) => doc['status'] != 'Cancelado',
      );

      if (existeConflito) {
        mostrarMensagem('Este horário já está ocupado.');
        await buscarHorariosDisponiveis();
        return;
      }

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
        'dataTexto': dataTexto,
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
        horariosDisponiveis = todosHorarios;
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
                onChanged: (value) async {
                  setState(() {
                    barbeiro = value;
                    horario = null;
                  });

                  await buscarHorariosDisponiveis();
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

              carregandoHorarios
                  ? const CircularProgressIndicator(
                      color: Color(0xFFD4AF37),
                    )
                  : DropdownButtonFormField<String>(
                      dropdownColor: const Color(0xFF1F1F1F),
                      value: horario,
                      style: const TextStyle(color: Colors.white),
                      decoration: campoDecoracao(
                        'Horário',
                        Icons.access_time,
                      ),
                      items: horariosDisponiveis.map((hora) {
                        return DropdownMenuItem(
                          value: hora,
                          child: Text(hora),
                        );
                      }).toList(),
                      onChanged: horariosDisponiveis.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                horario = value;
                              });
                            },
                    ),

              if (horariosDisponiveis.isEmpty && !carregandoHorarios)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Não há horários disponíveis para este barbeiro nesta data.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.redAccent),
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