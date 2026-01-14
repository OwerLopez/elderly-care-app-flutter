import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../viewmodels/reminder_view_model.dart';

class SopaLetrasScreen extends StatefulWidget {
  const SopaLetrasScreen({super.key});

  @override
  State<SopaLetrasScreen> createState() => _SopaLetrasScreenState();
}

class _SopaLetrasScreenState extends State<SopaLetrasScreen> {
  final List<String> _palabras = ['SALUD', 'VIDA', 'AMOR', 'PAZ', 'FELIZ', 'MENTE', 'SOL'];
  final int _size = 8;
  late List<List<String>> _grid;
  Set<int> _letrasSeleccionadas = {};
  Set<String> _palabrasEncontradas = {};
  String _mensajeIncentivo = "¡Encuentra las palabras ocultas!";

  @override
  void initState() {
    super.initState();
    _generarJuego();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bienvenidaVoz();
    });
  }

  void _bienvenidaVoz() {
    final vm = context.read<CuidadoViewModel>();
    vm.hablar("¡Bienvenido a tu gimnasio mental! Entrenar tu mente te mantendrá ágil. ¿Podrás encontrar todas las palabras?");
  }

  void _generarJuego() {
    _grid = List.generate(_size, (_) => List.generate(_size, (_) => ''));
    final random = Random();
    
    for (var palabra in _palabras) {
      bool colocada = false;
      int intentos = 0;
      while (!colocada && intentos < 50) {
        intentos++;
        int row = random.nextInt(_size);
        int col = random.nextInt(_size - palabra.length + 1);
        
        bool puede = true;
        for (int i = 0; i < palabra.length; i++) {
          if (_grid[row][col + i] != '' && _grid[row][col + i] != palabra[i]) {
            puede = false;
            break;
          }
        }
        
        if (puede) {
          for (int i = 0; i < palabra.length; i++) {
            _grid[row][col + i] = palabra[i];
          }
          colocada = true;
        }
      }
    }
    
    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        if (_grid[r][c] == '') {
          _grid[r][c] = String.fromCharCode(random.nextInt(26) + 65);
        }
      }
    }
  }

  void _seleccionarLetra(int index) {
    setState(() {
      if (_letrasSeleccionadas.contains(index)) {
        _letrasSeleccionadas.remove(index);
      } else {
        _letrasSeleccionadas.add(index);
      }
    });
  }

  void _marcarComoEncontrada(String palabra) {
    if (!_palabrasEncontradas.contains(palabra)) {
      setState(() {
        _palabrasEncontradas.add(palabra);
        _mensajeIncentivo = "¡Excelente! Has encontrado $palabra ✨";
        _letrasSeleccionadas.clear();
      });
      final vm = context.read<CuidadoViewModel>();
      vm.hablar("¡Increíble! Encontraste $palabra. ¡Sigue así!");
      
      if (_palabrasEncontradas.length == _palabras.length) {
        vm.hablar("¡Felicidades! Has completado todo el gimnasio mental de hoy. Eres una persona muy brillante.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CuidadoViewModel>();
    final ac = vm.altoContraste;

    return Scaffold(
      backgroundColor: ac ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text('Gimnasio Mental', style: TextStyle(fontWeight: FontWeight.w900)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: ac ? Colors.white : Colors.purple.shade700,
      ),
      body: Container(
        decoration: ac ? null : BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _construirCabeceraIncentivo(ac),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _construirGrid(ac),
                ),
                const SizedBox(height: 24),
                _construirListaPalabras(ac),
                _construirBotonFinalizar(ac),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirCabeceraIncentivo(bool ac) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ac ? Colors.purple.shade900.withOpacity(0.3) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.purple.shade200, width: 2),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.purple,
            child: Icon(Icons.auto_awesome, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("ESTADO DEL DESAFÍO", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.purple, letterSpacing: 1.2)),
                Text(_mensajeIncentivo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirGrid(bool ac) {
    return Container(
      height: 380, // Tamaño fijo para que no se pierda en el scroll
      decoration: BoxDecoration(
        color: ac ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ac ? Colors.white24 : Colors.grey.shade100, width: 1),
      ),
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _size,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: _size * _size,
        itemBuilder: (context, index) {
          int r = index ~/ _size;
          int c = index % _size;
          bool seleccionada = _letrasSeleccionadas.contains(index);
          
          return GestureDetector(
            onTap: () => _seleccionarLetra(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: seleccionada ? Colors.purple : (ac ? Colors.black : Colors.purple.shade50),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: seleccionada ? Colors.white : (ac ? Colors.white10 : Colors.purple.shade100)),
              ),
              alignment: Alignment.center,
              child: Text(
                _grid[r][c],
                style: TextStyle(
                  fontSize: 22, // LETRAS MÁS GRANDES
                  fontWeight: FontWeight.w900,
                  color: seleccionada ? Colors.white : (ac ? Colors.white70 : Colors.purple.shade900),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _construirListaPalabras(bool ac) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("PALABRAS POR ENCONTRAR (TOCA PARA MARCAR):", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _palabras.map((p) {
              bool encontrada = _palabrasEncontradas.contains(p);
              return GestureDetector(
                onTap: () => _marcarComoEncontrada(p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: encontrada ? Colors.green : (ac ? Colors.grey.shade900 : Colors.white),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: encontrada ? Colors.green : Colors.purple.shade200, width: 2),
                  ),
                  child: Text(
                    p,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: encontrada ? Colors.white : (ac ? Colors.white70 : Colors.purple.shade700),
                      decoration: encontrada ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _construirBotonFinalizar(bool ac) {
    bool completo = _palabrasEncontradas.length == _palabras.length;
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 70),
          backgroundColor: completo ? Colors.green : Colors.purple,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        child: Text(
          completo ? "¡FELICIDADES! 🎉" : "SALIR",
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.white),
        ),
      ),
    );
  }
}
