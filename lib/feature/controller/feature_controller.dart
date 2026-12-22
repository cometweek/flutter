import 'package:flutter/foundation.dart';
import '../model/feature_model.dart';
import '../service/feature_service.dart';

class FeatureController extends ChangeNotifier {
  final FeatureService _service;

  FeatureController({FeatureService? service})
      : _service = service ?? FeatureService();

  FeatureModel _state = const FeatureModel();
  bool _isLoading = false;

  FeatureModel get state => _state;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _state = await _service.fetchInitialData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Treatment> treatmentsFor(FeatureItem f) => _service.treatmentsFor(f);

  void toggleFeature(String name, bool selected) {
    _state = _service.toggleFeature(_state, name, selected);
    notifyListeners();
  }

  /// 현재 필터로 보이는 피처만 일괄 선택/해제한다.
  void toggleVisible(bool selected) {
    final names = _state.visibleFeatures.map((f) => f.name).toSet();
    _state = _service.toggleAll(_state, names, selected);
    notifyListeners();
  }

  void setTreatment(String name, Treatment treatment) {
    _state = _service.setTreatment(_state, name, treatment);
    notifyListeners();
  }

  void setDataTypeFilter(DataType? type) {
    _state = _state.copyWith(dataTypeFilter: () => type);
    notifyListeners();
  }

  void setOnlyMissing(bool value) {
    _state = _state.copyWith(onlyMissing: value);
    notifyListeners();
  }

  void setOnlyOutlier(bool value) {
    _state = _state.copyWith(onlyOutlier: value);
    notifyListeners();
  }
}
