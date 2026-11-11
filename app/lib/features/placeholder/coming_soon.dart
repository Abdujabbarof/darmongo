import 'package:flutter/material.dart';

import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';

/// Vaqtinchalik ekran — keyingi bosqichlarda quriladigan bo‘limlar uchun (katalog, savat, kabinet).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, this.icon = 'grid', this.showBack = true});

  final String title;
  final String icon;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      appBar: showBack ? InnerAppBar(title: title) : null,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!showBack)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Semantics(header: true, child: Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
              ),
            Expanded(child: FullState(icon: icon, title: title, text: l.appComingSoon)),
          ],
        ),
      ),
    );
  }
}
