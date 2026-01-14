import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'salud_screen.dart';
import 'perfil_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _indiceSeleccionado = 0;

  final List<Widget> _pantallas = [
    const HomeScreen(),
    const SaludScreen(),
    const HistoryScreen(),
    const PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: IndexedStack(
        index: _indiceSeleccionado,
        children: _pantallas,
      ),
      bottomNavigationBar: Container(
        height: 85,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade900 : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black54 : Colors.blue.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          border: Border(
            top: BorderSide(color: isDark ? Colors.white12 : Colors.grey.shade100, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _construirBotonNavPremium(0, Icons.grid_view_rounded, 'Inicio', isDark),
            _construirBotonNavPremium(1, Icons.favorite_rounded, 'Salud', isDark),
            _construirBotonNavPremium(2, Icons.analytics_rounded, 'Agenda', isDark),
            _construirBotonNavPremium(3, Icons.person_rounded, 'Perfil', isDark),
          ],
        ),
      ),
    );
  }

  Widget _construirBotonNavPremium(int index, IconData icon, String label, bool isDark) {
    bool isSelected = _indiceSeleccionado == index;
    Color colorActivo = isDark ? Colors.cyanAccent : Colors.blue.shade700;
    
    return Expanded(
      child: InkWell(
        onTap: () {
          if (_indiceSeleccionado != index) {
            setState(() => _indiceSeleccionado = index);
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? colorActivo.withOpacity(0.15) : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon, 
                color: isSelected ? colorActivo : (isDark ? Colors.white38 : Colors.blueGrey.shade200),
                size: isSelected ? 30 : 26,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isSelected ? 1.0 : 0.0,
                child: Text(
                  label, 
                  style: TextStyle(
                    color: colorActivo, 
                    fontSize: 10, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.1
                  )
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
