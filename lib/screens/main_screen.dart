import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'favorites_screen.dart';
import 'sell_screen.dart';
import 'chat_screen.dart';
import 'user_profile_screen.dart';
import 'listing_detail_screen.dart';
import 'search_results_screen.dart';
import '../providers/listings_provider.dart';
import '../models/listing.dart';
import '../providers/auth_provider.dart';
import 'account/login_screen.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  int _previousTabIndex = 0; // Ține evidența tab-ului anterior
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final List<String> _recentSearches = [];
  bool _showRecents = false;
  final ScrollController _scrollController = ScrollController();
  
  // Culori din design-data.json
  final Color primary = Color(0xFF4F46E5);
  final Color primaryDark = Color(0xFF4338CA);
  final Color primaryLight = Color(0xFF6366F1);
  final Color secondary = Color(0xFF7C3AED);
  final Color secondaryDark = Color(0xFF6D28D9);
  final Color secondaryLight = Color(0xFF8B5CF6);
  final Color backgroundPrimary = Color(0xFFFFFFFF);
  final Color backgroundSecondary = Color(0xFFF9FAFB);
  final Color backgroundTertiary = Color(0xFFF3F4F6);
  final Color textPrimary = Color(0xFF1F2937);
  final Color textSecondary = Color(0xFF6B7280);
  final Color textTertiary = Color(0xFF9CA3AF);

  // Categorii din design-data.json
  final List<Map<String, dynamic>> categories = [
    {"id": 1, "name": "Auto & Moto", "icon": Icons.directions_car, "color": Color(0xFF3B82F6)},
    {"id": 2, "name": "Imobiliare", "icon": Icons.home, "color": Color(0xFF10B981)},
    {"id": 3, "name": "Telefoane", "icon": Icons.phone_android, "color": Color(0xFF8B5CF6)},
    {"id": 4, "name": "Modă", "icon": Icons.shopping_bag, "color": Color(0xFFEC4899)},
    {"id": 5, "name": "Casa", "icon": Icons.home_work, "color": Color(0xFFF59E0B)},
    {"id": 6, "name": "Sport", "icon": Icons.sports_soccer, "color": Color(0xFFEF4444)},
    {"id": 7, "name": "Servicii", "icon": Icons.business_center, "color": Color(0xFF6B7280)},
    {"id": 8, "name": "Animale", "icon": Icons.pets, "color": Color(0xFF84CC16)},
  ];

  // Anunțurile vor fi încărcate din API prin provider

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    // Încarcă ultimele anunțuri la inițializare
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
      listingsProvider.loadLatestListings();
    });
    _loadRecentSearches();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreListings();
    }
  }

  void _onSearchTap() {
    setState(() {
      _showRecents = true;
    });
    FocusScope.of(context).requestFocus(_searchFocusNode);
  }

  void _onSearchSubmitted(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    setState(() {
      _recentSearches.removeWhere((e) => e.toLowerCase() == query.toLowerCase());
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches.removeLast();
      }
      _showRecents = false;
    });
    _saveRecentSearches();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(initialQuery: query),
      ),
    );
  }

  void _loadMoreListings() {
    final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
    listingsProvider.loadMoreListings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundSecondary,
      body: _getCurrentScreen(),
      bottomNavigationBar: _selectedIndex == 2 ? null : _buildBottomNavigation(),
    );
  }

  Widget _getCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return FavoritesScreen();
      case 2:
        return SellScreen(
          onTabChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          previousTabIndex: _previousTabIndex,
        );
      case 3:
        return ChatScreen();
      case 4:
        return Consumer<AuthProvider>(
          builder: (context, auth, _) {
            return auth.isAuthenticated ? UserProfileScreen() : const LoginScreen();
          },
        );
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: Column(
        children: [
          // Header cu logo, căutare și notificări
          _buildHeader(),
          if (_showRecents)
            _buildRecentSearches(),
          
          // Conținut principal
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 24),
                  
                  // Secțiunea de categorii
                  _buildCategoriesSection(),
                  
                  SizedBox(height: 32),
                  
                  // Secțiunea de anunțuri
                  _buildListingsSection(),
                  
                  SizedBox(height: 100), // Spațiu pentru bottom navigation
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryLight, secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Bara de căutare (în locul logo-ului)
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'Ce cauți?',
                  hintStyle: TextStyle(color: textTertiary),
                  prefixIcon: Icon(Icons.search, color: textSecondary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onTap: _onSearchTap,
                onSubmitted: _onSearchSubmitted,
              ),
            ),
          ),
          
          SizedBox(width: 12),
          
          // Notificări
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications_outlined, color: Colors.white, size: 28),
                onPressed: () {},
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches() {
    return Container(
      width: double.infinity,
      color: backgroundPrimary,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 16, color: textSecondary),
              SizedBox(width: 6),
              Text('Căutări recente', style: TextStyle(color: textSecondary, fontWeight: FontWeight.w600)),
              Spacer(),
              if (_recentSearches.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    setState(() { _recentSearches.clear(); _showRecents = false; });
                    await _saveRecentSearches();
                  },
                  child: Text('Șterge tot', style: TextStyle(color: primary)),
                )
            ],
          ),
          if (_recentSearches.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Nu există căutări recente', style: TextStyle(color: textTertiary)),
            )
          else
            ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _recentSearches.length,
            separatorBuilder: (_, __) => Divider(height: 1, color: backgroundTertiary),
            itemBuilder: (context, index) {
              final term = _recentSearches[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.search, color: textTertiary),
                title: Text(term, style: TextStyle(color: textPrimary)),
                trailing: IconButton(
                  icon: Icon(Icons.close, size: 18, color: textTertiary),
                  onPressed: () async {
                    setState(() { _recentSearches.removeAt(index); if (_recentSearches.isEmpty) _showRecents = false; });
                    await _saveRecentSearches();
                  },
                ),
                onTap: () {
                  _searchController.text = term;
                  _onSearchSubmitted(term);
                },
              );
            },
            ),
        ],
      ),
    );
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('recent_searches') ?? [];
    setState(() {
      _recentSearches
        ..clear()
        ..addAll(items);
    });
  }

  Future<void> _saveRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recent_searches', _recentSearches);
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categorii',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return GestureDetector(
              onTap: () {},
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: category['color'].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        category['icon'],
                        color: category['color'],
                        size: 24,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      category['name'],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildListingsSection() {
    return Consumer<ListingsProvider>(
      builder: (context, listingsProvider, child) {
        final listings = listingsProvider.allListings;
        final isLoading = listingsProvider.isLoading;
        final isLoadingMore = listingsProvider.isLoadingMore;
        final error = listingsProvider.error;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ultimele anunțuri',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                SizedBox(width: 8),
              ],
            ),
            SizedBox(height: 16),
            
            // Afișează eroarea dacă există
            if (error != null)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  error,
                  style: TextStyle(color: Colors.red[700]),
                  textAlign: TextAlign.center,
                ),
              ),
            
            // Skeleton pentru încărcare: 4 placeholders când nu avem încă date
            if (listings.isEmpty && isLoading)
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.70,
                ),
                itemCount: 4,
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: backgroundTertiary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          height: 12,
                          color: backgroundTertiary,
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          height: 12,
                          width: 100,
                          color: backgroundTertiary,
                        ),
                        SizedBox(height: 12),
                      ],
                    ),
                  );
                },
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  // Mai multă înălțime pentru card → scădem raportul
                  childAspectRatio: 0.66,
                ),
                itemCount: listings.length + (isLoadingMore ? 2 : 0),
                itemBuilder: (context, index) {
                  if (index >= listings.length) {
                    return Container(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(primary),
                        ),
                      ),
                    );
                  }
                  
                  final listing = listings[index];
                  return _buildListingCard(listing, index + 1);
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildListingCard(Listing listing, int position) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ListingDetailScreen(initialListing: listing),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagine full-bleed cu inimioară peste
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image.network(
                      listing.primaryImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Container(
                        color: backgroundTertiary,
                        alignment: Alignment.center,
                        child: Icon(Icons.image, color: textTertiary, size: 28),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: GestureDetector(
                      onTap: () {
                        final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
                        listingsProvider.toggleFavorite(listing.id);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          listing.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: listing.isFavorite ? Colors.red : textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Detalii
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titlul (truncat)
                  Text(
                    listing.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6),
                  // Prețul
                  Text(
                    listing.formattedPrice,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 6),
                  // Orașul și data
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: textSecondary),
                      SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          listing.locationString,
                          style: TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        listing.homeTimeLabel,
                        style: TextStyle(
                          fontSize: 10,
                          color: textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            // Salvează tab-ul anterior înainte să schimb tab-ul curent
            _previousTabIndex = _selectedIndex;
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primary,
        unselectedItemColor: textTertiary,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Explorează',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.add, color: Colors.white, size: 20),
            ),
            label: 'Vinde',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Cont',
          ),
        ],
      ),
    );
  }
}