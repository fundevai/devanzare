import 'package:flutter/foundation.dart';
import '../models/listing.dart';
import '../services/api_service.dart';

class ListingsProvider with ChangeNotifier {
  List<Listing> _premiumListings = [];
  List<Listing> _allListings = [];
  List<Listing> _favoriteListings = [];
  List<Listing> _searchResults = [];
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  
  int _currentPage = 1;
  static const int _itemsPerPage = 20; // menține sincron cu ApiConfig.defaultPageSize

  // Getters
  List<Listing> get premiumListings => _premiumListings;
  List<Listing> get allListings => _allListings;
  List<Listing> get favoriteListings => _favoriteListings;
  List<Listing> get searchResults => _searchResults;
  
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  
  int get currentPage => _currentPage;
  bool get hasMoreData => _allListings.length >= _currentPage * _itemsPerPage;

  // Metodă pentru a încărca ultimele anunțuri (homepage)
  Future<void> loadLatestListings() async {
    _setLoading(true);
    _error = null;
    _currentPage = 1;
    
    try {
      // 1) Încărcare rapidă: primele 4 anunțuri
      final initial = await ApiService.getAllListings(
        page: 1,
        limit: 4,
      );
      _allListings = initial;
      _isLoading = false; // afișează imediat primele 4
      notifyListeners();

      // 2) Prefetch restul până la pagina completă (20)
      final firstPageFull = await ApiService.getAllListings(
        page: 1,
        limit: _itemsPerPage,
      );
      if (firstPageFull.isNotEmpty) {
        _allListings = firstPageFull;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Eroare la încărcarea anunțurilor: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
    }
  }

  // Metodă pentru a încărca toate anunțurile
  Future<void> loadAllListings({String? category, String? search}) async {
    _setLoading(true);
    _error = null;
    _currentPage = 1;
    
    try {
      _allListings = await ApiService.getAllListings(
        page: _currentPage,
        limit: _itemsPerPage,
        category: category,
        search: search,
      );
      notifyListeners();
    } catch (e) {
      _error = 'Eroare la încărcarea anunțurilor: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Metodă pentru a încărca mai multe anunțuri (lazy loading)
  Future<void> loadMoreListings({String? category, String? search}) async {
    if (_isLoadingMore) return;
    
    _setLoadingMore(true);
    
    try {
      _currentPage++;
      final newListings = await ApiService.getAllListings(
        page: _currentPage,
        limit: _itemsPerPage,
        category: category,
        search: search,
      );
      
      if (newListings.isNotEmpty) {
        _allListings.addAll(newListings);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Eroare la încărcarea anunțurilor suplimentare: $e';
      notifyListeners();
    } finally {
      _setLoadingMore(false);
    }
  }

  // Metodă pentru căutare
  Future<void> searchListings(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    
    _setLoading(true);
    _error = null;
    
    try {
      _searchResults = await ApiService.searchListings(query);
      notifyListeners();
    } catch (e) {
      _error = 'Eroare la căutarea anunțurilor: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Metodă pentru a încărca anunțurile favorite
  Future<void> loadFavoriteListings() async {
    _setLoading(true);
    _error = null;
    
    try {
      _favoriteListings = await ApiService.getFavoriteListings();
      notifyListeners();
    } catch (e) {
      _error = 'Eroare la încărcarea anunțurilor favorite: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Metodă pentru a adăuga/elimina un anunț din favorite (actualizare optimistă)
  Future<void> toggleFavorite(int listingId) async {
    // 1) Actualizare optimistă: flip local + rebuild listă favorite
    _updateFavoriteStatus(listingId);
    _rebuildFavoriteList();
    notifyListeners();

    try {
      final success = await ApiService.toggleFavorite(listingId);
      if (!success) {
        // Revert dacă serverul a eșuat
        _updateFavoriteStatus(listingId);
        _rebuildFavoriteList();
        notifyListeners();
      }
    } catch (e) {
      // Revert pe eroare și setează mesajul
      _updateFavoriteStatus(listingId);
      _rebuildFavoriteList();
      _error = 'Eroare la actualizarea favoritelor: $e';
      notifyListeners();
    }
  }

  // Metodă pentru a actualiza starea de favorit local
  void _updateFavoriteStatus(int listingId) {
    // Actualizează în toate listele
    _updateListFavoriteStatus(_premiumListings, listingId);
    _updateListFavoriteStatus(_allListings, listingId);
    _updateListFavoriteStatus(_favoriteListings, listingId);
    _updateListFavoriteStatus(_searchResults, listingId);
  }

  void _updateListFavoriteStatus(List<Listing> listings, int listingId) {
    for (int i = 0; i < listings.length; i++) {
      if (listings[i].id == listingId) {
        listings[i] = Listing(
          id: listings[i].id,
          title: listings[i].title,
          slug: listings[i].slug,
          price: listings[i].price,
          currency: listings[i].currency,
          description: listings[i].description,
          location: listings[i].location,
          category: listings[i].category,
          images: listings[i].images,
          createdAt: listings[i].createdAt,
          updatedAt: listings[i].updatedAt,
          isFavorite: !listings[i].isFavorite,
        );
        break;
      }
    }
  }

  // Recalculează lista locală de favorite imediat după fiecare toggle
  void _rebuildFavoriteList() {
    final Map<int, Listing> byId = {};
    void addFrom(List<Listing> list) {
      for (final l in list) {
        if (l.isFavorite) {
          byId[l.id] = l;
        }
      }
    }

    addFrom(_allListings);
    addFrom(_premiumListings);
    addFrom(_searchResults);
    addFrom(_favoriteListings);

    _favoriteListings = byId.values.toList();
  }

  // Metodă pentru a obține anunțurile după categorie
  Future<void> loadListingsByCategory(String categorySlug) async {
    _setLoading(true);
    _error = null;
    _currentPage = 1;
    
    try {
      _allListings = await ApiService.getListingsByCategory(categorySlug);
      notifyListeners();
    } catch (e) {
      _error = 'Eroare la încărcarea anunțurilor din categorie: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Metodă pentru a reseta starea
  void reset() {
    _premiumListings = [];
    _allListings = [];
    _favoriteListings = [];
    _searchResults = [];
    _isLoading = false;
    _isLoadingMore = false;
    _error = null;
    _currentPage = 1;
    notifyListeners();
  }

  // Metodă pentru a șterge eroarea
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Metode private pentru a seta starea de loading
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setLoadingMore(bool loading) {
    _isLoadingMore = loading;
    notifyListeners();
  }

  // Metodă pentru a verifica dacă un anunț este favorit
  bool isFavorite(int listingId) {
    return _favoriteListings.any((listing) => listing.id == listingId);
  }

  // Metodă pentru a obține un anunț după ID
  Listing? getListingById(int id) {
    return _allListings.firstWhere(
      (listing) => listing.id == id,
      orElse: () => _premiumListings.firstWhere(
        (listing) => listing.id == id,
        orElse: () => throw StateError('Listing not found'),
      ),
    );
  }
}
