import 'package:json_annotation/json_annotation.dart';

part 'listing.g.dart';

@JsonSerializable()
class ListingImage {
  final int id;
  final String imageUrl;
  final bool isPrimary;

  ListingImage({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
  });

  factory ListingImage.fromJson(Map<String, dynamic> json) => _$ListingImageFromJson(json);
  Map<String, dynamic> toJson() => _$ListingImageToJson(this);
}

@JsonSerializable()
class ListingLocation {
  final String city;
  final String county;

  ListingLocation({
    required this.city,
    required this.county,
  });

  factory ListingLocation.fromJson(Map<String, dynamic> json) => _$ListingLocationFromJson(json);
  Map<String, dynamic> toJson() => _$ListingLocationToJson(this);
}

@JsonSerializable()
class ListingCategory {
  final String name;
  final String slug;

  ListingCategory({
    required this.name,
    required this.slug,
  });

  factory ListingCategory.fromJson(Map<String, dynamic> json) => _$ListingCategoryFromJson(json);
  Map<String, dynamic> toJson() => _$ListingCategoryToJson(this);
}

@JsonSerializable()
class Listing {
  final int id;
  final String title;
  final String slug;
  final double price;
  final String currency;
  final String description;
  final ListingLocation location;
  final ListingCategory category;
  final List<ListingImage> images;
  final DateTime createdAt;
  final DateTime? updatedAt; // poate exista pentru reactualizări
  final bool isFavorite;

  Listing({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    required this.currency,
    required this.description,
    required this.location,
    required this.category,
    required this.images,
    required this.createdAt,
    this.updatedAt,
    this.isFavorite = false,
  });

  // Implementare manuală pentru a accepta câmpuri suplimentare (ex. updatedAt)
  factory Listing.fromJson(Map<String, dynamic> json) {
    final List<ListingImage> parsedImages = ((json['images'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map((e) => ListingImage.fromJson(e))
        .toList();

    ListingLocation parsedLocation;
    if (json['location'] is Map<String, dynamic>) {
      parsedLocation = ListingLocation.fromJson(json['location'] as Map<String, dynamic>);
    } else {
      parsedLocation = ListingLocation(
        city: (json['city'] ?? '') as String,
        county: (json['county'] ?? '') as String,
      );
    }

    ListingCategory parsedCategory;
    if (json['category'] is Map<String, dynamic>) {
      parsedCategory = ListingCategory.fromJson(json['category'] as Map<String, dynamic>);
    } else {
      parsedCategory = ListingCategory(
        name: (json['categoryName'] ?? json['category'] ?? '') as String,
        slug: (json['categorySlug'] ?? '') as String,
      );
    }

    final createdAtRaw = (json['createdAt'] ?? json['created_at'] ?? json['date'])?.toString();
    final DateTime createdAt = DateTime.tryParse(createdAtRaw ?? '') ?? DateTime.now();

    final updatedAtRaw = (json['updatedAt'] ?? json['updated_at'] ?? json['reactualizatAt'] ?? json['modifiedAt'])?.toString();
    final DateTime? updatedAt = updatedAtRaw != null ? DateTime.tryParse(updatedAtRaw) : null;

    return Listing(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? json['name'] ?? '') as String,
      slug: (json['slug'] ?? '') as String,
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : double.tryParse('${json['price']}') ?? 0,
      currency: (json['currency'] ?? 'RON') as String,
      description: (json['description'] ?? '') as String,
      location: parsedLocation,
      category: parsedCategory,
      images: parsedImages,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isFavorite: (json['isFavorite'] ?? json['favorite'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'slug': slug,
        'price': price,
        'currency': currency,
        'description': description,
        'location': location.toJson(),
        'category': category.toJson(),
        'images': images.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
        'isFavorite': isFavorite,
      };

  // Helper method to get primary image
  String get primaryImageUrl {
    final primaryImage = images.firstWhere(
      (img) => img.isPrimary,
      orElse: () => images.isNotEmpty ? images.first : ListingImage(
        id: 0,
        imageUrl: '/images/default-listing.jpg',
        isPrimary: true,
      ),
    );
    final String url = primaryImage.imageUrl;
    // Prefixăm URL relativ cu domeniul backend-ului
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    if (url.startsWith('/')) {
      return 'https://de-vanzare.ro$url';
    }
    return 'https://de-vanzare.ro/$url';
  }

  // Helper method to format price
  String get formattedPrice {
    return '${price.toStringAsFixed(0)} $currency';
  }

  // Helper method to get location string
  String get locationString {
    return '${location.city}, ${location.county}';
  }

  // Helper method to get time ago string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 0) {
      return 'Acum ${difference.inDays} ${difference.inDays == 1 ? 'zi' : 'zile'}';
    } else if (difference.inHours > 0) {
      return 'Acum ${difference.inHours} ${difference.inHours == 1 ? 'oră' : 'ore'}';
    } else if (difference.inMinutes > 0) {
      return 'Acum ${difference.inMinutes} ${difference.inMinutes == 1 ? 'minut' : 'minute'}';
    } else {
      return 'Acum';
    }
  }

  // Format pentru homepage: "15:25 Azi" sau "18 Oct"
  // Dacă există updatedAt > createdAt, afișează "Reactualizat ieri la 09:58" / "Reactualizat azi la 09:58" / "Reactualizat 18 Oct".
  String get homeTimeLabel {
    final now = DateTime.now();
    final createdLocal = createdAt.toLocal();
    final updatedLocal = updatedAt?.toLocal();

    if (updatedLocal != null && updatedLocal.isAfter(createdLocal)) {
      final String when = _relativeDayWithTime(updatedLocal, now);
      return 'Reactualizat $when';
    }

    final bool isToday = _isSameDay(now, createdLocal);
    if (isToday) {
      return '${_hhmm(createdLocal)} Azi';
    }
    return _dayMonth(createdLocal);
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String _hhmm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _relativeDayWithTime(DateTime dt, DateTime now) {
    if (_isSameDay(dt, now)) {
      return 'azi la ${_hhmm(dt)}';
    }
    final yesterday = now.subtract(Duration(days: 1));
    if (_isSameDay(dt, yesterday)) {
      return 'ieri la ${_hhmm(dt)}';
    }
    return _dayMonth(dt);
  }

  static String _dayMonth(DateTime dt) {
    const months = ['Ian', 'Feb', 'Mar', 'Apr', 'Mai', 'Iun', 'Iul', 'Aug', 'Sep', 'Oct', 'Noi', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }
}
