import 'package:flutter/material.dart';
import '../controller/feature_controller.dart';
import '../model/feature_model.dart';

class FeaturePage extends StatefulWidget {
  const FeaturePage({super.key, this.controller});

  /// 테스트에서 주입할 수 있도록 선택적으로 받는다.
  final FeatureController? controller;

  @override
  State<FeaturePage> createState() => _FeaturePageState();
}

class _FeaturePageState extends State<FeaturePage> {
  late final FeatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = (widget.controller ?? FeatureController())..initialize();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('피처 엔지니어링')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final state = _controller.state;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FilterBar(controller: _controller),
              _Summary(state: state),
              const Divider(height: 1),
              Expanded(child: _FeatureTable(controller: _controller)),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});
  final FeatureController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('전체'),
            selected: state.dataTypeFilter == null,
            onSelected: (_) => controller.setDataTypeFilter(null),
          ),
          for (final t in DataType.values)
            ChoiceChip(
              label: Text(t.label),
              selected: state.dataTypeFilter == t,
              onSelected: (_) => controller.setDataTypeFilter(t),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('결측치 있음'),
            selected: state.onlyMissing,
            onSelected: controller.setOnlyMissing,
          ),
          FilterChip(
            label: const Text('아웃라이어 있음'),
            selected: state.onlyOutlier,
            onSelected: controller.setOnlyOutlier,
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});
  final FeatureModel state;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        '행 ${state.totalRows}개 · 피처 ${state.features.length}개 중 '
        '${state.selectedCount}개 사용 · 처리방법 미정 ${state.undecidedCount}개 · '
        '표시 ${state.visibleFeatures.length}개',
        style: style,
      ),
    );
  }
}

class _FeatureTable extends StatelessWidget {
  const _FeatureTable({required this.controller});
  final FeatureController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final rows = state.visibleFeatures;
    if (rows.isEmpty) {
      return const Center(child: Text('조건에 맞는 피처가 없습니다.'));
    }
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: true,
          onSelectAll: (v) => controller.toggleVisible(v ?? false),
          columns: const [
            DataColumn(label: Text('피처')),
            DataColumn(label: Text('데이터타입')),
            DataColumn(label: Text('스케일')),
            DataColumn(label: Text('결측치'), numeric: true),
            DataColumn(label: Text('아웃라이어'), numeric: true),
            DataColumn(label: Text('처리방법')),
          ],
          rows: [
            for (final f in rows)
              DataRow(
                selected: f.selected,
                onSelectChanged: (v) =>
                    controller.toggleFeature(f.name, v ?? false),
                cells: [
                  DataCell(Text(f.displayName)),
                  DataCell(Text(f.dataType.label)),
                  DataCell(Text(f.scale.label)),
                  DataCell(_CountText(
                      count: f.missingCount, total: state.totalRows)),
                  DataCell(_CountText(
                      count: f.outlierCount, total: state.totalRows)),
                  DataCell(
                    DropdownButton<Treatment>(
                      value: f.treatment,
                      underline: const SizedBox.shrink(),
                      onChanged: f.selected
                          ? (t) {
                              if (t != null) controller.setTreatment(f.name, t);
                            }
                          : null,
                      items: [
                        for (final t in controller.treatmentsFor(f))
                          DropdownMenuItem(value: t, child: Text(t.label)),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// 개수와 비율을 함께 보여주고, 0보다 크면 강조한다.
class _CountText extends StatelessWidget {
  const _CountText({required this.count, required this.total});
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const Text('-');
    final pct = total == 0 ? 0 : count / total * 100;
    return Text(
      '$count (${pct.toStringAsFixed(1)}%)',
      style: TextStyle(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
