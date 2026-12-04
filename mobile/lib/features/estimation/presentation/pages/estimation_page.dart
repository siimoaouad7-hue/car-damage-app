import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../bloc/estimation_bloc.dart';
import '../bloc/estimation_event.dart';
import '../bloc/estimation_state.dart';
import '../../../../core/di/injection.dart';
import '../../../../shared/models/estimation_model.dart';

class EstimationPage extends StatelessWidget {
  const EstimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EstimationBloc>(),
      child: const _EstimationView(),
    );
  }
}

class _EstimationView extends StatefulWidget {
  const _EstimationView();

  @override
  State<_EstimationView> createState() => _EstimationViewState();
}

class _EstimationViewState extends State<_EstimationView> {
  File? _selectedImage;
  final _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
      if (mounted) {
        context.read<EstimationBloc>().add(AnalyzeImageRequested(_selectedImage!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estimation dégâts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _selectedImage = null);
              context.read<EstimationBloc>().add(ResetEstimation());
            },
          ),
        ],
      ),
      body: BlocBuilder<EstimationBloc, EstimationState>(
        builder: (context, state) {
          if (state is EstimationLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyse en cours…'),
                ],
              ),
            );
          }

          if (state is EstimationSuccess) {
            return _ResultView(result: state.result, image: _selectedImage);
          }

          if (state is EstimationFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _selectedImage = null);
                        context.read<EstimationBloc>().add(ResetEstimation());
                      },
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          // État initial — sélection de photo
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_selectedImage != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_selectedImage!, height: 220, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 16),
                ] else ...[
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('Prenez ou choisissez une photo du véhicule endommagé',
                            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Prendre une photo'),
                  onPressed: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Choisir depuis la galerie'),
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final EstimationResult result;
  final File? image;

  const _ResultView({required this.result, this.image});

  Color _severityColor(String severity) {
    switch (severity) {
      case 'severe': return Colors.red;
      case 'moderate': return Colors.orange;
      default: return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(image!, height: 200, fit: BoxFit.cover),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Total Neuf',
                value: '${result.totalNew.toStringAsFixed(0)} DH',
                color: Colors.red.shade50,
                textColor: Colors.red.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Total Occasion',
                value: '${result.totalUsed.toStringAsFixed(0)} DH',
                color: Colors.green.shade50,
                textColor: Colors.green.shade700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Dégâts détectés', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (result.lines.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucun dégât détecté sur cette photo.'),
            ),
          )
        else
          ...result.lines.map((line) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _severityColor(line.damage.severity).withOpacity(0.1),
                    child: Icon(Icons.build_outlined, color: _severityColor(line.damage.severity)),
                  ),
                  title: Text(line.partName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    'Sévérité: ${line.damage.severity} • Conf: ${(line.damage.confidence * 100).toStringAsFixed(0)}%',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('N: ${line.priceNew.toStringAsFixed(0)} DH',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                      Text('Occ: ${line.priceUsed.toStringAsFixed(0)} DH',
                          style: TextStyle(color: Colors.green.shade700)),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color textColor;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textColor, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
