import 'package:dio/dio.dart';
import '../model/movie.dart';
import '../model/movie_detail.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  late final Dio _dio;
  final String _apiKey = 'e3bddfc8';
  final String _baseUrl = 'https://omdbapi.com/';

  factory ApiService() {
    return _instance;
  }

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    // Add logging interceptor for debug if needed
    // _dio.interceptors.add(LogInterceptor(responseBody: true));
  }

  Future<List<Movie>> getMovies({
    required String searchTerm,
    int page = 1,
  }) async {
    try {
      final response = await _dio.get(
        '',
        queryParameters: {'apikey': _apiKey, 's': searchTerm, 'page': page},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['Response'] == 'True') {
          final List<dynamic> results = data['Search'];
          return results.map((json) => Movie.fromJson(json)).toList();
        } else {
          // Handle API error message (e.g. "Too many results", "Movie not found!")
          // For now, returning empty list or throwing exception usage dependent
          throw Exception(data['Error'] ?? 'Failed to load movies');
        }
      } else {
        throw Exception('Server error');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<MovieDetail> getMovieDetail(String imdbID) async {
    try {
      final response = await _dio.get(
        '',
        queryParameters: {'apikey': _apiKey, 'i': imdbID, 'plot': 'full'},
      );

      if (response.statusCode == 200) {
        return MovieDetail.fromJson(response.data);
      } else {
        throw Exception('Server error');
      }
    } catch (e) {
      rethrow;
    }
  }
}
