import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import 'publish_success_screen.dart';
import 'sell/widgets/palette.dart';
import 'sell/widgets/price_row.dart';
import 'sell/widgets/labeled_dropdown.dart';
import 'sell/widgets/segmented_selector.dart';
import 'sell/sections/apartment_details_section.dart';
import 'sell/sections/house_sale_details_section.dart';
import 'sell/sections/house_rent_details_section.dart';
import 'sell/sections/land_details_section.dart';
import 'sell/sections/commercial_details_section.dart';
import 'sell/sections/other_properties_section.dart';
import 'sell/sections/parking_garages_section.dart';
import 'sell/sections/warehouse_sale_section.dart';
import 'sell/sections/warehouse_rent_section.dart';
import 'sell/sections/roommate_section.dart';
import 'sell/sections/international_section.dart';

class SellScreenManual extends StatefulWidget {
  final Function(int)? onTabChanged;
  final int? previousTabIndex;
  
  const SellScreenManual({Key? key, this.onTabChanged, this.previousTabIndex}) : super(key: key);

  @override
  _SellScreenManualState createState() => _SellScreenManualState();
}

class _SellScreenManualState extends State<SellScreenManual> {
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
  final Color success = Color(0xFF10B981);
  final Color warning = Color(0xFFF59E0B);
  final Color error = Color(0xFFEF4444);
  final Color info = Color(0xFF3B82F6);
  
  // Culori pentru tema întunecată (pentru această pagină)
  final Color darkBackground = Color(0xFF1F2937);
  final Color darkCardBackground = Color(0xFF374151);
  final Color darkText = Color(0xFFFFFFFF);
  final Color darkTextSecondary = Color(0xFFD1D5DB);

  // Controllere pentru fielduri
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController(text: 'Lazaret');
  final TextEditingController _contactPersonController = TextEditingController(text: 'Florin');
  final TextEditingController _emailController = TextEditingController(text: 'eneflorian@mail.com');
  final TextEditingController _phoneController = TextEditingController(text: '0761595151');
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _countyController = TextEditingController(text: 'Sibiu');
  final TextEditingController _cityController = TextEditingController(text: 'Sibiu');

  String _selectedCategory = '';
  String? _selectedCategorySlug;
  int? _selectedCategoryId;
  Map<String, int> _slugToCategoryId = {};
  int? _selectedLocationId;

  String _selectedCurrency = 'RON';
  String _selectedCondition = 'UTILIZAT';
  bool _isNegotiable = true;
  List<XFile> _pickedImages = [];
  bool _isSubmitting = false;
  int _titleCharCount = 0;
  int _descriptionCharCount = 0;
  
  // Câmpuri dinamice pentru Apartamente/Garsoniere
  String? _apartmentTransaction; // 'VINDE' | 'SCHIMBA'
  String? _sellerType; // 'PERSOANA_FIZICA' | 'PRIVAT'
  String? _compartmentation; // Decomandat, Semidecomandat, Nedecomandat, Circular
  final TextEditingController _usableAreaController = TextEditingController();
  String? _yearBuilt; // după 2000, 1990-2000, 1977-1990, înainte de 1977
  String? _floor; // Demisol, Parter, 1..10, 10 și peste, Mansardă

