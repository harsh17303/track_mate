import 'package:uuid/uuid.dart';
import '../../../core/database/hive_service.dart';
import '../../../shared/models/link_model.dart';

class LinkRepository {
  final _uuid = const Uuid();

  List<LinkModel> getAllLinks() {
    return HiveService.links.values.toList();
  }

  List<LinkModel> getLinksBySource(String sourceId) {
    return HiveService.links.values
        .where((l) => l.sourceId == sourceId)
        .toList();
  }

  List<LinkModel> getEnabledLinksBySource(String sourceId) {
    return HiveService.links.values
        .where((l) => l.sourceId == sourceId && l.isEnabled)
        .toList();
  }

  Future<LinkModel> addLink({
    required String sourceId,
    required String targetId,
    LinkType type = LinkType.taskToTask,
  }) async {
    final link = LinkModel(
      id: _uuid.v4(),
      sourceId: sourceId,
      targetId: targetId,
      type: type,
    );
    await HiveService.links.put(link.id, link);
    return link;
  }

  Future<void> toggleLink(String id) async {
    final link = HiveService.links.values.cast<LinkModel?>().firstWhere(
      (l) => l?.id == id,
      orElse: () => null,
    );
    if (link != null) {
      link.isEnabled = !link.isEnabled;
      await link.save();
    }
  }

  Future<void> deleteLink(String id) async {
    await HiveService.links.delete(id);
  }
}
