import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/features/chat/domain/entities/chat_message.dart';
import 'package:car_damage_app/features/chat/domain/repositories/chat_repository.dart';
import 'package:car_damage_app/features/chat/domain/usecases/send_chat_message.dart';
import 'package:car_damage_app/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:car_damage_app/features/chat/presentation/pages/chat_page.dart';
import 'package:car_damage_app/features/estimation/domain/entities/estimation.dart';
import 'package:car_damage_app/features/estimation/domain/repositories/estimation_repository.dart';
import 'package:car_damage_app/features/estimation/domain/usecases/get_my_estimations.dart';
import 'package:car_damage_app/features/history/presentation/cubit/history_cubit.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements ChatRepository, EstimationRepository {
  @override
  Future<ChatMessage> send({required String message, required List<ChatMessage> history, String? estimationId, String language = 'fr'}) async =>
      const ChatMessage(role: ChatRole.assistant, content: 'Prenez de l\'occasion pour le phare.');
  @override
  Future<List<Estimation>> myEstimations() async => const [
        Estimation(id: 'e', imageUrl: '', totalNew: 2500, totalUsed: 800, createdAt: null, lines: [
          EstimationLine(
            partName: 'Phare avant',
            damage: DetectedDamage(partLabel: 'headlight', confidence: 0.9, severity: DamageSeverity.severe),
            priceNew: 2500,
            priceUsed: 800,
          ),
        ]),
      ];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  testWidgets('assistant : rappel de l\'estimation, suggestion envoyée, micro « bientôt »', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final r = _Repo();
    getIt.registerFactory(() => ChatCubit(SendChatMessage(r)));
    addTearDown(getIt.reset);
    await t.pumpWidget(BlocProvider(
      create: (_) => HistoryCubit(GetMyEstimations(r))..load(),
      child: MaterialApp(
        theme: MsTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: ChatPage()),
      ),
    ));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Votre dernière estimation'), findsOneWidget);
    expect(find.text('Phare avant'), findsOneWidget);

    await t.tap(find.text('Neuf ou occasion : que choisir ?'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Neuf ou occasion : que choisir ?'), findsOneWidget); // bulle du client
    expect(find.text('Prenez de l\'occasion pour le phare.'), findsOneWidget);

    await t.tap(find.byTooltip('Message vocal'));
    await t.pump();
    expect(find.text('Le micro arrive bientôt.'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });
}