  bool get _isApartmentSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-apartamente-garsoniere-de-vanzare') ||
        s.startsWith('imobiliare-apartamente-garsoniere-de-inchiriat');
  }

  // Case de vânzare / închiriat
  String? _houseSellerType; // PRIVAT | FIRMA
  String? _houseTransaction; // VINDE | SCHIMBA
  String? _houseRooms; // 1 camera, 2 camere, 3 camere, 4 sau mai multe
  final TextEditingController _houseUsableAreaController = TextEditingController();
  String? _houseFurnished; // Complet, Partial, Nemobilata/neutilata (pentru vânzare)
  final TextEditingController _houseLandAreaController = TextEditingController(); // pentru închiriat
  String? _houseAdditionalInfo; // pivnita, mansarda, garaj, piscina, aer conditionat
  String? _houseHeatingType; // centrala de gaz, ...

  bool get _isHouseSaleSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-case-de-vanzare');
  }

  bool get _isHouseRentSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-case-de-inchiriat');
  }

  // Terenuri
  String? _landSellerType; // PRIVAT | FIRMA
  String? _landTransaction; // VINDE | SCHIMBA
  final TextEditingController _landUsableAreaController = TextEditingController();
  String? _landZoning; // EXTRAVILAN | INTRAVILAN

  bool get _isLandSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-terenuri');
  }

  // Birouri / Spații comerciale
  String? _commSellerType; // PRIVAT | FIRMA
  String? _commLeaseOrSale; // INCHIRIERE | VANZARE
  String? _commTransactionType; // VINDE | SCHIMBA
  final TextEditingController _commUsableAreaController = TextEditingController();

  bool get _isCommercialSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-birouri-spatii-comerciale');
  }

  // Alte proprietăți
  String? _otherSellerType; // PRIVAT | FIRMA
  String? _otherCategoryChoice; // Garaje, Locuri de veci, Altele
  String? _otherRooms;
  String? _otherPreference;

  bool get _isOtherPropertiesSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-alte-proprietati');
  }

  // Parcare și Garaje
  String? _parkSellerType; // PRIVAT | FIRMA
  String? _parkType; // Parcare interioara, Parcare exterioara, Garaj
  List<String> _parkSuitableFor = [];
  String? _parkCapacity; // UNU | MAI_MULTE
  final TextEditingController _parkAreaController = TextEditingController();
  List<String> _parkSecurity = [];
  String? _parkTransactionType; // VINDE | SCHIMBA

  bool get _isParkingSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    // We map via main category selection under "Parcări și Garaje" root
    return s.startsWith('imobiliare-parcari') || s.startsWith('imobiliare-parcari-si-garaje');
  }

  // Depozite și Hale (vânzare/închiriat)
  bool get _isWarehouseSaleSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-depozite-si-hale-de-vanzare');
  }
  bool get _isWarehouseRentSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-depozite-si-hale-de-inchiriat');
  }
  // State for warehouse sale
  String? _whSaleSellerType;
  final TextEditingController _whSaleHeightController = TextEditingController();
  List<String> _whSaleOtherFacilities = [];
  final TextEditingController _whSaleUsableAreaController = TextEditingController();
  final TextEditingController _whSaleLandAreaController = TextEditingController();
  final TextEditingController _whSaleAdminAreaController = TextEditingController();
  String? _whSalePropertyType;
  final TextEditingController _whSaleYearBuiltController = TextEditingController();
  List<String> _whSaleSafety = [];
  final TextEditingController _whSaleBuiltAreaController = TextEditingController();
  final TextEditingController _whSaleParkingSpotsController = TextEditingController();
  List<String> _whSaleAccess = [];
  List<String> _whSaleInfrastructure = [];
  String? _whSaleCondition;
  String? _whSaleTransactionType;

  // State for warehouse rent
  String? _whRentSellerType;
  String? _whRentPropertyType;
  final TextEditingController _whRentUsableAreaController = TextEditingController();
  final TextEditingController _whRentLandAreaController = TextEditingController();
  List<String> _whRentSecurity = [];
  List<String> _whRentAccess = [];
  List<String> _whRentInfrastructure = [];
  String? _whRentTransactionType;

  // Caut coleg
  bool get _isRoommateSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-caut-coleg');
  }
  String? _roomSellerType;
  String? _roomType;
  String? _roomFurnished;
  List<String> _roomMandatory = [];
  List<String> _roomAptFacilities = [];
  List<String> _roomAreaFacilities = [];
  List<String> _roomPetsAccepted = [];
  String? _roomTransactionType;

  // Internaționale
  bool get _isInternationalSelected {
    final s = (_selectedCategorySlug ?? '').toLowerCase();
    return s.startsWith('imobiliare-proprietati-internationale');
  }
  String? _intSellerType;
  String? _intLocation;
  final TextEditingController _intLocationDetailsController = TextEditingController();
  String? _intPropertyType;
  String? _intRooms;
  final TextEditingController _intBuildAreaController = TextEditingController();
  final TextEditingController _intLandAreaController = TextEditingController();
  List<String> _intSuitableFor = [];
  List<String> _intLocationType = [];
  List<String> _intFacilities = [];
  String? _intTransactionType;

  Future<void> _loadCategoriesAndLocations() async {
    await _refreshCategoryMapping();
    // Locații (căutăm Sibiu/Sibiu by default)
    final locations = await ApiService.getLocations();
    int? locationId;
    for (final loc in locations) {
      if (loc is Map<String, dynamic>) {
        final city = (loc['city'] ?? '').toString().toLowerCase();
        if (city == _cityController.text.toLowerCase()) {
          final id = loc['id'];
          if (id is int) locationId = id;
          break;
        }
      }
    }
    setState(() {
      _selectedLocationId = locationId;
    });
  }

  String _normalizeSlug(String input) => input.trim().toLowerCase();

  String _removeDiacritics(String input) {
    return input
        .replaceAll('ă', 'a')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('ș', 's')
        .replaceAll('ş', 's')
        .replaceAll('ț', 't')
        .replaceAll('ţ', 't')
        .replaceAll('Ă', 'a')
        .replaceAll('Â', 'a')
        .replaceAll('Î', 'i')
        .replaceAll('Ș', 's')
        .replaceAll('Ş', 's')
        .replaceAll('Ț', 't')
        .replaceAll('Ţ', 't');
  }

  List<String> _slugCandidates(String slug) {
    final base = _removeDiacritics(_normalizeSlug(slug));
    final hyphen = base.replaceAll('/', '-');
    final slash = base.replaceAll('-', '/');
    final parts = base.split(RegExp(r'[\-/]'));
    final tail = parts.isNotEmpty ? parts.last : base;
    final set = <String>{base, hyphen, slash, tail};
    return set.toList();
  }

  Future<void> _refreshCategoryMapping() async {
    try {
      final categories = await ApiService.getMinimalCategories();
      final Map<String, int> mapping = {};
      void traverse(dynamic node) {
        if (node is Map<String, dynamic>) {
          final slug = (node['slug'] ?? node['path'] ?? '').toString();
          final id = node['id'];
          if (slug.isNotEmpty && id is int) {
            for (final key in _slugCandidates(slug)) {
              mapping.putIfAbsent(key, () => id);
            }
          }
          final children = (node['children'] ?? node['subcategories'] ?? node['items']) as dynamic;
          if (children is List) {
            for (final child in children) traverse(child);
          }
        }
      }
      for (final item in categories) traverse(item);
      setState(() {
        _slugToCategoryId = mapping;
      });
    } catch (_) {}
  }

  Future<bool> _resolveCategoryIdIfNeeded(String slug) async {
    final candidates = _slugCandidates(slug);
    int? id;
    for (final key in candidates) {
      id = _slugToCategoryId[key];
      if (id != null) break;
    }
    if (id == null) {
      await _refreshCategoryMapping();
      for (final key in candidates) {
        id = _slugToCategoryId[key];
        if (id != null) break;
      }
    }
    if (id != null) {
      setState(() => _selectedCategoryId = id);
      return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _titleController.addListener(() {
      setState(() {
        _titleCharCount = _titleController.text.length;
      });
    });
    _descriptionController.addListener(() {
      setState(() {
        _descriptionCharCount = _descriptionController.text.length;
      });
    });
    _loadCategoriesAndLocations();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactPersonController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _usableAreaController.dispose();
    _houseUsableAreaController.dispose();
    _houseLandAreaController.dispose();
    _landUsableAreaController.dispose();
    _commUsableAreaController.dispose();
    _parkAreaController.dispose();
    _whSaleHeightController.dispose();
    _whSaleUsableAreaController.dispose();
    _whSaleLandAreaController.dispose();
    _whSaleAdminAreaController.dispose();
    _whSaleYearBuiltController.dispose();
    _whSaleBuiltAreaController.dispose();
    _whSaleParkingSpotsController.dispose();
    _whRentUsableAreaController.dispose();
    _whRentLandAreaController.dispose();
    _intLocationDetailsController.dispose();
    _intBuildAreaController.dispose();
    _intLandAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundSecondary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Conținut scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Secțiunea de upload foto
                    _buildPhotoUploadSection(),
                    
                    SizedBox(height: 24),
                    
                    // Field pentru titlu
                    _buildTitleField(),
                    
                    SizedBox(height: 16),
                    
                    // Field pentru categorie
                    _buildCategoryField(),
                    
                    SizedBox(height: 16),
                    
                    // Field pentru descriere
                    _buildDescriptionField(),
                    
                    SizedBox(height: 24),
                    
                    // Secțiunea date de contact
                    if (_isApartmentSelected)
                      ApartmentDetailsSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                        transactionType: _apartmentTransaction,
                        onTransactionChanged: (v) => setState(() => _apartmentTransaction = v),
                        sellerType: _sellerType,
                        onSellerTypeChanged: (v) => setState(() => _sellerType = v),
                        compartmentation: _compartmentation,
                        onCompartmentationChanged: (v) => setState(() => _compartmentation = v),
                        usableAreaController: _usableAreaController,
                        yearBuilt: _yearBuilt,
                        onYearBuiltChanged: (v) => setState(() => _yearBuilt = v),
                        floor: _floor,
                        onFloorChanged: (v) => setState(() => _floor = v),
                      ),
                    if (_isApartmentSelected) SizedBox(height: 24),
                    if (_isHouseSaleSelected)
                      HouseSaleDetailsSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                        sellerType: _houseSellerType,
                        onSellerTypeChanged: (v) => setState(() => _houseSellerType = v),
                        rooms: _houseRooms,
                        onRoomsChanged: (v) => setState(() => _houseRooms = v),
                        transactionType: _houseTransaction,
                        onTransactionChanged: (v) => setState(() => _houseTransaction = v),
                        usableAreaController: _houseUsableAreaController,
                        furnished: _houseFurnished,
                        onFurnishedChanged: (v) => setState(() => _houseFurnished = v),
                      ),
                    if (_isHouseSaleSelected) SizedBox(height: 24),
                    if (_isHouseRentSelected)
                      HouseRentDetailsSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                        sellerType: _houseSellerType,
                        onSellerTypeChanged: (v) => setState(() => _houseSellerType = v),
                        rooms: _houseRooms,
                        onRoomsChanged: (v) => setState(() => _houseRooms = v),
                        transactionType: _houseTransaction,
                        onTransactionChanged: (v) => setState(() => _houseTransaction = v),
                        usableAreaController: _houseUsableAreaController,
                        additionalInfo: _houseAdditionalInfo,
                        onAdditionalInfoChanged: (v) => setState(() => _houseAdditionalInfo = v),
                        landAreaController: _houseLandAreaController,
                        heatingType: _houseHeatingType,
                        onHeatingTypeChanged: (v) => setState(() => _houseHeatingType = v),
                      ),
                    if (_isHouseRentSelected) SizedBox(height: 24),
                    if (_isLandSelected)
                      LandDetailsSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                        sellerType: _landSellerType,
                        onSellerTypeChanged: (v) => setState(() => _landSellerType = v),
                        landAreaController: _landUsableAreaController,
                        zoning: _landZoning,
                        onZoningChanged: (v) => setState(() => _landZoning = v),
                        transactionType: _landTransaction,
                        onTransactionChanged: (v) => setState(() => _landTransaction = v),
                      ),
                    if (_isLandSelected) SizedBox(height: 24),
                    if (_isCommercialSelected)
                      CommercialDetailsSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _commSellerType,
                        onSellerTypeChanged: (v) => setState(() => _commSellerType = v),
                        leaseOrSale: _commLeaseOrSale,
                        onLeaseOrSaleChanged: (v) => setState(() => _commLeaseOrSale = v),
                        transactionType: _commTransactionType,
                        onTransactionChanged: (v) => setState(() => _commTransactionType = v),
                        usableAreaController: _commUsableAreaController,
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                      ),
                    if (_isCommercialSelected) SizedBox(height: 24),
                    if (_isOtherPropertiesSelected)
                      OtherPropertiesSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _otherSellerType,
                        onSellerTypeChanged: (v) => setState(() => _otherSellerType = v),
                        categoryChoice: _otherCategoryChoice,
                        onCategoryChoiceChanged: (v) => setState(() => _otherCategoryChoice = v),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                        rooms: _otherRooms,
                        onRoomsChanged: (v) => setState(() => _otherRooms = v),
                        preference: _otherPreference,
                        onPreferenceChanged: (v) => setState(() => _otherPreference = v),
                      ),
                    if (_isOtherPropertiesSelected) SizedBox(height: 24),
                    if (_isParkingSelected)
                      ParkingGaragesSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _parkSellerType,
                        onSellerTypeChanged: (v) => setState(() => _parkSellerType = v),
                        parkingType: _parkType,
                        onParkingTypeChanged: (v) => setState(() => _parkType = v),
                        suitableFor: _parkSuitableFor,
                        onSuitableForChanged: (v) => setState(() => _parkSuitableFor = v),
                        capacity: _parkCapacity,
                        onCapacityChanged: (v) => setState(() => _parkCapacity = v),
                        areaController: _parkAreaController,
                        security: _parkSecurity,
                        onSecurityChanged: (v) => setState(() => _parkSecurity = v),
                        transactionType: _parkTransactionType,
                        onTransactionChanged: (v) => setState(() => _parkTransactionType = v),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                      ),
                    if (_isParkingSelected) SizedBox(height: 24),
                    if (_isWarehouseSaleSelected)
                      WarehouseSaleSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _whSaleSellerType,
                        onSellerTypeChanged: (v) => setState(() => _whSaleSellerType = v),
                        heightController: _whSaleHeightController,
                        otherFacilities: _whSaleOtherFacilities,
                        onOtherFacilitiesChanged: (v) => setState(() => _whSaleOtherFacilities = v),
                        usableAreaController: _whSaleUsableAreaController,
                        landAreaController: _whSaleLandAreaController,
                        adminAreaController: _whSaleAdminAreaController,
                        propertyType: _whSalePropertyType,
                        onPropertyTypeChanged: (v) => setState(() => _whSalePropertyType = v),
                        yearBuiltController: _whSaleYearBuiltController,
                        safety: _whSaleSafety,
                        onSafetyChanged: (v) => setState(() => _whSaleSafety = v),
                        builtAreaController: _whSaleBuiltAreaController,
                        parkingSpotsController: _whSaleParkingSpotsController,
                        access: _whSaleAccess,
                        onAccessChanged: (v) => setState(() => _whSaleAccess = v),
                        infrastructure: _whSaleInfrastructure,
                        onInfrastructureChanged: (v) => setState(() => _whSaleInfrastructure = v),
                        condition: _whSaleCondition,
                        onConditionChanged: (v) => setState(() => _whSaleCondition = v),
                        transactionType: _whSaleTransactionType,
                        onTransactionChanged: (v) => setState(() => _whSaleTransactionType = v),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                      ),
                    if (_isWarehouseSaleSelected) SizedBox(height: 24),
                    if (_isWarehouseRentSelected)
                      WarehouseRentSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _whRentSellerType,
                        onSellerTypeChanged: (v) => setState(() => _whRentSellerType = v),
                        propertyType: _whRentPropertyType,
                        onPropertyTypeChanged: (v) => setState(() => _whRentPropertyType = v),
                        usableAreaController: _whRentUsableAreaController,
                        landAreaController: _whRentLandAreaController,
                        security: _whRentSecurity,
                        onSecurityChanged: (v) => setState(() => _whRentSecurity = v),
                        access: _whRentAccess,
                        onAccessChanged: (v) => setState(() => _whRentAccess = v),
                        infrastructure: _whRentInfrastructure,
                        onInfrastructureChanged: (v) => setState(() => _whRentInfrastructure = v),
                        transactionType: _whRentTransactionType,
                        onTransactionChanged: (v) => setState(() => _whRentTransactionType = v),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                      ),
                    if (_isWarehouseRentSelected) SizedBox(height: 24),
                    if (_isRoommateSelected)
                      RoommateSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _roomSellerType,
                        onSellerTypeChanged: (v) => setState(() => _roomSellerType = v),
                        roomType: _roomType,
                        onRoomTypeChanged: (v) => setState(() => _roomType = v),
                        furnished: _roomFurnished,
                        onFurnishedChanged: (v) => setState(() => _roomFurnished = v),
                        mandatoryContrib: _roomMandatory,
                        onMandatoryContribChanged: (v) => setState(() => _roomMandatory = v),
                        apartmentFacilities: _roomAptFacilities,
                        onApartmentFacilitiesChanged: (v) => setState(() => _roomAptFacilities = v),
                        areaFacilities: _roomAreaFacilities,
                        onAreaFacilitiesChanged: (v) => setState(() => _roomAreaFacilities = v),
                        petsAccepted: _roomPetsAccepted,
                        onPetsAcceptedChanged: (v) => setState(() => _roomPetsAccepted = v),
                        transactionType: _roomTransactionType,
                        onTransactionChanged: (v) => setState(() => _roomTransactionType = v),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                      ),
                    if (_isRoommateSelected) SizedBox(height: 24),
                    if (_isInternationalSelected)
                      InternationalSection(
                        palette: SellPalette(
                          primary: primary,
                          primaryDark: primaryDark,
                          backgroundPrimary: backgroundPrimary,
                          backgroundSecondary: backgroundSecondary,
                          backgroundTertiary: backgroundTertiary,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          textTertiary: textTertiary,
                        ),
                        sellerType: _intSellerType,
                        onSellerTypeChanged: (v) => setState(() => _intSellerType = v),
                        location: _intLocation,
                        onLocationChanged: (v) => setState(() => _intLocation = v),
                        locationDetailsController: _intLocationDetailsController,
                        propertyType: _intPropertyType,
                        onPropertyTypeChanged: (v) => setState(() => _intPropertyType = v),
                        rooms: _intRooms,
                        onRoomsChanged: (v) => setState(() => _intRooms = v),
                        buildAreaController: _intBuildAreaController,
                        landAreaController: _intLandAreaController,
                        suitableFor: _intSuitableFor,
                        onSuitableForChanged: (v) => setState(() => _intSuitableFor = v),
                        locationType: _intLocationType,
                        onLocationTypeChanged: (v) => setState(() => _intLocationType = v),
                        facilities: _intFacilities,
                        onFacilitiesChanged: (v) => setState(() => _intFacilities = v),
                        transactionType: _intTransactionType,
                        onTransactionChanged: (v) => setState(() => _intTransactionType = v),
                        priceController: _priceController,
                        currency: _selectedCurrency,
                        onCurrencyChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
                        negotiable: _isNegotiable,
                        onNegotiableChanged: (v) => setState(() => _isNegotiable = v),
                      ),
                    if (_isInternationalSelected) SizedBox(height: 24),
                    _buildContactSection(),
                    
                    SizedBox(height: 24),
                    
                    // Butonul de previzualizare
                    _buildPreviewButton(),
                    
                    SizedBox(height: 16),
                    
                    // Butonul principal de publicare
                    _buildPublishButton(),
                    
                    SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close, color: textPrimary, size: 28),
            onPressed: () {
              // Comută înapoi la tab-ul anterior și închide route-ul curent
              if (widget.onTabChanged != null) {
                widget.onTabChanged!(widget.previousTabIndex ?? 0);
              }
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Publică un anunț nou',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Dă cât mai multe detalii!',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.all(12),
            itemCount: _pickedImages.length + 1,
            separatorBuilder: (_, __) => SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == _pickedImages.length) {
                return GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: backgroundTertiary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: primary.withOpacity(0.3), width: 2),
                    ),
                    child: Icon(Icons.add_a_photo, color: primary),
                  ),
                );
              }
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_pickedImages[index].path),
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Adaugă fotografii (prima va fi principală)',
          style: TextStyle(color: textSecondary),
        ),
      ],
    );
  }

  Widget _buildPhotoIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: backgroundTertiary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primary.withOpacity(0.3), width: 2),
          ),
          child: Icon(
            icon,
            color: primary,
            size: 30,
          ),
        ),
      ],
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Titlul anunțului*',
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: _titleController,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              hintText: 'ex.: iPhone 11, încă în garanție',
              hintStyle: TextStyle(color: textTertiary),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ),
        SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Introdu cel puțin 16 caractere',
              style: TextStyle(
                color: textSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              '$_titleCharCount/70',
              style: TextStyle(
                color: textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categorie*',
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: ListTile(
            title: Text(
              _selectedCategorySlug == null ? 'Alege subcategoria' : _selectedCategory,
              style: TextStyle(
                color: _selectedCategorySlug == null ? textTertiary : textPrimary,
              ),
            ),
            trailing: Icon(Icons.keyboard_arrow_down, color: textPrimary),
            onTap: _showMainCategoriesFullScreen,
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Descriere*',
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: _descriptionController,
            maxLines: 4,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              hintText: 'Încearcă să scrii ce ai vrea tu să afli dacă te-ai uita la acest anunț :)',
              hintStyle: TextStyle(color: textTertiary),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ),
        SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Introdu cel puțin 40 caractere',
              style: TextStyle(
                color: textSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              '$_descriptionCharCount/9000',
              style: TextStyle(
                color: textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  

  Widget _buildHousePriceRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFE5E7EB)),
            ),
            child: TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: textPrimary),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(12),
                hintText: 'Preț',
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: DropdownButton<String>(
            value: _selectedCurrency,
            underline: SizedBox.shrink(),
            items: ['RON','EUR','USD','GBP','EGLD'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _selectedCurrency = v ?? 'EUR'),
          ),
        ),
        SizedBox(width: 12),
        Row(children: [
          Switch(value: _isNegotiable, onChanged: (v) => setState(() => _isNegotiable = v)),
          Text('Negociabil', style: TextStyle(color: textPrimary)),
        ])
      ],
    );
  }

  Widget _buildHouseSaleDetailsSection() {
    final rooms = ['1 cameră','2 camere','3 camere','4 sau mai multe'];
    final seller = {'PRIVAT': 'Privat', 'FIRMA': 'Firmă'};
    final furnish = ['Complet','Partial','Nemobilata/neutilata'];
    Widget buildSegmented(String label, String? value, Map<String, String> items, void Function(String) onSelect) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Row(
            children: items.entries.map((entry) {
              final selected = value == entry.key;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => onSelect(entry.key)),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    margin: EdgeInsets.only(right: entry.key == items.keys.last ? 0 : 8),
                    decoration: BoxDecoration(
                      color: selected ? primary.withOpacity(0.08) : backgroundPrimary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: selected ? primary : Color(0xFFE5E7EB), width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        entry.value,
                        style: TextStyle(color: selected ? primaryDark : textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    Widget buildDropdown(String label, String? value, List<String> items, void Function(String?) onChanged) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFE5E7EB)),
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: SizedBox.shrink(),
              hint: Text('Selectează', style: TextStyle(color: textTertiary)),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      );
    }

    // Set default currency for this flow
    if (_selectedCurrency != 'EUR' && _isHouseSaleSelected) {
      _selectedCurrency = 'EUR';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalii casă (vânzare)', style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        buildSegmented('Tip vânzător*', _houseSellerType, seller, (v) => _houseSellerType = v),
        SizedBox(height: 12),
        buildDropdown('Camere', _houseRooms, rooms, (v) => setState(() => _houseRooms = v)),
        SizedBox(height: 12),
        buildSegmented('Tip tranzacție*', _houseTransaction, {'VINDE':'Vinde','SCHIMBA':'Schimb'}, (v) => _houseTransaction = v),
        SizedBox(height: 12),
        _buildHousePriceRow(),
        SizedBox(height: 12),
        Text('Suprafață utilă (m²)', style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: _houseUsableAreaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 120',
            ),
          ),
        ),
        SizedBox(height: 12),
        buildDropdown('Locuință mobilată/utilată', _houseFurnished, furnish, (v) => setState(() => _houseFurnished = v)),
      ],
    );
  }

  Widget _buildHouseRentDetailsSection() {
    final rooms = ['1 cameră','2 camere','3 camere','4 sau mai multe'];
    final seller = {'PRIVAT': 'Privat', 'FIRMA': 'Firmă'};
    final additional = ['pivnita','mansarda','garaj','piscina','aer conditionat'];
    final heating = ['centrala de gaz','centrala pe carbune','biomasa','pompa de caldura','panouri de caldura','panouri solare','sistem geotermal'];

    Widget buildSegmented(String label, String? value, Map<String, String> items, void Function(String) onSelect) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Row(
            children: items.entries.map((entry) {
              final selected = value == entry.key;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => onSelect(entry.key)),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    margin: EdgeInsets.only(right: entry.key == items.keys.last ? 0 : 8),
                    decoration: BoxDecoration(
                      color: selected ? primary.withOpacity(0.08) : backgroundPrimary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: selected ? primary : Color(0xFFE5E7EB), width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        entry.value,
                        style: TextStyle(color: selected ? primaryDark : textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    Widget buildDropdown(String label, String? value, List<String> items, void Function(String?) onChanged) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFE5E7EB)),
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: SizedBox.shrink(),
              hint: Text('Selectează', style: TextStyle(color: textTertiary)),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      );
    }

    // Set default currency for this flow
    if (_selectedCurrency != 'EUR' && _isHouseRentSelected) {
      _selectedCurrency = 'EUR';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalii casă (închiriere)', style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        buildSegmented('Tip vânzător*', _houseSellerType, seller, (v) => _houseSellerType = v),
        SizedBox(height: 12),
        buildDropdown('Camere', _houseRooms, rooms, (v) => setState(() => _houseRooms = v)),
        SizedBox(height: 12),
        buildSegmented('Tip tranzacție*', _houseTransaction, {'VINDE':'Vinde','SCHIMBA':'Schimb'}, (v) => _houseTransaction = v),
        SizedBox(height: 12),
        _buildHousePriceRow(),
        SizedBox(height: 12),
        Text('Suprafață utilă (m²)', style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: _houseUsableAreaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 120',
            ),
          ),
        ),
        SizedBox(height: 12),
        buildDropdown('Informații suplimentare', _houseAdditionalInfo, additional, (v) => setState(() => _houseAdditionalInfo = v)),
        SizedBox(height: 12),
        Text('Suprafață teren (m²)', style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: _houseLandAreaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 300',
            ),
          ),
        ),
        SizedBox(height: 12),
        buildDropdown('Tip încălzire', _houseHeatingType, heating, (v) => setState(() => _houseHeatingType = v)),
      ],
    );
  }

  Widget _buildLandDetailsSection() {
    final seller = {'PRIVAT': 'Privat', 'FIRMA': 'Firmă'};
    Widget buildSegmented(String label, String? value, Map<String, String> items, void Function(String) onSelect) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Row(
            children: items.entries.map((entry) {
              final selected = value == entry.key;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => onSelect(entry.key)),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    margin: EdgeInsets.only(right: entry.key == items.keys.last ? 0 : 8),
                    decoration: BoxDecoration(
                      color: selected ? primary.withOpacity(0.08) : backgroundPrimary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: selected ? primary : Color(0xFFE5E7EB), width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        entry.value,
                        style: TextStyle(color: selected ? primaryDark : textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    // Set EUR default for land categories
    if (_selectedCurrency != 'EUR' && _isLandSelected) {
      _selectedCurrency = 'EUR';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalii teren', style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        buildSegmented('Tip vânzător*', _landSellerType, seller, (v) => _landSellerType = v),
        SizedBox(height: 12),
        // Suprafață teren (m²)
        Text('Suprafață (m²)', style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: _landUsableAreaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 500',
            ),
          ),
        ),
        SizedBox(height: 12),
        // Extravilan / Intravilan
        buildSegmented('Zonare', _landZoning, {'EXTRAVILAN':'Extravilan','INTRAVILAN':'Intravilan'}, (v) => _landZoning = v),
        SizedBox(height: 12),
        // Vinde / La schimb
        buildSegmented('Tip tranzacție*', _landTransaction, {'VINDE':'Vinde','SCHIMBA':'La schimb'}, (v) => _landTransaction = v),
        SizedBox(height: 12),
        // Preț + Monedă + Negociabil
        _buildHousePriceRow(),
      ],
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date de contact',
          style: TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        if (!_isApartmentSelected) _buildPriceAndOptions(),
        if (!_isApartmentSelected) SizedBox(height: 16),
        
        // Localizare cu hartă
        _buildLocationField(),
        
        SizedBox(height: 16),
        
        // Persoana de contact
        _buildContactField(
          'Persoana de contact*',
          _contactPersonController,
          Icons.check_circle,
          success,
        ),
        
        SizedBox(height: 16),
        
        // Email
        _buildContactField(
          'Adresa de e-mail*',
          _emailController,
          Icons.check_circle,
          success,
        ),
        
        SizedBox(height: 16),
        
        // Telefon
        _buildContactField(
          'Număr de telefon',
          _phoneController,
          Icons.check_circle,
          success,
        ),
      ],
    );
  }

  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Localizare*',
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              TextField(
                controller: _cityController,
                style: TextStyle(color: textPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
                  hintText: 'Oraș (ex. Sibiu)',
                ),
                onChanged: (_) => _loadCategoriesAndLocations(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceAndOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Preț și opțiuni', style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundPrimary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFFE5E7EB)),
                ),
                child: TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: textPrimary),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(12),
                    hintText: 'Preț',
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: backgroundPrimary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Color(0xFFE5E7EB)),
              ),
              child: DropdownButton<String>(
                value: _selectedCurrency,
                underline: SizedBox.shrink(),
                items: ['RON','EUR','USD','GBP','EGLD'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _selectedCurrency = v ?? 'RON'),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        if (!_isApartmentSelected)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: backgroundPrimary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Color(0xFFE5E7EB)),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedCondition,
                    underline: SizedBox.shrink(),
                    isExpanded: true,
                    items: ['NOU','UTILIZAT','REFACUT'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _selectedCondition = v ?? 'UTILIZAT'),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Row(children: [
                Switch(value: _isNegotiable, onChanged: (v) => setState(() => _isNegotiable = v)),
                Text('Negociabil', style: TextStyle(color: textPrimary)),
              ])
            ],
          ),
      ],
    );
  }

  Widget _buildContactField(String label, TextEditingController controller, IconData icon, Color iconColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              suffixIcon: Icon(icon, color: iconColor, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewButton() {
    return Center(
      child: GestureDetector(
        onTap: () {
          // TODO: Implement preview functionality
        },
        child: Text(
          'Previzualizează anunțul',
          style: TextStyle(
            color: primary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  Widget _buildPublishButton() {
    return Container(
      width: double.infinity,
      height: 56,
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, secondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _publishAd();
          },
          child: Center(
            child: Text(
              'Publică un anunț',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _publishAd() async {
    if (_isSubmitting) return;
    // Validare minimă conform API
    if (_titleController.text.trim().length < 16) {
      _showErrorDialog('Titlul trebuie să aibă cel puțin 16 caractere');
      return;
    }
    if (_descriptionController.text.trim().length < 40) {
      _showErrorDialog('Descrierea trebuie să aibă cel puțin 40 caractere');
      return;
    }
    if (_selectedCategorySlug == null) {
      _showErrorDialog('Te rugăm să selectezi o subcategorie');
      return;
    }
    if (_selectedCategoryId == null) {
      final ok = await _resolveCategoryIdIfNeeded(_selectedCategorySlug!);
      if (!ok) {
        _showErrorDialog('Nu am găsit ID-ul categoriei selectate. Reîncearcă.');
        return;
      }
    }
    if (_selectedLocationId == null) {
      _showErrorDialog('Completează orașul pentru a selecta locația.');
      return;
    }
    if (_priceController.text.trim().isEmpty) {
      _showErrorDialog('Introdu prețul.');
      return;
    }
    // Validări specifice pentru apartamente
    if (_isApartmentSelected) {
      if (_apartmentTransaction == null) {
        _showErrorDialog('Selectează tipul de tranzacție (Vinde/Schimb).');
        return;
      }
      if (_sellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Persoană fizică/Privat).');
        return;
      }
    }
    // Validări Birouri/Comercial
    if (_isCommercialSelected) {
      if (_commSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      // dacă alege VINDE, prețul deja este obligatoriu
    }
    // Validări Alte proprietăți
    if (_isOtherPropertiesSelected) {
      if (_otherSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
    }
    // Validări Parcare/Garaje
    if (_isParkingSelected) {
      if (_parkSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_parkTransactionType == 'VINDE' && _priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    // Validări pentru case
    if (_isHouseSaleSelected || _isHouseRentSelected) {
      if (_houseSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_houseTransaction == null) {
        _showErrorDialog('Selectează tipul de tranzacție (Vinde/Schimb).');
        return;
      }
    }
    // Validări pentru terenuri
    if (_isLandSelected) {
      if (_landSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_landTransaction == null) {
        _showErrorDialog('Selectează tipul de tranzacție (Vinde/La schimb).');
        return;
      }
    }
    // Validări pentru Birouri
    if (_isCommercialSelected) {
      if (_commSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_commTransactionType == 'VINDE' && _priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    // Validări pentru Alte proprietăți
    if (_isOtherPropertiesSelected) {
      if (_otherSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    // Validări Parcare/Garaje (deja adăugate mai sus)
    // Validări pentru Depozite/Hale vânzare
    if (_isWarehouseSaleSelected) {
      if (_whSaleSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_whSaleTransactionType == 'VINDE' && _priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    // Validări pentru Depozite/Hale închiriat
    if (_isWarehouseRentSelected) {
      if (_whRentSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_whRentTransactionType == 'VINDE' && _priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    // Validări pentru Caut coleg
    if (_isRoommateSelected) {
      if (_roomSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_roomTransactionType == 'VINDE' && _priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    // Validări pentru Internaționale
    if (_isInternationalSelected) {
      if (_intSellerType == null) {
        _showErrorDialog('Selectează tipul vânzătorului (Privat/Firmă).');
        return;
      }
      if (_intTransactionType == 'VINDE' && _priceController.text.trim().isEmpty) {
        _showErrorDialog('Introdu prețul.');
        return;
      }
    }
    final phone = _phoneController.text.trim();
    // Validare robustă: păstrăm doar cifrele
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    if (!(digitsOnly.length == 10 && digitsOnly.startsWith('07'))) {
      _showErrorDialog('Telefon invalid. Trebuie să înceapă cu 07 și să aibă 10 cifre.');
      return;
    }
    // Normalizăm câmpul pentru POST
    _phoneController.text = digitsOnly;

    setState(() => _isSubmitting = true);
    _submitListing().whenComplete(() => setState(() => _isSubmitting = false));
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage(imageQuality: 85);
    if (images != null && images.isNotEmpty) {
      setState(() => _pickedImages = images);
    }
  }

  Future<void> _submitListing() async {
    // 1) Upload imagini dacă există
    final List<String> uploadedUrls = [];
    for (final img in _pickedImages) {
      try {
        final bytes = await img.readAsBytes();
        final url = await ApiService.uploadImageSingle(Uri.file(img.path), bytes, fileName: img.name);
        if (url != null) uploadedUrls.add(url);
      } catch (_) {}
    }

    // 2) Construim câmpurile pentru multipart/form-data
    final Map<String, String> fields = {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'categoryId': _selectedCategoryId!.toString(),
      'locationId': _selectedLocationId!.toString(),
      'price': _priceController.text.trim(),
      'currency': _selectedCurrency,
      'negotiable': _isNegotiable.toString(),
      'firstName': _contactPersonController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
    };

    // Câmpuri suplimentare pentru apartamente
    if (_isApartmentSelected) {
      if (_apartmentTransaction != null) fields['transactionType'] = _apartmentTransaction!; // VINDE/SCHIMBA
      if (_sellerType != null) fields['sellerType'] = _sellerType!; // PERSOANA_FIZICA/PRIVAT
      if (_compartmentation != null) fields['compartmentation'] = _compartmentation!;
      if (_usableAreaController.text.trim().isNotEmpty) fields['usableArea'] = _usableAreaController.text.trim();
      if (_yearBuilt != null) fields['yearBuilt'] = _yearBuilt!;
      if (_floor != null) fields['floor'] = _floor!;
    }

    // Câmpuri suplimentare pentru case de vânzare/închiriat
    if (_isHouseSaleSelected || _isHouseRentSelected) {
      if (_houseSellerType != null) fields['sellerType'] = _houseSellerType!; // PRIVAT/FIRMA
      if (_houseTransaction != null) fields['transactionType'] = _houseTransaction!; // VINDE/SCHIMBA
      if (_houseRooms != null) fields['rooms'] = _houseRooms!;
      if (_houseUsableAreaController.text.trim().isNotEmpty) fields['usableArea'] = _houseUsableAreaController.text.trim();
      if (_isHouseSaleSelected) {
        if (_houseFurnished != null) fields['furnished'] = _houseFurnished!;
      }
      if (_isHouseRentSelected) {
        if (_houseAdditionalInfo != null) fields['additionalInfo'] = _houseAdditionalInfo!;
        if (_houseLandAreaController.text.trim().isNotEmpty) fields['landArea'] = _houseLandAreaController.text.trim();
        if (_houseHeatingType != null) fields['heatingType'] = _houseHeatingType!;
      }
    }

    // Câmpuri suplimentare pentru terenuri
    if (_isLandSelected) {
      if (_landSellerType != null) fields['sellerType'] = _landSellerType!;
      if (_landTransaction != null) fields['transactionType'] = _landTransaction!; // VINDE/SCHIMBA
      if (_landUsableAreaController.text.trim().isNotEmpty) fields['landArea'] = _landUsableAreaController.text.trim();
      if (_landZoning != null) fields['zoning'] = _landZoning!; // EXTRAVILAN/INTRAVILAN
    }

    // Birouri/Comercial
    if (_isCommercialSelected) {
      if (_commSellerType != null) fields['sellerType'] = _commSellerType!;
      if (_commLeaseOrSale != null) fields['leaseOrSale'] = _commLeaseOrSale!; // INCHIRIERE/VANZARE
      if (_commTransactionType != null) fields['transactionType'] = _commTransactionType!; // VINDE/SCHIMBA
      if (_commUsableAreaController.text.trim().isNotEmpty) fields['usableArea'] = _commUsableAreaController.text.trim();
    }
    // Alte proprietăți
    if (_isOtherPropertiesSelected) {
      if (_otherSellerType != null) fields['sellerType'] = _otherSellerType!;
      if (_otherCategoryChoice != null) fields['otherCategory'] = _otherCategoryChoice!;
      if (_otherRooms != null) fields['rooms'] = _otherRooms!;
      if (_otherPreference != null) fields['preference'] = _otherPreference!;
    }
    // Parcare/Garaje
    if (_isParkingSelected) {
      if (_parkSellerType != null) fields['sellerType'] = _parkSellerType!;
      if (_parkType != null) fields['parkingType'] = _parkType!;
      if (_parkSuitableFor.isNotEmpty) fields['suitableFor'] = _parkSuitableFor.join(',');
      if (_parkCapacity != null) fields['capacity'] = _parkCapacity!;
      if (_parkAreaController.text.trim().isNotEmpty) fields['area'] = _parkAreaController.text.trim();
      if (_parkSecurity.isNotEmpty) fields['security'] = _parkSecurity.join(',');
      if (_parkTransactionType != null) fields['transactionType'] = _parkTransactionType!;
    }

    if (!_isApartmentSelected && !_isHouseSaleSelected && !_isHouseRentSelected) {
      // Doar pentru alte categorii păstrăm condition
      fields['condition'] = _selectedCondition;
    }

    // Birouri/Comercial payload
    if (_isCommercialSelected) {
      if (_commSellerType != null) fields['sellerType'] = _commSellerType!;
      if (_commLeaseOrSale != null) fields['leaseOrSale'] = _commLeaseOrSale!;
      if (_commTransactionType != null) fields['transactionType'] = _commTransactionType!;
      if (_commUsableAreaController.text.trim().isNotEmpty) fields['usableArea'] = _commUsableAreaController.text.trim();
    }
    // Alte proprietăți payload
    if (_isOtherPropertiesSelected) {
      if (_otherSellerType != null) fields['sellerType'] = _otherSellerType!;
      if (_otherCategoryChoice != null) fields['otherCategory'] = _otherCategoryChoice!;
      if (_otherRooms != null) fields['rooms'] = _otherRooms!;
      if (_otherPreference != null) fields['preference'] = _otherPreference!;
    }
    // Parcare/Garaje payload (deja adăugat mai sus)
    // Warehouse sale payload
    if (_isWarehouseSaleSelected) {
      if (_whSaleSellerType != null) fields['sellerType'] = _whSaleSellerType!;
      if (_whSaleHeightController.text.trim().isNotEmpty) fields['height'] = _whSaleHeightController.text.trim();
      if (_whSaleOtherFacilities.isNotEmpty) fields['otherFacilities'] = _whSaleOtherFacilities.join(',');
      if (_whSaleUsableAreaController.text.trim().isNotEmpty) fields['usableArea'] = _whSaleUsableAreaController.text.trim();
      if (_whSaleLandAreaController.text.trim().isNotEmpty) fields['landArea'] = _whSaleLandAreaController.text.trim();
      if (_whSaleAdminAreaController.text.trim().isNotEmpty) fields['adminArea'] = _whSaleAdminAreaController.text.trim();
      if (_whSalePropertyType != null) fields['propertyType'] = _whSalePropertyType!;
      if (_whSaleYearBuiltController.text.trim().isNotEmpty) fields['yearBuilt'] = _whSaleYearBuiltController.text.trim();
      if (_whSaleSafety.isNotEmpty) fields['safety'] = _whSaleSafety.join(',');
      if (_whSaleBuiltAreaController.text.trim().isNotEmpty) fields['builtArea'] = _whSaleBuiltAreaController.text.trim();
      if (_whSaleParkingSpotsController.text.trim().isNotEmpty) fields['parkingSpots'] = _whSaleParkingSpotsController.text.trim();
      if (_whSaleAccess.isNotEmpty) fields['access'] = _whSaleAccess.join(',');
      if (_whSaleInfrastructure.isNotEmpty) fields['infrastructure'] = _whSaleInfrastructure.join(',');
      if (_whSaleCondition != null) fields['condition'] = _whSaleCondition!;
      if (_whSaleTransactionType != null) fields['transactionType'] = _whSaleTransactionType!;
    }
    // Warehouse rent payload
    if (_isWarehouseRentSelected) {
      if (_whRentSellerType != null) fields['sellerType'] = _whRentSellerType!;
      if (_whRentPropertyType != null) fields['propertyType'] = _whRentPropertyType!;
      if (_whRentUsableAreaController.text.trim().isNotEmpty) fields['usableArea'] = _whRentUsableAreaController.text.trim();
      if (_whRentLandAreaController.text.trim().isNotEmpty) fields['landArea'] = _whRentLandAreaController.text.trim();
      if (_whRentSecurity.isNotEmpty) fields['security'] = _whRentSecurity.join(',');
      if (_whRentAccess.isNotEmpty) fields['access'] = _whRentAccess.join(',');
      if (_whRentInfrastructure.isNotEmpty) fields['infrastructure'] = _whRentInfrastructure.join(',');
      if (_whRentTransactionType != null) fields['transactionType'] = _whRentTransactionType!;
    }
    // Roommate payload
    if (_isRoommateSelected) {
      if (_roomSellerType != null) fields['sellerType'] = _roomSellerType!;
      if (_roomType != null) fields['roomType'] = _roomType!;
      if (_roomFurnished != null) fields['furnished'] = _roomFurnished!;
      if (_roomMandatory.isNotEmpty) fields['mandatoryContributions'] = _roomMandatory.join(',');
      if (_roomAptFacilities.isNotEmpty) fields['apartmentFacilities'] = _roomAptFacilities.join(',');
      if (_roomAreaFacilities.isNotEmpty) fields['areaFacilities'] = _roomAreaFacilities.join(',');
      if (_roomPetsAccepted.isNotEmpty) fields['petsAccepted'] = _roomPetsAccepted.join(',');
      if (_roomTransactionType != null) fields['transactionType'] = _roomTransactionType!;
    }
    // International payload
    if (_isInternationalSelected) {
      if (_intSellerType != null) fields['sellerType'] = _intSellerType!;
      if (_intLocation != null) fields['location'] = _intLocation!;
      if (_intLocationDetailsController.text.trim().isNotEmpty) fields['locationDetails'] = _intLocationDetailsController.text.trim();
      if (_intPropertyType != null) fields['propertyType'] = _intPropertyType!;
      if (_intRooms != null) fields['rooms'] = _intRooms!;
      if (_intBuildAreaController.text.trim().isNotEmpty) fields['buildArea'] = _intBuildAreaController.text.trim();
      if (_intLandAreaController.text.trim().isNotEmpty) fields['landArea'] = _intLandAreaController.text.trim();
      if (_intSuitableFor.isNotEmpty) fields['suitableFor'] = _intSuitableFor.join(',');
      if (_intLocationType.isNotEmpty) fields['locationType'] = _intLocationType.join(',');
      if (_intFacilities.isNotEmpty) fields['facilities'] = _intFacilities.join(',');
      if (_intTransactionType != null) fields['transactionType'] = _intTransactionType!;
    }

    for (int i = 0; i < uploadedUrls.length; i++) {
      fields['imageUrl$i'] = uploadedUrls[i];
      fields['imageOrder$i'] = i.toString();
      fields['imagePrimary$i'] = (i == 0).toString();
    }
    if (uploadedUrls.isNotEmpty) {
      fields['imageCount'] = uploadedUrls.length.toString();
    }

    final result = await ApiService.createListingMultipart(fields);
    if (result == null) {
      _showErrorDialog('Publicarea a eșuat. Încearcă din nou.');
      return;
    }
    final listingSlug = (result['slug'] ?? result['data']?['slug'] ?? '').toString();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PublishSuccessScreen(listingSlug: listingSlug.isEmpty ? null : listingSlug),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: backgroundPrimary,
          title: Text(
            'Eroare',
            style: TextStyle(color: error, fontWeight: FontWeight.bold),
          ),
          content: Text(
            message,
            style: TextStyle(color: textPrimary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: TextStyle(color: primary),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: backgroundPrimary,
          title: Row(
            children: [
              Icon(Icons.check_circle, color: success, size: 24),
              SizedBox(width: 8),
              Text(
                'Succes!',
                style: TextStyle(color: success, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'Anunțul a fost publicat cu succes!',
            style: TextStyle(color: textPrimary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Închide dialogul de succes
                // Revine la tab-ul anterior
                if (widget.onTabChanged != null && widget.previousTabIndex != null) {
                  widget.onTabChanged!(widget.previousTabIndex!);
                } else if (widget.onTabChanged != null) {
                  widget.onTabChanged!(0); // Fallback la Explorează
                } else {
                  // Fallback pentru cazurile când nu este folosit ca tab
                  Navigator.of(context).pop();
                }
              },
              child: Text(
                'OK',
                style: TextStyle(color: primary),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCategoryDialog() {
    _showImobiliareCategoryDialog();
  }

  void _showImobiliareCategoryDialog() {
    final List<Map<String, dynamic>> root = [
      {
        'name': 'Apartamente - Garsoniere de vânzare',
        'children': [
          {'name': '1 cameră', 'slug': 'imobiliare-apartamente-garsoniere-de-vanzare-1-camera'},
          {'name': '2 camere', 'slug': 'imobiliare-apartamente-garsoniere-de-vanzare-2-camere'},
          {'name': '3 camere', 'slug': 'imobiliare-apartamente-garsoniere-de-vanzare-3-camere'},
          {'name': '4 sau mai multe', 'slug': 'imobiliare-apartamente-garsoniere-de-vanzare-4-sau-mai-multe'},
        ],
      },
      {
        'name': 'Apartamente - Garsoniere de închiriat',
        'children': [
          {'name': '1 cameră', 'slug': 'imobiliare-apartamente-garsoniere-de-inchiriat-1-camera'},
          {'name': '2 camere', 'slug': 'imobiliare-apartamente-garsoniere-de-inchiriat-2-camere'},
          {'name': '3 camere', 'slug': 'imobiliare-apartamente-garsoniere-de-inchiriat-3-camere'},
          {'name': '4 sau mai multe', 'slug': 'imobiliare-apartamente-garsoniere-de-inchiriat-4-sau-mai-multe'},
        ],
      },
      {'name': 'Case de vânzare', 'slug': 'imobiliare-case-de-vanzare'},
      {'name': 'Case de închiriat', 'slug': 'imobiliare-case-de-inchiriat'},
      {'name': 'Terenuri', 'slug': 'imobiliare-terenuri'},
      {'name': 'Birouri - Spații comerciale', 'slug': 'imobiliare-birouri-spatii-comerciale'},
      {'name': 'Schimburi Imobiliare', 'slug': 'imobiliare-schimburi-imobiliare'},
      {'name': 'Alte proprietăți', 'slug': 'imobiliare-alte-proprietati'},
      {
        'name': 'Parcări și Garaje',
        'children': [
          {'name': 'De vânzare', 'slug': 'imobiliare-parcari-si-garaje-de-vanzare'},
          {'name': 'De închiriat', 'slug': 'imobiliare-parcari-si-garaje-de-inchiriat'},
        ],
      },
      {
        'name': 'Depozite și Hale',
        'children': [
          {'name': 'De vânzare', 'slug': 'imobiliare-depozite-si-hale-de-vanzare'},
          {'name': 'De închiriat', 'slug': 'imobiliare-depozite-si-hale-de-inchiriat'},
        ],
      },
      {'name': 'Caut coleg - Camere de închiriat', 'slug': 'imobiliare-caut-coleg-camere-de-inchiriat'},
      {
        'name': 'Proprietăți Internaționale',
        'children': [
          {'name': 'De vânzare', 'slug': 'imobiliare-proprietati-internationale-de-vanzare'},
          {'name': 'De închiriat', 'slug': 'imobiliare-proprietati-internationale-de-inchiriat'},
        ],
      },
    ];

    _pushFullScreenSelector('Selectează subcategoria', root);
  }

  void _showMainCategoriesFullScreen() {
    final List<Map<String, dynamic>> cats = [
      {'name': 'Auto, moto și ambarcațiuni'},
      {'name': 'Imobiliare', 'action': _showImobiliareCategoryDialog},
      {'name': 'Locuri de muncă'},
      {'name': 'Electronice și electrocasnice'},
      {'name': 'Modă și frumusețe'},
      {'name': 'Piese auto'},
      {'name': 'Casa și grădina'},
      {'name': 'Mama și copilul'},
      {'name': 'Sport, timp liber, artă'},
      {'name': 'Animale de companie'},
      {'name': 'Agro și industrie'},
      {'name': 'Servicii'},
      {'name': 'Echipamente profesionale și vânzare companii'},
      {'name': 'Cazare - Turism'},
      {'name': 'Închiriere bunuri și vehicule'},
    ];

    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: 'categorySelector'),
        builder: (_) => Scaffold(
          backgroundColor: backgroundPrimary,
          appBar: AppBar(
            backgroundColor: backgroundPrimary,
            elevation: 0,
            iconTheme: IconThemeData(color: textPrimary),
            title: Text('Selectează categoria', style: TextStyle(color: textPrimary)),
          ),
          body: ListView.separated(
            padding: EdgeInsets.all(16),
            itemBuilder: (_, i) {
              final item = cats[i];
              return ListTile(
                title: Text(item['name'], style: TextStyle(color: textPrimary)),
                trailing: Icon(Icons.chevron_right, color: textSecondary),
                onTap: () {
                  if (item['action'] != null) {
                    (item['action'] as void Function()).call();
                  } else {
                    setState(() {
                      _selectedCategory = item['name'];
                      _selectedCategorySlug = null;
                      _selectedCategoryId = null;
                    });
                    Navigator.of(context).pop();
                  }
                },
              );
            },
            separatorBuilder: (_, __) => Divider(height: 1),
            itemCount: cats.length,
          ),
        ),
      ),
    );
  }

  void _pushFullScreenSelector(String title, List<Map<String, dynamic>> items) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: 'categorySelector'),
        builder: (_) => Scaffold(
          backgroundColor: backgroundPrimary,
          appBar: AppBar(
            backgroundColor: backgroundPrimary,
            elevation: 0,
            iconTheme: IconThemeData(color: textPrimary),
            title: Text(title, style: TextStyle(color: textPrimary)),
          ),
          body: ListView.separated(
            padding: EdgeInsets.all(16),
            itemBuilder: (_, i) {
              final item = items[i];
              final hasChildren = item['children'] != null;
              return ListTile(
                title: Text(item['name'], style: TextStyle(color: textPrimary)),
                trailing: hasChildren ? Icon(Icons.chevron_right, color: textSecondary) : null,
                onTap: () {
                  if (hasChildren) {
                    _pushFullScreenSelector(item['name'], List<Map<String, dynamic>>.from(item['children']));
                  } else {
                    final slug = item['slug'] as String?;
                    final id = slug == null ? null : _slugToCategoryId[slug];
                    setState(() {
                      _selectedCategory = item['name'];
                      _selectedCategorySlug = slug;
                      _selectedCategoryId = id;
                      // Auto-selectare EUR pentru subcategoriile de Apartamente vânzare/închiriere
                      if (_isApartmentSelected || _isHouseSaleSelected || _isHouseRentSelected) {
                        _selectedCurrency = 'EUR';
                      }
                    });
                    Navigator.of(context).pop();
                    Navigator.of(this.context).popUntil((route) => route.settings.name != 'categorySelector');
                  }
                },
              );
            },
            separatorBuilder: (_, __) => Divider(height: 1),
            itemCount: items.length,
          ),
        ),
      ),
    );
  }
}
