import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart' show ApiException;
import '../../core/file_pick.dart';
import '../../core/retry_view.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import '../library/library_screen.dart' show pdfViewBuilderProvider;

final myCertificatesProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/me/certificates'));

final _certPdfProvider = FutureProvider.autoDispose.family<Uint8List, int>((ref, id) async {
  try {
    final res = await ref.watch(apiProvider).dio.get<List<int>>('/me/certificates/$id/pdf', options: Options(responseType: ResponseType.bytes));
    return Uint8List.fromList(res.data!);
  } on DioException catch (e) {
    // Не «немає мережі», а справжній статус сервера: 404 = такого сертифіката немає.
    final status = e.response?.statusCode ?? 0;
    throw ApiException(status, status == 0 ? 'network' : 'http_$status');
  }
});

/// PDF сертификата: загружается с сервера по запросу и не кэшируется на устройстве.
class CertificateScreen extends ConsumerWidget {
  const CertificateScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final pdf = ref.watch(_certPdfProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.certificateTitle),
        actions: [
          // Зберегти можна лише власний сертифікат: PDF уже завантажено, кнопка з'являється після завантаження.
          if (pdf.hasValue)
            IconButton(
              key: const Key('certificate:save'),
              tooltip: l.certificateSave,
              icon: const Icon(Icons.download),
              onPressed: () => _save(context, ref, pdf.requireValue),
            ),
        ],
      ),
      body: pdf.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_certPdfProvider(id))),
        data: (b) => ref.watch(pdfViewBuilderProvider)(b, 'certificate-$id.pdf'),
      ),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref, Uint8List bytes) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ref.read(fileSaveProvider)('certificate-$id.pdf', bytes, 'application/pdf');
      if (saved) messenger.showSnackBar(SnackBar(content: Text(l.certificateSaved)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.certificateSaveFailed)));
    }
  }
}
