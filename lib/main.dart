import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapTask - Lista de Tarefas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        primaryColor: Colors.pink.shade500,
        useMaterial3: true,
        fontFamily: 'System',
        brightness: Brightness.light,
      ),
      home: const TarefasPage(),
    );
  }
}

class Tarefa {
  String titulo;
  bool concluida;
  
  Tarefa({
    required this.titulo,
    this.concluida = false,
  });
}

class TarefasPage extends StatefulWidget {
  const TarefasPage({super.key});

  @override
  State<TarefasPage> createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  final TextEditingController _tarefaController = TextEditingController();
  List<Tarefa> _tarefas = [];
  Color _corFundo = Colors.pink.shade50;
  
  final List<Color> _coresRosa = [
    Colors.pink.shade50,
    Colors.pink.shade100,
    Colors.pinkAccent.shade100,
    Colors.deepPurple.shade50,
    Colors.purple.shade50,
    Colors.red.shade50,
  ];
  
  int _indiceCor = 0;
  String _filtro = 'todas'; // 'todas', 'ativas', 'concluidas'

  @override
  void initState() {
    super.initState();
    _tarefas = [
      Tarefa(titulo: 'Estudar Flutter'),
      Tarefa(titulo: 'Fazer exercícios'),
      Tarefa(titulo: 'Completar projeto'),
    ];
  }

  @override
  void dispose() {
    _tarefaController.dispose();
    super.dispose();
  }

  List<Tarefa> get _tarefasFiltradas {
    if (_filtro == 'ativas') {
      return _tarefas.where((t) => !t.concluida).toList();
    } else if (_filtro == 'concluidas') {
      return _tarefas.where((t) => t.concluida).toList();
    }
    return _tarefas;
  }

  int get _totalTarefas => _tarefas.length;
  int get _tarefasAtivas => _tarefas.where((t) => !t.concluida).length;
  int get _tarefasConcluidas => _tarefas.where((t) => t.concluida).length;

  void _adicionarTarefa() {
    String texto = _tarefaController.text.trim();
    
    if (texto.isEmpty) {
      _mostrarSnackBar('Por favor, digite uma tarefa!', Colors.orange);
      return;
    }
    
    if (_tarefas.any((t) => t.titulo.toLowerCase() == texto.toLowerCase())) {
      _mostrarSnackBar('Essa tarefa já existe!', Colors.orange);
      return;
    }
    
    setState(() {
      _tarefas.add(Tarefa(titulo: texto));
      _tarefaController.clear();
    });
    
    _mostrarSnackBar('Tarefa adicionada com sucesso!', Colors.green);
  }

  void _removerTarefa(int index) {
    final tarefaRealIndex = _tarefas.indexWhere((t) => t == _tarefasFiltradas[index]);
    
    if (tarefaRealIndex != -1) {
      String titulo = _tarefas[tarefaRealIndex].titulo;
      setState(() {
        _tarefas.removeAt(tarefaRealIndex);
      });
      _mostrarSnackBar('Tarefa "$titulo" removida!', Colors.red);
    }
  }

  void _alternarConcluida(int index) {
    final tarefaRealIndex = _tarefas.indexWhere((t) => t == _tarefasFiltradas[index]);
    
    if (tarefaRealIndex != -1) {
      setState(() {
        _tarefas[tarefaRealIndex].concluida = !_tarefas[tarefaRealIndex].concluida;
      });
      
      String status = _tarefas[tarefaRealIndex].concluida ? 'concluída' : 'reativada';
      _mostrarSnackBar('Tarefa ${_tarefas[tarefaRealIndex].titulo} $status!', Colors.pink);
    }
  }

  void _mostrarSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _alterarCorFundo() {
    setState(() {
      _indiceCor = (_indiceCor + 1) % _coresRosa.length;
      _corFundo = _coresRosa[_indiceCor];
    });
  }

