import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/session_service.dart';

/// Tela do psicólogo: atribuir, acompanhar e excluir tarefas dos pacientes.
class TarefasPsicologo extends StatefulWidget {
  const TarefasPsicologo({super.key});

  @override
  State<TarefasPsicologo> createState() => _TarefasPsicologoState();
}

class _TarefasPsicologoState extends State<TarefasPsicologo> {
  static const Color _cor = Color(0xFF3F51B5);

  List<dynamic> tarefas = [];
  List<dynamic> pacientes = [];
  int? filtroPacienteId;
  bool carregando = true;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<String> _token() async {
    final token = await SessionService.getToken();
    if (token == null) throw Exception("Sessão não encontrada");
    return token;
  }

  String _limpar(Object e) => e.toString().replaceFirst("Exception: ", "");

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> carregar() async {
    try {
      final token = await _token();
      final resultados = await Future.wait([
        ApiService.listarTarefas(token),
        ApiService.listarPacientesPsicologo(token),
      ]);
      if (!mounted) return;
      setState(() {
        tarefas = resultados[0];
        pacientes = resultados[1];
        carregando = false;
        erro = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        erro = _limpar(e);
        carregando = false;
      });
    }
  }

  String nomePaciente(dynamic id) {
    for (final p in pacientes) {
      if (p["id"] == id) return (p["nome"] ?? "Paciente").toString();
    }
    return "Paciente #$id";
  }

  List<dynamic> get visiveis {
    if (filtroPacienteId == null) return tarefas;
    return tarefas.where((t) => t["pacienteId"] == filtroPacienteId).toList();
  }

  Future<void> novaTarefa() async {
    if (pacientes.isEmpty) {
      _aviso("Você ainda não possui pacientes para atribuir tarefas.");
      return;
    }

    final nomeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final pontosCtrl = TextEditingController(text: "10");
    int pacienteId = filtroPacienteId ?? pacientes.first["id"] as int;
    final formKey = GlobalKey<FormState>();

    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text("Nova tarefa"),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<int>(
                  value: pacienteId,
                  decoration: const InputDecoration(labelText: "Paciente"),
                  items: pacientes
                      .map((p) => DropdownMenuItem<int>(
                            value: p["id"] as int,
                            child: Text((p["nome"] ?? "Paciente").toString()),
                          ))
                      .toList(),
                  onChanged: (v) => setLocal(() => pacienteId = v ?? pacienteId),
                ),
                TextFormField(
                  controller: nomeCtrl,
                  decoration: const InputDecoration(labelText: "Título da tarefa"),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Informe o título" : null,
                ),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: "Descrição"),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 4,
                ),
                TextFormField(
                  controller: pontosCtrl,
                  decoration:
                      const InputDecoration(labelText: "Pontos ao concluir"),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse((v ?? "").trim());
                    return (n == null || n < 0) ? "Informe um número válido" : null;
                  },
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Cancelar"),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _cor),
              onPressed: () {
                if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text("Criar tarefa"),
            ),
          ],
        ),
      ),
    );

    final nome = nomeCtrl.text.trim();
    final descricao = descCtrl.text.trim();
    final pontos = int.tryParse(pontosCtrl.text.trim()) ?? 0;
    nomeCtrl.dispose();
    descCtrl.dispose();
    pontosCtrl.dispose();

    if (confirmou != true) return;

    try {
      final token = await _token();
      final nova = await ApiService.cadastrarTarefa(
        token: token,
        pacienteId: pacienteId,
        nome: nome,
        descricao: descricao,
        pontos: pontos,
      );
      if (!mounted) return;
      setState(() => tarefas.insert(0, nova));
      _aviso("Tarefa criada!");
    } catch (e) {
      _aviso(_limpar(e));
    }
  }

  Future<void> excluir(dynamic tarefa) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Excluir tarefa"),
        content: Text('Excluir a tarefa "${tarefa["nome"]}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Excluir"),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final token = await _token();
      await ApiService.excluirTarefa(tarefa["id"] as int, token);
      if (!mounted) return;
      setState(() => tarefas.removeWhere((t) => t["id"] == tarefa["id"]));
      _aviso("Tarefa excluída.");
    } catch (e) {
      _aviso(_limpar(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = visiveis;
    final feitas = lista.where((t) => t["status"] == "concluida").length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Tarefas dos Pacientes",
          style: TextStyle(color: _cor, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: _cor),
      ),
      floatingActionButton: carregando || erro != null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _cor,
              foregroundColor: Colors.white,
              onPressed: novaTarefa,
              icon: const Icon(Icons.add),
              label: const Text("Nova tarefa"),
            ),
      body: carregando
          ? const Center(child: CircularProgressIndicator(color: _cor))
          : erro != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.error_outline, size: 48, color: _cor),
                      const SizedBox(height: 12),
                      Text(erro!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            carregando = true;
                            erro = null;
                          });
                          carregar();
                        },
                        child: const Text("Tentar novamente"),
                      ),
                    ]),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: carregar,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                    children: [
                      DropdownButtonFormField<int?>(
                        value: filtroPacienteId,
                        decoration: InputDecoration(
                          labelText: "Filtrar por paciente",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text("Todos os pacientes"),
                          ),
                          ...pacientes.map((p) => DropdownMenuItem<int?>(
                                value: p["id"] as int,
                                child: Text((p["nome"] ?? "Paciente").toString()),
                              )),
                        ],
                        onChanged: (v) => setState(() => filtroPacienteId = v),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "$feitas de ${lista.length} "
                        "${lista.length == 1 ? "tarefa concluída" : "tarefas concluídas"}",
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      if (lista.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            "Nenhuma tarefa por aqui. Toque em “Nova tarefa” para atribuir uma a um paciente.",
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                      else
                        ...lista.map(_cartao),
                    ],
                  ),
                ),
    );
  }

  Widget _cartao(dynamic t) {
    final feita = t["status"] == "concluida";
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(
          feita ? Icons.check_circle : Icons.radio_button_unchecked,
          color: feita ? Colors.green : _cor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              "${nomePaciente(t["pacienteId"])} · +${t["pontos"]} pts",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              (t["nome"] ?? "").toString(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if ((t["descricao"] ?? "").toString().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                t["descricao"].toString(),
                style: const TextStyle(color: Colors.black54),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              feita ? "Concluída" : "Pendente",
              style: TextStyle(
                color: feita ? Colors.green : Colors.orange,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ]),
        ),
        IconButton(
          tooltip: "Excluir",
          onPressed: () => excluir(t),
          icon: const Icon(Icons.delete_outline, color: Colors.red),
        ),
      ]),
    );
  }
}
