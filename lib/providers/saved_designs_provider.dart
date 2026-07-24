import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/saved_design.dart';

class SavedDesignsNotifier extends StateNotifier<List<SavedDesign>> {
  SavedDesignsNotifier() : super(const []);

  void addDesign(SavedDesign design) {
    state = [design, ...state];
  }

  void removeDesign(String id) {
    state = state.where((d) => d.id != id).toList();
  }
}

final savedDesignsProvider =
    StateNotifierProvider<SavedDesignsNotifier, List<SavedDesign>>(
  (ref) => SavedDesignsNotifier(),
);
