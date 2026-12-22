import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart' show ApiException;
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
    return Scaffold(
      appBar: AppBar(title: Text(l.certificateTitle)),
      body: ref.watch(_certPdfProvider(id)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_certPdfProvider(id))),
            data: (b) => ref.watch(pdfViewBuilderProvider)(b, 'certificate-$id.pdf'),
          ),
    );
  }
}
