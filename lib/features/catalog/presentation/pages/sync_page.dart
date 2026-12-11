import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/error_view.dart';
import '../../domain/catalog_repository.dart';
import '../catalog_controller.dart';

/// - Primera vez ([canCancel] = false): se muestra hasta que termina la descarga.
/// - Al actualizar ([canCancel] = true): se puede cancelar y se cierra al terminar.
class SyncPage extends StatefulWidget {
  final bool canCancel;

  const SyncPage({super.key, this.canCancel = false});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  double _progress = 0;
  String _message = 'Preparando descarga...';
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final controller = context.read<CatalogController>();
    setState(() {
      _error = null;
      _progress = 0;
      _message = 'Preparando descarga...';
    });

    try {
      await controller.sync(onProgress: (p) {
        if (!mounted) return;
        setState(() {
          _progress = p.fraction;
          _message = p.message;
        });
      });
      if (mounted && widget.canCancel) Navigator.of(context).pop();
    } on CatalogSyncException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Ocurrió un error inesperado';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: widget.canCancel ? AppBar(title: const Text('Actualizar datos')) : null,
      body: SafeArea(
        child: _error != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ErrorView(message: _error!, onRetry: _start),
                  if (widget.canCancel)
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar y seguir con los datos actuales'),
                    ),
                ],
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_download_outlined, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          'Descargando el catálogo',
                          style: textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Solo hace falta conexión esta vez. Después podrás usar la app sin internet.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 32),
                        LinearProgressIndicator(value: _progress, minHeight: 8),
                        const SizedBox(height: 12),
                        Text(_message, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
