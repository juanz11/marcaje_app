import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List<dynamic> _registros = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getHistorial();
      setState(() => _registros = data['data'] ?? []);
    } catch (_) {}
    setState(() => _loading = false);
  }

  String _formatTime(String? t) => t != null ? t.substring(0, 5) : '--:--';

  String _formatFecha(String? f) {
    if (f == null) return '';
    try {
      final d = DateTime.parse(f);
      return DateFormat('dd/MM/yyyy').format(d);
    } catch (_) {
      return f;
    }
  }

  String _calcHoras(Map m) {
    if (m['entrada'] == null || m['salida'] == null) return '—';
    try {
      final entrada = _parseTime(m['entrada']);
      final salida = _parseTime(m['salida']);
      var mins = salida.difference(entrada).inMinutes;
      if (m['almuerzo'] != null && m['fin_almuerzo'] != null) {
        final alm = _parseTime(m['almuerzo']);
        final fin = _parseTime(m['fin_almuerzo']);
        mins -= fin.difference(alm).inMinutes;
      }
      final h = mins ~/ 60;
      final min = mins % 60;
      return '${h}h ${min}m';
    } catch (_) {
      return '—';
    }
  }

  DateTime _parseTime(String t) {
    final parts = t.split(':');
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day,
        int.parse(parts[0]), int.parse(parts[1]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Historial'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D47A1), Color(0xFF4B0082)],
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : _registros.isEmpty
                ? const Center(
                    child: Text('No hay registros', style: TextStyle(color: Colors.white70)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _registros.length,
                    itemBuilder: (context, i) {
                      final r = _registros[i] as Map;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatFecha(r['fecha']),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xFF0D47A1),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0D47A1).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _calcHoras(r),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0D47A1),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _HistorialTime(
                                  label: 'Entrada',
                                  value: _formatTime(r['entrada']),
                                  color: const Color(0xFF1565C0),
                                ),
                                _HistorialTime(
                                  label: 'Almuerzo',
                                  value: _formatTime(r['almuerzo']),
                                  color: const Color(0xFF00ACC1),
                                ),
                                _HistorialTime(
                                  label: 'Fin Alm.',
                                  value: _formatTime(r['fin_almuerzo']),
                                  color: const Color(0xFFF9A825),
                                ),
                                _HistorialTime(
                                  label: 'Salida',
                                  value: _formatTime(r['salida']),
                                  color: const Color(0xFFC62828),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _HistorialTime extends StatelessWidget {
  const _HistorialTime({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != '--:--';
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: hasValue ? color.withOpacity(0.15) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: hasValue ? color : Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
