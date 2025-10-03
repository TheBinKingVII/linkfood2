import 'package:flutter/foundation.dart';
import 'package:linkfood/models/meal_model.dart';
import 'package:linkfood/service/api/api_services.dart';

class MealController extends ChangeNotifier {
  final ApiServices _api;
  MealController(this._api);

  Meal? _meal;
  Meal? get meal => _meal;
  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;

  Future<void> fetchByName(String name) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _meal = await _api.getMealByName(name);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
