import 'package:flutter/material.dart';
import '../model/movie.dart';
import '../services/api_service.dart';

class HomeViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Movie> _carouselMovies = [];
  List<Movie> _trandingMovies = []; // Justice League
  List<Movie> _seriesMovies = []; // Series
  List<Movie> _fastAndFuriousMovies = []; // Fast and Furious

  bool _isLoading = true;
  String? _errorMessage;

  List<Movie> get carouselMovies => _carouselMovies;
  List<Movie> get trandingMovies => _trandingMovies;
  List<Movie> get seriesMovies => _seriesMovies;
  List<Movie> get fastAndFuriousMovies => _fastAndFuriousMovies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAllMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getMovies(searchTerm: 'avengers', page: 1),
        _apiService.getMovies(searchTerm: 'justice league', page: 1),
        _apiService.getMovies(searchTerm: 'series', page: 1),
        _apiService.getMovies(searchTerm: 'fast and furious', page: 1),
      ]);

      _carouselMovies = results[0];
      _trandingMovies = results[1];
      _seriesMovies = results[2];
      _fastAndFuriousMovies = results[3];
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching movies: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
