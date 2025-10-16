import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/listing.dart';
import '../providers/listings_provider.dart';
import '../services/api_service.dart';

class ListingDetailScreen extends StatefulWidget {
  final Listing initialListing;

  const ListingDetailScreen({Key? key, required this.initialListing}) : super(key: key);

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  // Paleta (consistentă cu restul aplicației)
  final Color primary = const Color(0xFF4F46E5);
  final Color secondary = const Color(0xFF7C3AED);
  final Color backgroundPrimary = const Color(0xFFFFFFFF);
  final Color backgroundSecondary = const Color(0xFFF9FAFB);
  final Color backgroundTertiary = const Color(0xFFF3F4F6);
  final Color textPrimary = const Color(0xFF1F2937);
  final Color textSecondary = const Color(0xFF6B7280);
  final Color textTertiary = const Color(0xFF9CA3AF);

  Map<String, dynamic>? _detailsRaw;
  int _currentImage = 0;
  bool _showPhone = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final data = await ApiService.getListingDetailsRaw(widget.initialListing.slug);
    if (!mounted) return;
    setState(() {
      _detailsRaw = data;
    });
  }

  List<String> _imageUrls() {
    final rawImages = (_detailsRaw != null ? _detailsRaw!['images'] : null);
    if (rawImages is List && rawImages.isNotEmpty) {
      final urls = <String>[];
      for (final item in rawImages) {
        if (item is Map<String, dynamic>) {
          final url = (item['imageUrl'] ?? item['url'] ?? item['src'] ?? '').toString();
          if (url.isNotEmpty) {
            if (url.startsWith('http')) {
              urls.add(url);
            } else if (url.startsWith('/')) {
              urls.add('https://de-vanzare.ro$url');
            } else {
              urls.add('https://de-vanzare.ro/$url');
            }
          }
        }
      }
      if (urls.isNotEmpty) return urls;
    }
    return widget.initialListing.images.map((e) {
      final url = e.imageUrl;
      if (url.startsWith('http')) return url;
      if (url.startsWith('/')) return 'https://de-vanzare.ro$url';
      return 'https://de-vanzare.ro/$url';
    }).toList();
  }

  String _sellerName() {
    final seller = _detailsRaw?['seller'] as Map<String, dynamic>?;
    final profile = _detailsRaw?['profile'] as Map<String, dynamic>?;
    final firstName = (_detailsRaw?['firstName'] ?? seller?['name'] ?? profile?['name'] ?? '').toString();
    if (firstName.isNotEmpty) return firstName;
    return 'Vânzător';
  }

  String? _memberSinceText() {
    final seller = _detailsRaw?['seller'] as Map<String, dynamic>?;
    final profile = _detailsRaw?['profile'] as Map<String, dynamic>?;
    final raw = (seller?['memberSince'] ?? profile?['memberSince'] ?? _detailsRaw?['memberSince'])?.toString();
    if (raw == null || raw.isEmpty) return null;
    try {
      final dt = DateTime.tryParse(raw);
      if (dt == null) return null;
      return 'Membru din ${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
    } catch (_) {
      return null;
    }
  }

  String? _phoneMasked() {
    final phone = (_detailsRaw?['phone'] ?? _detailsRaw?['contact']?['phone'] ?? _detailsRaw?['seller']?['phone'])?.toString();
    if (phone == null || phone.trim().isEmpty) return null;
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return '****';
    final last = digits.substring(digits.length - 3);
    return '07******$last';
  }

  String? _phoneFull() {
    final phone = (_detailsRaw?['phone'] ?? _detailsRaw?['contact']?['phone'] ?? _detailsRaw?['seller']?['phone'])?.toString();
    if (phone == null || phone.trim().isEmpty) return null;
    return phone.replaceAll(RegExp(r'\s+'), '');
  }

  bool _hasEmail() {
    final email = (_detailsRaw?['email'] ?? _detailsRaw?['contact']?['email'] ?? _detailsRaw?['seller']?['email'])?.toString();
    return email != null && email.isNotEmpty;
  }

  bool _allowChat() {
    final allow = _detailsRaw?['allowMessages'] ?? _detailsRaw?['chatEnabled'] ?? _detailsRaw?['contact']?['allowMessages'];
    if (allow is bool) return allow;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.initialListing;
    final images = _imageUrls();

    return Scaffold(
      backgroundColor: backgroundSecondary,
      appBar: AppBar(
        backgroundColor: backgroundPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          listing.title,
          style: TextStyle(color: textPrimary, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: () {
              final provider = Provider.of<ListingsProvider>(context, listen: false);
              provider.toggleFavorite(listing.id);
            },
            icon: Icon(listing.isFavorite ? Icons.favorite : Icons.favorite_border, color: listing.isFavorite ? Colors.red : textSecondary),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Galerie imagini
                  Container(
                    color: backgroundPrimary,
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 4 / 3,
                          child: PageView.builder(
                            itemCount: images.length,
                            onPageChanged: (i) => setState(() => _currentImage = i),
                            itemBuilder: (context, index) {
                              final url = images[index];
                              return Image.network(
                                url,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: backgroundTertiary,
                                  alignment: Alignment.center,
                                  child: Icon(Icons.image, color: textTertiary, size: 40),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(images.length, (i) {
                            final selected = i == _currentImage;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                              width: selected ? 10 : 6,
                              height: selected ? 10 : 6,
                              decoration: BoxDecoration(
                                color: selected ? primary : textTertiary.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Titlu, preț, locație
                  Container(
                    color: backgroundPrimary,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          listing.formattedPrice,
                          style: TextStyle(color: primary, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 16, color: textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                listing.locationString,
                                style: TextStyle(color: textSecondary, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(listing.timeAgo, style: TextStyle(color: textTertiary, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Descriere
                  Container(
                    color: backgroundPrimary,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Descriere', style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(
                          widget.initialListing.description,
                          style: TextStyle(color: textSecondary, height: 1.4),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // Secțiune vânzător + butoane contact
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: backgroundPrimary,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -2)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: backgroundTertiary, borderRadius: BorderRadius.circular(20)),
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_sellerName(), style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600)),
                          if (_memberSinceText() != null)
                            Text(_memberSinceText()!, style: TextStyle(color: textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (_phoneFull() != null) ...[
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() => _showPhone = !_showPhone);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(_showPhone ? (_phoneFull() ?? '') : 'Afișează numărul de telefon'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (_hasEmail()) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primary,
                            side: BorderSide(color: primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Trimite email'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (_allowChat())
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primary,
                            side: BorderSide(color: primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Trimite mesaj'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


