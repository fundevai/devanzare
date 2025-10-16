import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/listing.dart';
import '../config/api_config.dart';
// no demo fallback in production; rely on live API

class ApiService {
  // Pentru Flutter Web: ocol CORS pentru request-uri GET folosind proxy read-only
  static Uri _maybeCorsGet(String absoluteUrl) {
    if (kIsWeb && ApiConfig.enableCorsProxyOnWeb) {
      final proxied = '${ApiConfig.corsProxyBase}${Uri.encodeComponent(absoluteUrl)}';
      return Uri.parse(proxied);
    }
    return Uri.parse(absoluteUrl);
  }
  // Cereri directe către API (fără proxy/CORS workaround)

  // Metodă pentru a obține anunțurile premium
  static Future<List<Listing>> getPremiumListings({
    int limit = ApiConfig.defaultPremiumLimit,
    bool excludeSpecial = true,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.premiumListingsEndpoint}?limit=$limit&excludeSpecial=$excludeSpecial');
      
      final response = await http.get(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Listing.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load premium listings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching premium listings: $e');
      return [];
    }
  }

  // Metodă pentru a obține toate anunțurile (folosește /api/search sortate desc după createdAt)
  static Future<List<Listing>> getAllListings({
    int page = 1,
    int limit = ApiConfig.defaultPageSize,
    String? category,
    String? search,
  }) async {
    try {
      String url = '${ApiConfig.baseUrl}${ApiConfig.searchEndpoint}?page=$page&limit=$limit&sortBy=createdAt&sortOrder=desc';
      
      if (category != null) {
        url += '&category=${Uri.encodeComponent(category)}';
      }
      
      if (search != null && search.isNotEmpty) {
        url += '&q=${Uri.encodeComponent(search)}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        // Formatul /api/search: { success, listings: [...], pagination }
        final List<dynamic> items = (jsonData['listings'] as List?) ?? [];
        return items.map((item) => Listing.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load listings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching listings: $e');
      return [];
    }
  }

  // Metodă pentru a obține anunțurile după categorie
  static Future<List<Listing>> getListingsByCategory(String categorySlug) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.searchEndpoint}?category=${Uri.encodeComponent(categorySlug)}&sortBy=createdAt&sortOrder=desc&page=1&limit=${ApiConfig.defaultPageSize}');
      
      final response = await http.get(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Listing.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load category listings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching category listings: $e');
      return [];
    }
  }

  // Metodă pentru căutare (folosește /api/search)
  static Future<List<Listing>> searchListings(String query) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.searchEndpoint}?q=${Uri.encodeComponent(query)}&sortBy=createdAt&sortOrder=desc');
      
      final response = await http.get(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> items = (jsonData['listings'] as List?) ?? [];
        return items.map((item) => Listing.fromJson(item)).toList();
      } else {
        throw Exception('Failed to search listings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error searching listings: $e');
      return [];
    }
  }

  // Metodă pentru a obține detaliile unui anunț
  static Future<Listing?> getListingDetails(String slug) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.allListingsEndpoint}/$slug');
      
      final response = await http.get(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Listing.fromJson(jsonData);
      } else {
        throw Exception('Failed to load listing details: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching listing details: $e');
      return null;
    }
  }

  // Metodă pentru a obține detaliile unui anunț ca JSON brut (pentru câmpuri extra)
  static Future<Map<String, dynamic>?> getListingDetailsRaw(String slug) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.allListingsEndpoint}/$slug');
      final response = await http.get(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return jsonData;
      } else {
        throw Exception('Failed to load listing details raw: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching listing details raw: $e');
      return null;
    }
  }

  // Metodă pentru a adăuga/elimina un anunț din favorite
  static Future<bool> toggleFavorite(int listingId) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.favoriteEndpoint}/$listingId');
      
      final response = await http.post(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      return false;
    }
  }

  // Metodă pentru a obține anunțurile favorite
  static Future<List<Listing>> getFavoriteListings() async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.favoriteEndpoint}');
      
      final response = await http.get(
        url,
        headers: ApiConfig.defaultHeaders,
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Listing.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load favorite listings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching favorite listings: $e');
      return [];
    }
  }

  // ----------------- Imobiliare: categorii, locații, upload, creare -----------------

  static Future<List<dynamic>> getMinimalCategories() async {
    try {
      final raw = '${ApiConfig.baseUrl}${ApiConfig.categoriesMinimalEndpoint}';
      final url = _maybeCorsGet(raw);
      final response = await http.get(url, headers: ApiConfig.defaultHeaders);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is List) return decoded;
        if (decoded is Map<String, dynamic>) {
          final candidates = [
            decoded['categories'],
            decoded['data'],
            decoded['items'],
            decoded['tree'],
          ];
          for (final c in candidates) {
            if (c is List) return c;
          }
          // dacă răspunsul este un singur obiect, îl returnăm ca listă cu un element
          return [decoded];
        }
        return [];
      }
      throw Exception('Failed to load categories: ${response.statusCode}');
    } catch (e) {
      debugPrint('Error getMinimalCategories: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getLocations() async {
    try {
      final raw = '${ApiConfig.baseUrl}${ApiConfig.locationsEndpoint}';
      final url = _maybeCorsGet(raw);
      final response = await http.get(url, headers: ApiConfig.defaultHeaders);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is List) return decoded;
        if (decoded is Map<String, dynamic>) {
          final candidates = [decoded['locations'], decoded['data'], decoded['items']];
          for (final c in candidates) {
            if (c is List) return c;
          }
          return [decoded];
        }
        return [];
      }
      throw Exception('Failed to load locations: ${response.statusCode}');
    } catch (e) {
      debugPrint('Error getLocations: $e');
      return [];
    }
  }

  // Upload o singură imagine (returnează URL relativ)
  static Future<String?> uploadImageSingle(Uri filePath, List<int> bytes, {String fileName = 'image.jpg'}) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.baseUrl}${ApiConfig.uploadEndpoint}'))
        ..headers.addAll({})
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List results = (data['results'] as List?) ?? [];
        if (results.isNotEmpty) {
          return results.first['url'] as String?;
        }
        return null;
      }
      throw Exception('Upload failed: ${response.statusCode}');
    } catch (e) {
      debugPrint('Error uploadImageSingle: $e');
      return null;
    }
  }

  // Creare anunț (multipart/form-data)
  static Future<Map<String, dynamic>?> createListingMultipart(Map<String, String> fields) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.baseUrl}${ApiConfig.createListingEndpoint}'))
        ..headers.addAll({});
      fields.forEach((k, v) => request.fields[k] = v);
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      debugPrint('Create listing failed: ${response.statusCode} ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error createListingMultipart: $e');
      return null;
    }
  }
}
