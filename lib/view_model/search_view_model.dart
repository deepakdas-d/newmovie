import 'dart:async';
import 'package:flutter/material.dart';

import '../model/movie.dart';
import '../services/api_service.dart';

class SearchViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Movie> _movies = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  String _currentQuery = '';
  bool _hasMore = true;

  Timer? _debounce;

  // Search Subject for Debouncing
  void onSearchQueryChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchMovies(query.trim());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  List<Movie> get movies => _movies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;

  Future<void> searchMovies(String query, {bool isLoadMore = false}) async {
    if (query.isEmpty) {
      _movies = [];
      _currentQuery = '';
      notifyListeners();
      return;
    }

    if (!isLoadMore) {
      _movies = [];
      _currentPage = 1;
      _currentQuery = query;
      _hasMore = true;
      _errorMessage = null;
    } else {
      // If loading more but query changed or no more data, return
      if (_currentQuery != query || !_hasMore) return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final newMovies = await _apiService.getMovies(
        searchTerm: _currentQuery,
        page: _currentPage,
      );

      if (newMovies.isEmpty) {
        _hasMore = false;
      } else {
        _movies.addAll(newMovies);
        _currentPage++;
      }
    } catch (e) {
      if (!isLoadMore) {
        _errorMessage = e.toString();
      }
      // If load more fails, maybe show snackbar, but for now just stop loading
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _movies = [];
    _currentQuery = '';
    _currentPage = 1;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
