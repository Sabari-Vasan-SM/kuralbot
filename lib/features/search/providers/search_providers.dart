import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/kural.dart';
import '../../../data/repositories/kural_repository.dart';

class SearchState {
  final String query;
  final int? sectionId;
  final List<Kural> results;
  final int total;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const SearchState({
    this.query = '',
    this.sectionId,
    this.results = const [],
    this.total = 0,
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  SearchState copyWith({
    String? query,
    int? sectionId,
    bool clearSectionId = false,
    List<Kural>? results,
    int? total,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      sectionId: clearSectionId ? null : (sectionId ?? this.sectionId),
      results: results ?? this.results,
      total: total ?? this.total,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  static const _debounceDuration = Duration(milliseconds: 400);
  static const _pageLimit = 20;

  Timer? _debounce;
  int _requestSequence = 0;

  @override
  SearchState build() {
    ref.onDispose(() {
      _debounce?.cancel();
    });
    return const SearchState();
  }

  void onQueryChanged(String query) {
    _debounce?.cancel();
    state = state.copyWith(query: query, clearError: true);

    if (query.trim().isEmpty) {
      _requestSequence++;
      state = state.copyWith(
        results: const [],
        total: 0,
        page: 1,
        hasMore: false,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      );
      return;
    }

    _debounce = Timer(_debounceDuration, () {
      search();
    });
  }

  void setSectionFilter(int? sectionId) {
    _debounce?.cancel();
    state = state.copyWith(
      sectionId: sectionId,
      clearSectionId: sectionId == null,
      clearError: true,
    );
    search();
  }

  Future<void> search() async {
    final trimmed = state.query.trim();
    final requestId = ++_requestSequence;

    if (trimmed.isEmpty) {
      state = state.copyWith(
        results: const [],
        total: 0,
        page: 1,
        hasMore: false,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      page: 1,
      clearError: true,
    );

    try {
      final response = await ref
          .read(kuralRepositoryProvider)
          .searchKurals(
            query: trimmed,
            page: 1,
            limit: _pageLimit,
            sectionId: state.sectionId,
          );
      if (requestId != _requestSequence) return;

      state = state.copyWith(
        results: response.results,
        total: response.total,
        page: response.page,
        hasMore: response.hasMore,
        isLoading: false,
        clearError: true,
      );
    } on ApiException catch (e) {
      if (requestId != _requestSequence) return;
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (_) {
      if (requestId != _requestSequence) return;
      state = state.copyWith(
        isLoading: false,
        error: 'Something went wrong while searching. Please try again.',
      );
    }
  }

  Future<void> loadMore() async {
    final trimmed = state.query.trim();
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.isLoading ||
        trimmed.isEmpty) {
      return;
    }

    final nextPage = state.page + 1;
    final requestId = _requestSequence;

    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final response = await ref
          .read(kuralRepositoryProvider)
          .searchKurals(
            query: trimmed,
            page: nextPage,
            limit: _pageLimit,
            sectionId: state.sectionId,
          );
      if (requestId != _requestSequence) return;

      state = state.copyWith(
        results: [...state.results, ...response.results],
        total: response.total,
        page: response.page,
        hasMore: response.hasMore,
        isLoadingMore: false,
        clearError: true,
      );
    } on ApiException catch (e) {
      if (requestId != _requestSequence) return;
      state = state.copyWith(
        isLoadingMore: false,
        error: e.message,
      );
    } catch (_) {
      if (requestId != _requestSequence) return;
      state = state.copyWith(
        isLoadingMore: false,
        error: 'Failed to load more results.',
      );
    }
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);
