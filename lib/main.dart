import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskList',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TaskListScreen(),
    );
  }
}

class Tarefa {
  String descricao;
  String prioridade;
  bool concluida;

  Tarefa({
    required this.descricao,
    this.prioridade = 'média',
    this.concluida = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'descricao': descricao,
      'prioridade': prioridade,
      'concluida': concluida,
    };
  }

  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      descricao: map['descricao'],
      prioridade: map['prioridade'],
      concluida: map['concluida'],
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final List<Tarefa> _tarefas = [];
  final TextEditingController _controller = TextEditingController();
  String _prioridadeSelecionada = 'média';

  @override
  void initState() {
    super.initState();
    _carregarTarefas();
  }

  Future<void> _carregarTarefas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tarefasJson = prefs.getString('tarefas');
    if (tarefasJson != null) {
      final List<dynamic> lista = jsonDecode(tarefasJson);
      setState(() {
        _tarefas.addAll(lista.map((e) => Tarefa.fromMap(e)).toList());
      });
    }
  }

  Future<void> _salvarTarefas() async {
    final prefs = await SharedPreferences.getInstance();
    final String tarefasJson = jsonEncode(_tarefas.map((t) => t.toMap()).toList());
    await prefs.setString('tarefas', tarefasJson);
  }

  void _adicionarTarefa() {
    final texto = _controller.text.trim();
    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A descrição não pode ser vazia!')),
      );
      return;
    }
    setState(() {
      _tarefas.add(Tarefa(
        descricao: texto,
        prioridade: _prioridadeSelecionada,
      ));
      _controller.clear();
      _prioridadeSelecionada = 'média';
    });
    _salvarTarefas();
  }

  void _excluirTarefa(int index) {
    setState(() {
      _tarefas.removeAt(index);
    });
    _salvarTarefas();
  }

  void _alternarConclusao(int index) {
    setState(() {
      _tarefas[index].concluida = !_tarefas[index].concluida;
    });
    _salvarTarefas();
  }

  Color _corPrioridade(String prioridade) {
    switch (prioridade) {
      case 'alta':
        return Colors.red.shade100;
      case 'baixa':
        return Colors.green.shade100;
      default:
        return Colors.orange.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskList'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Descrição da tarefa',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Prioridade: '),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _prioridadeSelecionada,
                  items: ['baixa', 'média', 'alta'].map((p) {
                    return DropdownMenuItem(value: p, child: Text(p));
                  }).toList(),
                  onChanged: (valor) {
                    setState(() {
                      _prioridadeSelecionada = valor!;
                    });
                  },
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _adicionarTarefa,
                  child: const Text('Adicionar'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _tarefas.isEmpty
                  ? const Center(child: Text('Nenhuma tarefa cadastrada.'))
                  : ListView.builder(
                      itemCount: _tarefas.length,
                      itemBuilder: (context, index) {
                        final tarefa = _tarefas[index];
                        return Card(
                          color: _corPrioridade(tarefa.prioridade),
                          child: ListTile(
                            leading: Checkbox(
                              value: tarefa.concluida,
                              onChanged: (_) => _alternarConclusao(index),
                            ),
                            title: Text(
                              tarefa.descricao,
                              style: TextStyle(
                                decoration: tarefa.concluida
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text('Prioridade: ${tarefa.prioridade}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _excluirTarefa(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}