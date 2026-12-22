import '../model/feature_model.dart';

class FeatureService {
  Future<FeatureModel> fetchInitialData() async {
    // TODO: 백엔드 API에서 데이터셋 프로파일(피처 메타데이터)을 받아오도록 교체
    return const FeatureModel(totalRows: 891, features: _sampleFeatures);
  }

  FeatureModel toggleFeature(FeatureModel current, String name, bool selected) {
    return current.copyWith(
      features: [
        for (final f in current.features)
          f.name == name ? f.copyWith(selected: selected) : f,
      ],
    );
  }

  /// [names]에 해당하는 피처의 사용 여부를 한꺼번에 바꾼다.
  FeatureModel toggleAll(
      FeatureModel current, Set<String> names, bool selected) {
    return current.copyWith(
      features: [
        for (final f in current.features)
          names.contains(f.name) ? f.copyWith(selected: selected) : f,
      ],
    );
  }

  FeatureModel setTreatment(
      FeatureModel current, String name, Treatment treatment) {
    return current.copyWith(
      features: [
        for (final f in current.features)
          f.name == name ? f.copyWith(treatment: treatment) : f,
      ],
    );
  }

  /// 데이터 타입에 맞는 처리 방법만 셀렉트에 보여준다.
  List<Treatment> treatmentsFor(FeatureItem f) {
    const common = [Treatment.undecided, Treatment.keep, Treatment.drop];
    switch (f.dataType) {
      case DataType.numeric:
        return [
          ...common,
          Treatment.fillMean,
          Treatment.fillMedian,
          Treatment.standardize,
          Treatment.clipOutlier,
          Treatment.logTransform,
          Treatment.binning,
        ];
      case DataType.categorical:
        return [
          ...common,
          Treatment.fillMode,
          Treatment.oneHot,
          Treatment.labelEncode,
        ];
      case DataType.text:
        return [...common, Treatment.labelEncode];
      case DataType.datetime:
        return [...common, Treatment.binning];
    }
  }
}

// 샘플 데이터셋(타이타닉) 프로파일. 백엔드 연결 전까지 화면 확인용.
const _sampleFeatures = [
  FeatureItem(
      name: 'PassengerId',
      koreanName: '승객 번호',
      dataType: DataType.numeric,
      scale: Scale.nominal,
      selected: false,
      treatment: Treatment.drop),
  FeatureItem(
      name: 'Pclass',
      koreanName: '객실 등급',
      dataType: DataType.categorical,
      scale: Scale.ordinal),
  FeatureItem(
      name: 'Name',
      koreanName: '이름',
      dataType: DataType.text,
      scale: Scale.nominal),
  FeatureItem(
      name: 'Sex',
      koreanName: '성별',
      dataType: DataType.categorical,
      scale: Scale.nominal),
  FeatureItem(
      name: 'Age',
      koreanName: '나이',
      dataType: DataType.numeric,
      scale: Scale.ratio,
      missingCount: 177,
      outlierCount: 11),
  FeatureItem(
      name: 'SibSp',
      koreanName: '형제·배우자 수',
      dataType: DataType.numeric,
      scale: Scale.ratio,
      outlierCount: 46),
  FeatureItem(
      name: 'Parch',
      koreanName: '부모·자녀 수',
      dataType: DataType.numeric,
      scale: Scale.ratio,
      outlierCount: 213),
  FeatureItem(
      name: 'Ticket',
      koreanName: '티켓 번호',
      dataType: DataType.text,
      scale: Scale.nominal),
  FeatureItem(
      name: 'Fare',
      koreanName: '운임',
      dataType: DataType.numeric,
      scale: Scale.ratio,
      outlierCount: 116),
  FeatureItem(
      name: 'Cabin',
      koreanName: '객실 번호',
      dataType: DataType.text,
      scale: Scale.nominal,
      missingCount: 687),
  FeatureItem(
      name: 'Embarked',
      koreanName: '승선 항구',
      dataType: DataType.categorical,
      scale: Scale.nominal,
      missingCount: 2),
];
