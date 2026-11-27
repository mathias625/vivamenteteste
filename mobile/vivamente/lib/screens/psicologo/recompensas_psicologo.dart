import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/session_service.dart';

/// Tela do psicólogo: cadastrar e excluir itens da loja de recompensas.
class RecompensasPsicologo extends StatefulWidget {
  const RecompensasPsicologo({super.key});

  @override
  State<RecompensasPsicologo> createState() => _RecompensasPsicologoState();
}

class _RecompensasPsicologoState extends State<RecompensasPsicologo> {
  static const Color _cor = Color(0xFF3F51B5);

  List<dynamic> recompensas = [];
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
      final dados = await ApiService.listarRecompensas(token);
      if (!mounted) return;
      setState(() {
        recompensas = dados;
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

  Future<void> novaRecompensa() async {
    final nomeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final precoCtrl = TextEditingController(text: "50");
    final formKey = GlobalKey<FormState>();

    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Nova recompensa"),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: nomeCtrl,
                decoration: const InputDecoration(labelText: "Nome"),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Informe o nome" : null,
              ),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: "Descrição"),
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
              ),
              TextFormField(
                controller: precoCtrl,
                decoration: const InputDecoration(labelText: "Preço em pontos"),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse((v ?? "").trim());
                  return (n == null || n <= 0)
                      ? "Informe um valor maior que zero"
                      : null;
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
            child: const Text("Criar recompensa"),
          ),
        ],
      ),
    );

    final nome = nomeCtrl.text.trim();
    final descricao = descCtrl.text.trim();
    final preco = int.tryParse(precoCtrl.text.trim()) ?? 0;
    nomeCtrl.dispose();
    descCtrl.dispose();
    precoCtrl.dispose();

    if (confirmou != true) return;

    try {
      final token = await _token();
      final nova = await ApiService.cadastrarRecompensa(
        token: token,
        nome: nome,
        descricao: descricao,
        preco: preco,
      );
      if (!mounted) return;
      setState(() => recompensas.insert(0, nova));
      _aviso("Recompensa criada!");
    } catch (e) {
      _aviso(_limpar(e));
    }
  }

  Future<void> excluir(dynamic r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Excluir recompensa"),
        content: Text('Excluir a recompensa "${r["nome"]}"?'),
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
      await ApiService.excluirRecompensa(r["id"] as int, token);
      if (!mounted) return;
      setState(() => recompensas.removeWhere((x) => x["id"] == r["id"]));
      _aviso("Recompensa excluída.");
    } catch (e) {
      _aviso(_limpar(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Loja de Recompensas",
          style: TextStyle(color: _cor, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: _cor),
      ),
      floatingActionButton: carregando || erro != null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _cor,
              foregroundColor: Colors.white,
              onPressed: novaRecompensa,
              icon: const Icon(Icons.add),
              label: const Text("Nova recompensa"),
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
                      const Text(
                        "Gerencie as recompensas que seus pacientes podem resgatar com pontos.",
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 14),
                      if (recompensas.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            "Nenhuma recompensa cadastrada. Toque em “Nova recompensa” para criar a primeira.",
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                      else
                        ...recompensas.map(_cartao),
                    ],
                  ),
                ),
    );
  }

  Widget _cartao(dynamic r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CircleAvatar(
          backgroundColor: Color(0xFFE8EAF6),
          child: Icon(Icons.card_giftcard, color: _cor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              "${r["preco"]} pontos",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              (r["nome"] ?? "").toString(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if ((r["descricao"] ?? "").toString().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                r["descricao"].toString(),
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ]),
        ),
        IconButton(
          tooltip: "Excluir",
          onPressed: () => excluir(r),
          icon: const Icon(Icons.delete_outline, color: Colors.red),
        ),
      ]),
    );
  }
}
