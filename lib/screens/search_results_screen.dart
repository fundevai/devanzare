import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/listings_provider.dart';
import '../models/listing.dart';
import 'listing_detail_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;

  const SearchResultsScreen({Key? key, required this.initialQuery}) : super(key: key);

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _selectedCategory = 'Toate';
  String _selectedLocation = 'Oriunde';
  String _selectedDistance = '+0 km';
  String _selectedPrice = 'Orice preț';
  String _selectedSeller = 'Oricine';

  @override
  void initState() {
    super.initState();
    _queryController.text = widget.initialQuery;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ListingsProvider>(context, listen: false);
      provider.searchListings(widget.initialQuery);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color textPrimary = const Color(0xFF1F2937);
    final Color textSecondary = const Color(0xFF6B7280);
    final Color backgroundSecondary = const Color(0xFFF9FAFB);
    final Color chipBg = const Color(0xFFEFF6FF);
    final Color primary = const Color(0xFF4F46E5);

    return Scaffold(
      backgroundColor: backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: _buildSearchBar(textSecondary),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilters(primary, chipBg, textPrimary, textSecondary),
          Expanded(child: _buildResultsList(textPrimary, textSecondary, primary)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(Color hintColor) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _queryController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search, color: hintColor),
          hintText: 'Caută...',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 8),
        ),
        onSubmitted: (q) {
          final provider = Provider.of<ListingsProvider>(context, listen: false);
          provider.searchListings(q.trim());
        },
      ),
    );
  }

  Widget _buildFilters(Color primary, Color chipBg, Color textPrimary, Color textSecondary) {
    Widget chip(String label, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: chipBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: TextStyle(color: textPrimary)),
              const SizedBox(width: 6),
              Icon(Icons.expand_more, color: textSecondary, size: 18),
            ],
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chip('Filtre', () {}),
            const SizedBox(width: 8),
            chip(_selectedCategory, () {}),
            const SizedBox(width: 8),
            chip(_selectedLocation, () {}),
            const SizedBox(width: 8),
            chip(_selectedDistance, () {}),
            const SizedBox(width: 8),
            chip(_selectedPrice, () {}),
            const SizedBox(width: 8),
            chip(_selectedSeller, () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList(Color textPrimary, Color textSecondary, Color primary) {
    return Consumer<ListingsProvider>(
      builder: (context, provider, _) {
        final List<Listing> items = provider.allListings;
        final bool isLoading = provider.isLoading;
        final String? error = provider.error;

        if (isLoading && items.isEmpty) {
          return Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(primary)));
        }
        if (error != null) {
          return Center(child: Text(error, style: TextStyle(color: Colors.red)));
        }
        if (items.isEmpty) {
          return Center(child: Text('Nu am găsit rezultate', style: TextStyle(color: textSecondary)));
        }

        return ListView.separated(
          padding: EdgeInsets.all(12),
          itemCount: items.length,
          separatorBuilder: (_, __) => SizedBox(height: 12),
          itemBuilder: (_, i) => _buildResultCard(items[i], textPrimary, textSecondary, primary),
        );
      },
    );
  }

  Widget _buildResultCard(Listing listing, Color textPrimary, Color textSecondary, Color primary) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ListingDetailScreen(initialListing: listing)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 16/9,
                child: Image.network(
                  listing.primaryImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: Center(child: Icon(Icons.image)) ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(listing.formattedPrice, style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: textSecondary),
                      const SizedBox(width: 4),
                      Expanded(child: Text(listing.locationString, style: TextStyle(color: textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}


