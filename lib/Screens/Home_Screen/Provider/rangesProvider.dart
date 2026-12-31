import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/rangeProductsResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/rangesResModel.dart';

class RangesState {
  final bool isLoading;
  final String selectedType;
  final RangesResModel? resModel;
  final Map<String, int> typeCounts;
  final int totalRanges;
  final List<RangeGroup> groups;
  final List<RangeItem> ranges;
  final String? error;

  const RangesState({
    this.isLoading = false,
    this.selectedType = 'KT',
    this.resModel,
    this.typeCounts = const {},
    this.totalRanges = 0,
    this.groups = const [],
    this.ranges = const [],
    this.error,
  });

  RangesState copyWith({
    bool? isLoading,
    String? selectedType,
    RangesResModel? resModel,
    Map<String, int>? typeCounts,
    int? totalRanges,
    List<RangeGroup>? groups,
    List<RangeItem>? ranges,
    String? error,
  }) {
    return RangesState(
      isLoading: isLoading ?? this.isLoading,
      selectedType: selectedType ?? this.selectedType,
      resModel: resModel ?? this.resModel,
      typeCounts: typeCounts ?? this.typeCounts,
      totalRanges: totalRanges ?? this.totalRanges,
      groups: groups ?? this.groups,
      ranges: ranges ?? this.ranges,
      error: error,
    );
  }

  int countForType(String type) {
    final upper = type.trim().toUpperCase();
    if (upper == 'SV' || upper == 'SINGLE VISION') {
      return typeCounts['SV'] ?? typeCounts['Single Vision'] ?? 0;
    }
    if (upper == 'KT') {
      return typeCounts['KT'] ?? 0;
    }
    if (upper == 'PROG' || upper == 'PROGRESSIVE') {
      return typeCounts['PROG'] ?? typeCounts['Progressive'] ?? 0;
    }
    return typeCounts[type] ?? 0;
  }
}

class RangesNotifier extends StateNotifier<RangesState> {
  final Ref ref;

  RangesNotifier(this.ref) : super(const RangesState(isLoading: true)) {
    fetchRanges(type: 'KT');
  }

  /// Goes up with every call: when the type is changed quickly, a slow answer for the old type is dropped.
  int _call = 0;

  Future<void> fetchRanges({String? type}) async {
    final reqType = type ?? state.selectedType;
    final call = ++_call;
    state = state.copyWith(isLoading: true, selectedType: reqType, error: null);

    try {
      final service = ref.read(authServiceProvider);
      final res = await service.getRangesData(type: reqType);
      if (!mounted || call != _call) return;

      final data = res.data;
      final newTypeCounts = <String, int>{
        ...state.typeCounts,
        if (data?.typeCounts != null) ...data!.typeCounts!,
      };

      state = state.copyWith(
        isLoading: false,
        selectedType: reqType,
        resModel: res,
        typeCounts: newTypeCounts,
        totalRanges: data?.totalRanges ?? data?.ranges?.length ?? 0,
        groups: data?.groups ?? const [],
        ranges: data?.ranges ?? const [],
        error: null,
      );
    } catch (e) {
      if (!mounted || call != _call) return;
      state = state.copyWith(
        isLoading: false,
        groups: const [], // never the ranges of another lens type
        ranges: const [],
        totalRanges: 0,
        error: e.toString(),
      );
    }
  }

  Future<void> changeType(String type) async {
    if (state.selectedType == type && state.groups.isNotEmpty && !state.isLoading) {
      return;
    }
    await fetchRanges(type: type);
  }
}

final rangesProvider = StateNotifierProvider<RangesNotifier, RangesState>((ref) {
  return RangesNotifier(ref);
});

typedef RangeProductParam = ({String code, String? type});

final rangeProductsProvider = FutureProvider.family.autoDispose<RangeProductsResModel, RangeProductParam>((ref, param) async {
  final service = ref.read(authServiceProvider);
  return await service.getRangeProductsData(code: param.code, type: param.type);
});
