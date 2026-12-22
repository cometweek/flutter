/// 피처의 데이터 타입.
enum DataType {
  numeric('수치형'),
  categorical('범주형'),
  text('텍스트'),
  datetime('날짜');

  const DataType(this.label);
  final String label;
}

/// 측정 척도.
enum Scale {
  nominal('명목'),
  ordinal('서열'),
  interval('등간'),
  ratio('비율');

  const Scale(this.label);
  final String label;
}

/// 사람이 결정하는 처리 방법.
enum Treatment {
  undecided('미정'),
  keep('그대로 사용'),
  drop('제거'),
  fillMean('평균으로 대체'),
  fillMedian('중앙값으로 대체'),
  fillMode('최빈값으로 대체'),
  oneHot('원-핫 인코딩'),
  labelEncode('라벨 인코딩'),
  standardize('표준화'),
  clipOutlier('이상치 클리핑'),
  logTransform('로그 변환'),
  binning('구간화');

  const Treatment(this.label);
  final String label;
}

/// 피처 한 개(테이블의 한 행).
class FeatureItem {
  final String name; // 영어 원본 컬럼명
  final String koreanName;
  final DataType dataType;
  final Scale scale;
  final int missingCount;
  final int outlierCount;
  final bool selected;
  final Treatment treatment;

  const FeatureItem({
    required this.name,
    required this.koreanName,
    required this.dataType,
    required this.scale,
    this.missingCount = 0,
    this.outlierCount = 0,
    this.selected = true,
    this.treatment = Treatment.undecided,
  });

  /// "한글(영어)" 형태의 표시명.
  String get displayName => '$koreanName($name)';

  bool get hasMissing => missingCount > 0;
  bool get hasOutlier => outlierCount > 0;

  FeatureItem copyWith({bool? selected, Treatment? treatment}) {
    return FeatureItem(
      name: name,
      koreanName: koreanName,
      dataType: dataType,
      scale: scale,
      missingCount: missingCount,
      outlierCount: outlierCount,
      selected: selected ?? this.selected,
      treatment: treatment ?? this.treatment,
    );
  }
}

/// 피처 엔지니어링 화면 상태.
class FeatureModel {
  final String title;
  final int totalRows;
  final List<FeatureItem> features;

  /// null이면 전체 데이터 타입을 보여준다.
  final DataType? dataTypeFilter;
  final bool onlyMissing;
  final bool onlyOutlier;

  const FeatureModel({
    this.title = '피처 엔지니어링',
    this.totalRows = 0,
    this.features = const [],
    this.dataTypeFilter,
    this.onlyMissing = false,
    this.onlyOutlier = false,
  });

  /// 필터를 적용한 피처 목록.
  List<FeatureItem> get visibleFeatures => features.where((f) {
        if (dataTypeFilter != null && f.dataType != dataTypeFilter) {
          return false;
        }
        if (onlyMissing && !f.hasMissing) return false;
        if (onlyOutlier && !f.hasOutlier) return false;
        return true;
      }).toList();

  int get selectedCount => features.where((f) => f.selected).length;

  int get undecidedCount => features
      .where((f) => f.selected && f.treatment == Treatment.undecided)
      .length;

  FeatureModel copyWith({
    String? title,
    int? totalRows,
    List<FeatureItem>? features,
    DataType? Function()? dataTypeFilter,
    bool? onlyMissing,
    bool? onlyOutlier,
  }) {
    return FeatureModel(
      title: title ?? this.title,
      totalRows: totalRows ?? this.totalRows,
      features: features ?? this.features,
      dataTypeFilter:
          dataTypeFilter != null ? dataTypeFilter() : this.dataTypeFilter,
      onlyMissing: onlyMissing ?? this.onlyMissing,
      onlyOutlier: onlyOutlier ?? this.onlyOutlier,
    );
  }
}
