import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/listings_provider.dart';
import '../models/listing.dart';

class FavoritesScreen extends StatefulWidget {
  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with SingleTickerProviderStateMixin {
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

  late TabController _tabController;
  String _viewType = 'grid'; // grid, list, table

  // Anunțurile favorite vor fi încărcate din API prin provider

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Încarcă anunțurile favorite la inițializare
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
      listingsProvider.loadFavoriteListings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundSecondary,
      body: SafeArea(
        child: Column(
          children: [
            // Header cu gradient
            _buildHeader(),
            
            // Tab bar
            _buildTabBar(),
            
            // Conținut
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildAnunturiTab(),
                  _buildCautariTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Favorite',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          // Buton filtre
          GestureDetector(
            onTap: () {
              _showViewTypeMenu(context);
            },
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _viewType == 'grid' ? Icons.grid_view : _viewType == 'list' ? Icons.list : Icons.table_chart,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showViewTypeMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    
    // Calculează poziția pentru a afișa meniul sub buton, aliniat la dreapta
    final Offset buttonPosition = button.localToGlobal(Offset.zero, ancestor: overlay);
    final Size buttonSize = button.size;
    
    final RelativeRect position = RelativeRect.fromLTRB(
      buttonPosition.dx - 100, // Offset la stânga pentru a centra meniul
      buttonPosition.dy + buttonSize.height + 8, // Sub buton cu 8px spațiu
      overlay.size.width - buttonPosition.dx - buttonSize.width + 100, // Spațiu la dreapta
      overlay.size.height - buttonPosition.dy - buttonSize.height - 8, // Spațiu jos
    );

    showMenu<String>(
      context: context,
      position: position,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 8,
      items: [
        PopupMenuItem<String>(
          value: 'grid',
          child: Row(
            children: [
              Icon(Icons.grid_view, color: _viewType == 'grid' ? primary : textSecondary, size: 20),
              SizedBox(width: 12),
              Text(
                'Grid',
                style: TextStyle(
                  color: _viewType == 'grid' ? primary : textPrimary,
                  fontWeight: _viewType == 'grid' ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'list',
          child: Row(
            children: [
              Icon(Icons.list, color: _viewType == 'list' ? primary : textSecondary, size: 20),
              SizedBox(width: 12),
              Text(
                'Listă',
                style: TextStyle(
                  color: _viewType == 'list' ? primary : textPrimary,
                  fontWeight: _viewType == 'list' ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'table',
          child: Row(
            children: [
              Icon(Icons.table_chart, color: _viewType == 'table' ? primary : textSecondary, size: 20),
              SizedBox(width: 12),
              Text(
                'Tabel',
                style: TextStyle(
                  color: _viewType == 'table' ? primary : textPrimary,
                  fontWeight: _viewType == 'table' ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    ).then((String? value) {
      if (value != null) {
        setState(() {
          _viewType = value;
        });
      }
    });
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: primary,
        unselectedLabelColor: textSecondary,
        indicatorColor: primary,
        indicatorWeight: 3,
        tabs: [
          Tab(text: 'Anunțuri'),
          Tab(text: 'Căutări'),
        ],
      ),
    );
  }

  Widget _buildAnunturiTab() {
    return Consumer<ListingsProvider>(
      builder: (context, listingsProvider, child) {
        final favoriteListings = listingsProvider.favoriteListings;
        final isLoading = listingsProvider.isLoading;
        final error = listingsProvider.error;

        if (isLoading && favoriteListings.isEmpty) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primary),
            ),
          );
        }

        if (error != null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Eroare la încărcarea favoritelor',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      listingsProvider.loadFavoriteListings();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Încearcă din nou'),
                  ),
                ],
              ),
            ),
          );
        }

        return favoriteListings.isEmpty
            ? _buildEmptyState()
            : _buildListingsGrid(favoriteListings);
      },
    );
  }

  Widget _buildCautariTab() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: textTertiary,
            ),
            SizedBox(height: 16),
            Text(
              'Căutați ceva anume?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Salvează filtrele folosite. Aici vor apărea toate anunțurile noi care respectă criteriile tale.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Navigare către căutare
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Caută acum',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 64,
              color: textTertiary,
            ),
            SizedBox(height: 16),
            Text(
              'Nu ai anunțuri favorite',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Adaugă la favorite anunțurile care te interesează',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListingsGrid(List<Listing> favoriteListings) {
    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _viewType == 'grid' ? 2 : 1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: _viewType == 'grid' ? 0.75 : 1.2,
      ),
      itemCount: favoriteListings.length,
      itemBuilder: (context, index) {
        final listing = favoriteListings[index];
        return _buildListingCard(listing);
      },
    );
  }

  Widget _buildListingCard(Listing listing) {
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
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header cu favoritul
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    listing.category.name,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
                    listingsProvider.toggleFavorite(listing.id);
                  },
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 18,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 8),
            
            // Titlul
            Expanded(
              child: Text(
                listing.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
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
                    ],
                  ),
                ),
                Text(
                  listing.timeAgo,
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
    );
  }
}
