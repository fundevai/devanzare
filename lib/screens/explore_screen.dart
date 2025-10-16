import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/listings_provider.dart';
import '../models/listing.dart';
import 'listing_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  @override
  _ExploreScreenState createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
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

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    // Încarcă toate anunțurile la inițializare
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
      listingsProvider.loadAllListings();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
      listingsProvider.loadMoreListings();
    }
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
            
            // Bara de căutare
            _buildSearchBar(),
            
            // Conținut
            Expanded(
              child: _buildListingsContent(),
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
        children: [
          Text(
            'Explorează',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Caută anunțuri...',
          hintStyle: TextStyle(color: textTertiary),
          prefixIcon: Icon(Icons.search, color: textSecondary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: textSecondary),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: textTertiary.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: textTertiary.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primary),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (value) {
          setState(() {});
          if (value.trim().isNotEmpty) {
            final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
            listingsProvider.searchListings(value);
          }
        },
      ),
    );
  }

  Widget _buildListingsContent() {
    return Consumer<ListingsProvider>(
      builder: (context, listingsProvider, child) {
        final listings = listingsProvider.allListings;
        final isLoading = listingsProvider.isLoading;
        final isLoadingMore = listingsProvider.isLoadingMore;
        final error = listingsProvider.error;

        if (isLoading && listings.isEmpty) {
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
                    'Eroare la încărcarea anunțurilor',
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
                      listingsProvider.loadAllListings();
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

        if (listings.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: textTertiary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Nu s-au găsit anunțuri',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Încearcă să modifici criteriile de căutare',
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

        return ListView.builder(
          controller: _scrollController,
          padding: EdgeInsets.all(16),
          itemCount: listings.length + (isLoadingMore ? 1 : 0),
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
            return _buildListingCard(listing);
          },
        );
      },
    );
  }

  Widget _buildListingCard(Listing listing) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ListingDetailScreen(initialListing: listing),
          ),
        );
      },
      child: Container(
      margin: EdgeInsets.only(bottom: 16),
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
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imaginea anunțului
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: backgroundTertiary,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  listing.primaryImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image,
                      color: textTertiary,
                      size: 32,
                    );
                  },
                ),
              ),
            ),
            
            SizedBox(width: 12),
            
            // Detaliile anunțului
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titlul
                  Text(
                    listing.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  SizedBox(height: 4),
                  
                  // Categoria
                  Text(
                    listing.category.name,
                    style: TextStyle(
                      fontSize: 12,
                      color: primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  SizedBox(height: 8),
                  
                  // Prețul
                  Text(
                    listing.formattedPrice,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  
                  SizedBox(height: 4),
                  
                  // Locația și data
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: textSecondary),
                      SizedBox(width: 4),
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
                      Text(
                        listing.timeAgo,
                        style: TextStyle(
                          fontSize: 12,
                          color: textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Butonul de favorit
            GestureDetector(
              onTap: () {
                final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
                listingsProvider.toggleFavorite(listing.id);
              },
              child: Icon(
                listing.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: listing.isFavorite ? Colors.red : textTertiary,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
