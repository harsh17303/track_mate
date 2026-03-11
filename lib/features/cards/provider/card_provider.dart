import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../shared/models/card_model.dart';
import '../data/card_repository.dart';

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepository();
});

final cardProvider = StateNotifierProvider<CardNotifier, List<CardModel>>((
  ref,
) {
  final repository = ref.watch(cardRepositoryProvider);
  return CardNotifier(repository);
});

class CardNotifier extends StateNotifier<List<CardModel>> {
  final CardRepository _repository;

  CardNotifier(this._repository) : super([]) {
    loadCards();
  }

  void loadCards() {
    state = _repository.getActiveCards();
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
    final card = await _repository.addCard(
      title: title,
      description: description,
      category: category,
      colorHex: colorHex,
      icon: icon,
      lifecycleType: lifecycleType,
      startDate: startDate,
      endDate: endDate,
    );
    loadCards();
    return card;
  }

  Future<void> updateCard(CardModel card) async {
    await _repository.updateCard(card);
    loadCards();
  }

  Future<void> deleteCard(String id) async {
    await _repository.deleteCard(id);
    loadCards();
  }

  Future<void> toggleCardActive(String id) async {
    final card = _repository.getCardById(id);
    if (card != null) {
      card.isActive = !card.isActive;
      await _repository.updateCard(card);
      loadCards();
    }
  }
}
