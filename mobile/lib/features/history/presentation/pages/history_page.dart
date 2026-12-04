import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/api_service.dart';
import '../../../../shared/models/estimation_model.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<EstimationResult>? _estimations;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final response = await getIt<ApiService>().get('/estimations/user/me');
      final list = (response.data as List<dynamic>)
          .map((e) => EstimationResult.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() { _estimations = list; _loading = false; });
    } on DioException catch (e) {
      setState(() {
        _error = e.message ?? 'Erreur réseau';
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes estimations'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: Builder(builder: (context) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Erreur: $_error'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _load, child: const Text('Réessayer')),
              ],
            ),
          );
        }
        final list = _estimations ?? [];
        if (list.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('Aucune estimation pour l\'instant.\nPrenez une photo pour commencer.',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final e = list[i];
            final date = e.createdAt.isNotEmpty ? e.createdAt.substring(0, 10) : '—';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.red.shade50,
                  child: const Icon(Icons.directions_car, color: Colors.red),
                ),
                title: Text('${e.lines.length} pièce(s) endommagée(s)',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('$date  •  ${e.lines.map((l) => l.partName).join(', ')}',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${e.totalNew.toStringAsFixed(0)} DH',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                    Text('occ: ${e.totalUsed.toStringAsFixed(0)} DH',
                        style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
                  ],
                ),
                onTap: () => _showDetail(context, e),
              ),
            );
          },
        );
      }),
    );
  }

  void _showDetail(BuildContext context, EstimationResult e) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Détail estimation', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...e.lines.map((l) => ListTile(
                  dense: true,
                  title: Text(l.partName),
                  trailing: Text('N: ${l.priceNew.toStringAsFixed(0)} / Occ: ${l.priceUsed.toStringAsFixed(0)} DH'),
                )),
            const Divider(),
            ListTile(
              dense: true,
              title: const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: Text('N: ${e.totalNew.toStringAsFixed(0)} / Occ: ${e.totalUsed.toStringAsFixed(0)} DH',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
