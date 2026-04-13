import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import 'historial_screen.dart';
import 'login_screen.dart';

class MarcajeScreen extends StatefulWidget {
  const MarcajeScreen({super.key});

  @override
  State<MarcajeScreen> createState() => _MarcajeScreenState();
}

class _MarcajeScreenState extends State<MarcajeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _marcaje;
  bool _loading = true;
  bool _marking = false;

  @override
  void initState() {
    super.initState();
    _startClock();
    _loadData();
  }

  void _startClock() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      _user = await ApiService.getUser();
      _marcaje = await ApiService.getMarcajeHoy();
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _marcar(String tipo) async {
    setState(() => _marking = true);
    try {
      final result = await ApiService.marcar(tipo);
      setState(() => _marcaje = result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_labelTipo(tipo)} registrado: ${result[tipo]}'),
            backgroundColor: _colorTipo(tipo),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _marking = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  String _labelTipo(String tipo) {
    switch (tipo) {
      case 'entrada': return 'Entrada';
      case 'almuerzo': return 'Almuerzo';
      case 'fin_almuerzo': return 'Fin Almuerzo';
      case 'salida': return 'Salida';
      default: return tipo;
    }
  }

  Color _colorTipo(String tipo) {
    switch (tipo) {
      case 'entrada': return const Color(0xFF1565C0);
      case 'almuerzo': return const Color(0xFF00ACC1);
      case 'fin_almuerzo': return const Color(0xFFF9A825);
      case 'salida': return const Color(0xFFC62828);
      default: return Colors.grey;
    }
  }

  bool _yaRegistrado(String tipo) => _marcaje?[tipo] != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('dd/MM/yyyy').format(_now);
    final hora = DateFormat('HH:mm:ss').format(_now);
    final nombre = _user?['name'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fundación David Brandt'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistorialScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Salir',
            onPressed: _logout,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D47A1), Color(0xFF4B0082)],
          ),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // Card principal
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Nombre
                            Text(
                              nombre,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A2E),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              fecha,
                              style: const TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                            const SizedBox(height: 24),

                            // Reloj
                            Text(
                              hora,
                              style: const TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.w300,
                                color: Color(0xFF1A1A2E),
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Botones de marcaje
                            Row(
                              children: [
                                _MarcajeButton(
                                  label: 'Entrada',
                                  color: const Color(0xFF1565C0),
                                  done: _yaRegistrado('entrada'),
                                  loading: _marking,
                                  onTap: () => _marcar('entrada'),
                                ),
                                const SizedBox(width: 8),
                                _MarcajeButton(
                                  label: 'Almuerzo',
                                  color: const Color(0xFF00ACC1),
                                  done: _yaRegistrado('almuerzo'),
                                  loading: _marking,
                                  onTap: () => _marcar('almuerzo'),
                                ),
                                const SizedBox(width: 8),
                                _MarcajeButton(
                                  label: 'Fin\nAlmuerzo',
                                  color: const Color(0xFFF9A825),
                                  done: _yaRegistrado('fin_almuerzo'),
                                  loading: _marking,
                                  onTap: () => _marcar('fin_almuerzo'),
                                ),
                                const SizedBox(width: 8),
                                _MarcajeButton(
                                  label: 'Salida',
                                  color: const Color(0xFFC62828),
                                  done: _yaRegistrado('salida'),
                                  loading: _marking,
                                  onTap: () => _marcar('salida'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Registro de horas
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _TimeLabel(label: 'Entrada', value: _marcaje?['entrada']),
                                _TimeLabel(label: 'Almuerzo', value: _marcaje?['almuerzo']),
                                _TimeLabel(label: 'Fin Almuerzo', value: _marcaje?['fin_almuerzo']),
                                _TimeLabel(label: 'Salida', value: _marcaje?['salida']),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Botón historial
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const HistorialScreen()),
                        ),
                        icon: const Icon(Icons.history, color: Colors.white),
                        label: const Text('Ver mi historial', style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _MarcajeButton extends StatelessWidget {
  const _MarcajeButton({
    required this.label,
    required this.color,
    required this.done,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool done;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: (done || loading) ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 72,
          decoration: BoxDecoration(
            color: done ? color.withOpacity(0.4) : color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: done
                ? []
                : [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Center(
            child: done
                ? const Icon(Icons.check, color: Colors.white, size: 28)
                : Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _TimeLabel extends StatelessWidget {
  const _TimeLabel({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final display = value != null
        ? value!.substring(0, 5) // HH:mm
        : '--:--';

    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          display,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: value != null ? const Color(0xFF0D47A1) : Colors.grey,
          ),
        ),
      ],
    );
  }
}
