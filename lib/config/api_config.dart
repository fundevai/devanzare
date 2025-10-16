class ApiConfig {
  // URL-ul VPS-ului de-vanzare.ro
  static const String baseUrl = 'https://de-vanzare.ro/api';
  
  // Timeout pentru request-uri (în secunde)
  static const int requestTimeout = 30;
  
  // Headers pentru request-uri
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Endpoint-uri
  static const String premiumListingsEndpoint = '/listings/premium';
  static const String allListingsEndpoint = '/listings';
  static const String searchEndpoint = '/search';
  static const String favoriteEndpoint = '/favorite';
  // Integrare creare anunț (Imobiliare)
  static const String categoriesMinimalEndpoint = '/categories?minimal=true';
  static const String locationsEndpoint = '/locations';
  static const String uploadEndpoint = '/upload';
  static const String createListingEndpoint = '/create-listing';
  
  // Parametri default
  static const int defaultPageSize = 20;
  static const int defaultPremiumLimit = 10;

  // CORS (pentru rulare Flutter Web local). Dacă backendul nu expune CORS,
  // folosim un proxy read-only (returnează body-ul răspunsului).
  static const bool enableCorsProxyOnWeb = false;
  static const String corsProxyBase = 'https://api.allorigins.win/raw?url=';
}