  void _limparConcluidas() {
    if (_tarefasConcluidas > 0) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Limpar tarefas concluídas?'),
          content: Text('Isso removerá $_tarefasConcluidas tarefa${_tarefasConcluidas != 1 ? 's' : ''} concluída${_tarefasConcluidas != 1 ? 's' : ''}.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _tarefas.removeWhere((t) => t.concluida);
                });
                Navigator.pop(context);
                _mostrarSnackBar('Tarefas concluídas removidas!', Colors.pink);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Limpar'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tarefasParaMostrar = _tarefasFiltradas;
    
    return Scaffold(
      backgroundColor: _corFundo,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.task_alt, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              'SnapTask',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.pink.shade400,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: _alterarCorFundo,
            tooltip: 'Alterar cor de fundo',
          ),
        ],
      ),
      body: Column(
        children: [
          // Área de entrada de tarefas
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.shade100.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tarefaController,
                    decoration: InputDecoration(
                      hintText: 'O que você precisa fazer?',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      prefixIcon: Icon(Icons.edit_note, color: Colors.pink.shade300),
                    ),
                    onSubmitted: (_) => _adicionarTarefa(),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(4),
                  child: Material(
                    color: Colors.pink.shade400,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: _adicionarTarefa,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: const Icon(Icons.add, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Estatísticas e filtros
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.shade50,
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFiltroButton('todas', 'Todas', Icons.list, _totalTarefas),
                _buildFiltroButton('ativas', 'Ativas', Icons.incomplete_circle, _tarefasAtivas),
                _buildFiltroButton('concluidas', 'Concluídas', Icons.check_circle, _tarefasConcluidas),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Botão limpar concluídas
          if (_tarefasConcluidas > 0 && _filtro != 'ativas')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InkWell(
                onTap: _limparConcluidas,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.pink.shade100,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cleaning_services, color: Colors.pink.shade700, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Limpar tarefas concluídas',
                        style: TextStyle(color: Colors.pink.shade700, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
          const SizedBox(height: 12),
          
          // Lista de tarefas
          Expanded(
            child: tarefasParaMostrar.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _filtro == 'concluidas' ? Icons.celebration : Icons.checklist,
                          size: 80,
                          color: Colors.pink.shade200,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _filtro == 'concluidas' 
                              ? 'Nenhuma tarefa concluída ainda!'
                              : _filtro == 'ativas'
                                  ? 'Todas as tarefas estão concluídas!'
                                  : 'Sua lista está vazia!',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.pink.shade300,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_tarefas.isEmpty)
                          Text(
                            'Adicione suas tarefas acima',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.pink.shade200,
                            ),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: tarefasParaMostrar.length,
                    itemBuilder: (context, index) {
                      final tarefa = tarefasParaMostrar[index];
                      return _buildTarefaCard(tarefa, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltroButton(String filtro, String label, IconData icon, int count) {
    final isSelected = _filtro == filtro;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filtro = filtro;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.pink.shade100 : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.pink.shade700 : Colors.grey.shade400,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.pink.shade700 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.pink.shade200 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.pink.shade800 : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTarefaCard(Tarefa tarefa, int filteredIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.shade100.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: GestureDetector(
          onTap: () => _alternarConcluida(filteredIndex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tarefa.concluida ? Colors.pink.shade400 : Colors.transparent,
              border: Border.all(
                color: tarefa.concluida ? Colors.pink.shade400 : Colors.pink.shade200,
                width: 2,
              ),
            ),
            child: tarefa.concluida
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        ),
        title: Text(
          tarefa.titulo,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: tarefa.concluida ? TextDecoration.lineThrough : null,
            decorationColor: Colors.pink.shade400,
            decorationThickness: 2,
            color: tarefa.concluida ? Colors.grey.shade500 : Colors.grey.shade800,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tarefa.concluida)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Pronto',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.pink.shade400, size: 20),
                onPressed: () => _removerTarefa(filteredIndex),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ),
          ],
        ),
        onTap: () => _alternarConcluida(filteredIndex),
      ),
    );
  }
}