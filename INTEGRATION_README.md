# Integrarea API-ului de-vanzare.ro în Aplicația Flutter

## Prezentare Generală

Această integrare conectează aplicația Flutter `devanzare` cu API-ul de pe VPS-ul `de-vanzare.ro` pentru a afișa anunțurile reale în loc de datele demo statice.

## Structura Implementată

### 1. Modele de Date (`lib/models/`)
- **`listing.dart`** - Modele pentru anunțuri, imagini, locații și categorii
- **`listing.g.dart`** - Fișier generat pentru serializarea JSON

### 2. Serviciu API (`lib/services/`)
- **`api_service.dart`** - Serviciu pentru comunicarea cu API-ul VPS-ului
- Endpoint-uri implementate:
  - `getPremiumListings()` - Anunțuri premium
  - `getAllListings()` - Toate anunțurile cu paginare
  - `searchListings()` - Căutare anunțuri
  - `getListingDetails()` - Detalii anunț
  - `toggleFavorite()` - Adăugare/eliminare favorite
  - `getFavoriteListings()` - Anunțuri favorite

### 3. State Management (`lib/providers/`)
- **`listings_provider.dart`** - Provider pentru gestionarea stării anunțurilor
- Funcționalități:
  - Încărcare anunțuri premium
  - Paginare automată
  - Gestionare favorite
  - Gestionare erori
  - Loading states

### 4. Ecrane Actualizate
- **`main_screen.dart`** - Homepage cu anunțuri reale din API
- **`favorites_screen.dart`** - Ecran favorite cu anunțuri din API

## Configurare

### URL API
URL-ul API-ului este configurat în `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'https://de-vanzare.ro/api';
```

### Dependențe Adăugate
```yaml
dependencies:
  http: ^1.1.0
  provider: ^6.1.1
  json_annotation: ^4.8.1

dev_dependencies:
  json_serializable: ^6.7.1
  build_runner: ^2.4.7
```

## Utilizare

### 1. Încărcare Anunțuri Premium
```dart
final listingsProvider = Provider.of<ListingsProvider>(context, listen: false);
await listingsProvider.loadPremiumListings();
```

### 2. Gestionare Favorite
```dart
await listingsProvider.toggleFavorite(listingId);
```

### 3. Căutare Anunțuri
```dart
await listingsProvider.searchListings(query);
```

## Funcționalități Implementate

### Homepage
- ✅ Afișare anunțuri premium din API
- ✅ Loading states și gestionare erori
- ✅ Paginare automată la scroll
- ✅ Toggle favorite
- ✅ Formatare prețuri și date

### Ecran Favorite
- ✅ Încărcare anunțuri favorite din API
- ✅ Gestionare erori și loading states
- ✅ Toggle favorite cu actualizare în timp real
- ✅ Afișare în grid/listă

### State Management
- ✅ Provider pattern pentru state management
- ✅ Gestionare loading states
- ✅ Gestionare erori
- ✅ Actualizare automată UI

## API Endpoints Folosite

1. **GET** `/api/listings/premium` - Anunțuri premium
2. **GET** `/api/listings` - Toate anunțurile cu paginare
3. **GET** `/api/search` - Căutare anunțuri
4. **GET** `/api/listings/{slug}` - Detalii anunț
5. **POST** `/api/favorite/{id}` - Toggle favorite
6. **GET** `/api/favorite` - Anunțuri favorite

## Structura Datelor

### Listing Model
```dart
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
  final bool isFavorite;
}
```

## Gestionare Erori

- Afișare mesaje de eroare user-friendly
- Retry automat pentru operațiuni eșuate
- Fallback la starea anterioară în caz de eroare
- Logging pentru debugging

## Performanță

- Lazy loading pentru imagini
- Paginare pentru liste mari
- Cache pentru anunțuri frecvent accesate
- Optimizare re-render-uri cu Consumer pattern

## Următorii Pași

1. **Testare** - Testare pe dispozitive reale
2. **Optimizare** - Optimizare performanță și UX
3. **Funcționalități suplimentare**:
   - Filtrare avansată
   - Sortare anunțuri
   - Notificări push
   - Offline support

## Note Tehnice

- Aplicația folosește Provider pentru state management
- JSON serialization automată cu build_runner
- HTTP client pentru comunicarea cu API-ul
- Gestionare erori robustă
- UI responsive și modern

