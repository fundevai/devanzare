import '../models/listing.dart';

class DemoDataService {
  // Simulează întârzierea rețelei
  static Future<void> simulateNetworkDelay() async {
    await Future.delayed(Duration(milliseconds: 500));
  }

  // Generează anunțuri demo pentru testare
  static List<Listing> getInitialListings() {
    return [
      Listing(
        id: 1,
        title: "iPhone 14 Pro Max 256GB Space Black - Stare excelentă",
        slug: "iphone-14-pro-max-256gb",
        price: 4500,
        currency: "RON",
        description: "iPhone 14 Pro Max în stare excelentă, folosit cu grijă. Include toate accesoriile originale.",
        location: ListingLocation(city: "București", county: "București"),
        category: ListingCategory(name: "Telefoane", slug: "telefoane"),
        images: [
          ListingImage(id: 1, imageUrl: "https://via.placeholder.com/300x200/4F46E5/FFFFFF?text=iPhone", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(hours: 2)),
        isFavorite: false,
      ),
      Listing(
        id: 2,
        title: "Audi A4 2020 Quattro - Full options, 1 proprietar",
        slug: "audi-a4-2020-quattro",
        price: 25000,
        currency: "EUR",
        description: "Audi A4 2020 în stare perfectă, un singur proprietar, service la reprezentanță.",
        location: ListingLocation(city: "Cluj-Napoca", county: "Cluj"),
        category: ListingCategory(name: "Auto & Moto", slug: "auto-moto"),
        images: [
          ListingImage(id: 2, imageUrl: "https://via.placeholder.com/300x200/7C3AED/FFFFFF?text=Audi", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(hours: 5)),
        isFavorite: true,
      ),
      Listing(
        id: 3,
        title: "Apartament 3 camere, 2 băi - Centru Timișoara",
        slug: "apartament-3-camere-timisoara",
        price: 85000,
        currency: "EUR",
        description: "Apartament modern în centrul Timișoarei, 3 camere, 2 băi, balcon mare.",
        location: ListingLocation(city: "Timișoara", county: "Timiș"),
        category: ListingCategory(name: "Imobiliare", slug: "imobiliare"),
        images: [
          ListingImage(id: 3, imageUrl: "https://via.placeholder.com/300x200/10B981/FFFFFF?text=Casa", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 1)),
        isFavorite: false,
      ),
      Listing(
        id: 4,
        title: "Samsung Galaxy S23 Ultra 512GB - Garantie",
        slug: "samsung-galaxy-s23-ultra",
        price: 3800,
        currency: "RON",
        description: "Samsung Galaxy S23 Ultra 512GB, încă în garanție, folosit cu grijă.",
        location: ListingLocation(city: "Iași", county: "Iași"),
        category: ListingCategory(name: "Telefoane", slug: "telefoane"),
        images: [
          ListingImage(id: 4, imageUrl: "https://via.placeholder.com/300x200/8B5CF6/FFFFFF?text=Samsung", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 1)),
        isFavorite: false,
      ),
      Listing(
        id: 5,
        title: "BMW X5 2021 xDrive30d - Full service",
        slug: "bmw-x5-2021-xdrive30d",
        price: 45000,
        currency: "EUR",
        description: "BMW X5 2021, motor diesel, full service la reprezentanță, stare perfectă.",
        location: ListingLocation(city: "Brașov", county: "Brașov"),
        category: ListingCategory(name: "Auto & Moto", slug: "auto-moto"),
        images: [
          ListingImage(id: 5, imageUrl: "https://via.placeholder.com/300x200/EF4444/FFFFFF?text=BMW", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 2)),
        isFavorite: true,
      ),
    ];
  }

  // Generează mai multe anunțuri pentru lazy loading
  static List<Listing> getMoreListings(int page) {
    final baseListings = [
      Listing(
        id: 6 + (page - 1) * 5,
        title: "Laptop Gaming ASUS ROG Strix G15 - RTX 3060",
        slug: "laptop-gaming-asus-rog-strix-g15",
        price: 4500,
        currency: "RON",
        description: "Laptop gaming performant cu RTX 3060, perfect pentru gaming și lucru.",
        location: ListingLocation(city: "București", county: "București"),
        category: ListingCategory(name: "Electronice", slug: "electronice"),
        images: [
          ListingImage(id: 6, imageUrl: "https://via.placeholder.com/300x200/3B82F6/FFFFFF?text=Laptop", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 3)),
        isFavorite: false,
      ),
      Listing(
        id: 7 + (page - 1) * 5,
        title: "Bicicletă MTB Trek 29 - Cadru carbon",
        slug: "bicicleta-mtb-trek-29",
        price: 2500,
        currency: "RON",
        description: "Bicicletă mountain bike Trek cu cadru carbon, foarte ușoară și rapidă.",
        location: ListingLocation(city: "Cluj-Napoca", county: "Cluj"),
        category: ListingCategory(name: "Sport", slug: "sport"),
        images: [
          ListingImage(id: 7, imageUrl: "https://via.placeholder.com/300x200/10B981/FFFFFF?text=Bike", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 4)),
        isFavorite: false,
      ),
      Listing(
        id: 8 + (page - 1) * 5,
        title: "Căști Sony WH-1000XM4 - Noise Cancelling",
        slug: "casti-sony-wh-1000xm4",
        price: 800,
        currency: "RON",
        description: "Căști premium Sony cu noise cancelling activ, sunet excelent.",
        location: ListingLocation(city: "Timișoara", county: "Timiș"),
        category: ListingCategory(name: "Electronice", slug: "electronice"),
        images: [
          ListingImage(id: 8, imageUrl: "https://via.placeholder.com/300x200/8B5CF6/FFFFFF?text=Sony", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 5)),
        isFavorite: true,
      ),
      Listing(
        id: 9 + (page - 1) * 5,
        title: "Scaun Gaming DXRacer - Ergonom",
        slug: "scaun-gaming-dxracer",
        price: 1200,
        currency: "RON",
        description: "Scaun gaming ergonom DXRacer, foarte confortabil pentru gaming lung.",
        location: ListingLocation(city: "Iași", county: "Iași"),
        category: ListingCategory(name: "Casa", slug: "casa"),
        images: [
          ListingImage(id: 9, imageUrl: "https://via.placeholder.com/300x200/F59E0B/FFFFFF?text=Chair", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 6)),
        isFavorite: false,
      ),
      Listing(
        id: 10 + (page - 1) * 5,
        title: "Smartwatch Apple Watch Series 8 - 45mm",
        slug: "smartwatch-apple-watch-series-8",
        price: 2200,
        currency: "RON",
        description: "Apple Watch Series 8 45mm, GPS + Cellular, în stare perfectă.",
        location: ListingLocation(city: "Brașov", county: "Brașov"),
        category: ListingCategory(name: "Electronice", slug: "electronice"),
        images: [
          ListingImage(id: 10, imageUrl: "https://via.placeholder.com/300x200/4F46E5/FFFFFF?text=Watch", isPrimary: true),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 7)),
        isFavorite: true,
      ),
    ];

    return baseListings;
  }

  // Căutare în anunțurile demo
  static List<Listing> searchListings(String query) {
    final allListings = getInitialListings();
    return allListings.where((listing) {
      return listing.title.toLowerCase().contains(query.toLowerCase()) ||
             listing.description.toLowerCase().contains(query.toLowerCase()) ||
             listing.category.name.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Anunțuri după categorie
  static List<Listing> getListingsByCategory(String categorySlug) {
    final allListings = getInitialListings();
    return allListings.where((listing) {
      return listing.category.slug == categorySlug;
    }).toList();
  }

  // Toate anunțurile demo
  static List<Listing> getAllDemoListings() {
    return getInitialListings();
  }
}

