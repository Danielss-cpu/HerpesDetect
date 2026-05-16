// lib/services/history_service.dart
class HistoryItem {
  final String imagePath;
  final DateTime createdAt;
  final String summary;

  HistoryItem({
    required this.imagePath,
    required this.createdAt,
    required this.summary,
  });
}

class HistoryService {
  HistoryService._();

  static final HistoryService instance = HistoryService._();

  final List<HistoryItem> _items = [];

  List<HistoryItem> get items => List.unmodifiable(_items);

  void addItem({required String imagePath, required String summary}) {
    _items.insert(
      0,
      HistoryItem(
        imagePath: imagePath,
        createdAt: DateTime.now(),
        summary: summary,
      ),
    );
  }

  bool get hasItems => _items.isNotEmpty;
}
