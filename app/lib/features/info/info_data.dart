import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/models.dart';
import '../../core/locale.dart';
import '../../core/session.dart';

/// `GET /pages` — I05 ro‘yxati.
final pagesListProvider = FutureProvider.autoDispose<PagesList>((ref) async {
  return PagesList.fromJson(await ref.read(apiProvider).get('/pages') as Map<String, dynamic>);
});

/// `GET /pages/{slug}?lang=` — S37.
final pageDocProvider = FutureProvider.autoDispose.family<PageDoc, String>((ref, slug) async {
  final lang = ref.watch(localeProvider).languageCode;
  return PageDoc.fromJson(await ref.read(apiProvider).get('/pages/${Uri.encodeComponent(slug)}', query: {'lang': lang}) as Map<String, dynamic>);
});

const pageGroups = ['help', 'docs', 'company'];
