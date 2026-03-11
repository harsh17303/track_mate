import 'package:uuid/uuid.dart';
import '../../../core/database/hive_service.dart';
import '../../../shared/models/card_model.dart';

class CardRepository {
  final _uuid = const Uuid();

  List<CardModel> getAllCards() {
    return HiveService.cards.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  CardModel? getCardById(String id) {
    return HiveService.cards.values.cast<CardModel?>().firstWhere(
      (c) => c?.id == id,
      orElse: () => null,
    );
  }

  Future<CardModel> addCard({
    required String title,
    String description = '',
    String category = 'General',
    String colorHex = '#7C3AED',
    String icon = 'star',
    LifecycleType lifecycleType = LifecycleType.daily,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final card = CardModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      category: category,
      colorHex: colorHex,
      icon: icon,
      lifecycleType: lifecycleType,
      startDate: startDate,
      endDate: endDate,
    );
    await HiveService.cards.put(card.id, card);
    return card;
  }

  Future<void> updateCard(CardModel card) async {
    await HiveService.cards.put(card.id, card);
  }

  Future<void> deleteCard(String id) async {
    await HiveService.cards.delete(id);
  }

  List<CardModel> getActiveCards() {
    return getAllCards().where((c) => c.isActive).toList();
  }
}
