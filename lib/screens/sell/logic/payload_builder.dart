class SellPayloadBuilder {
  static Map<String, String> base({
    required String title,
    required String description,
    required int categoryId,
    required int locationId,
    required String price,
    required String currency,
    required bool negotiable,
    required String firstName,
    required String email,
    required String phone,
  }) {
    return {
      'title': title,
      'description': description,
      'categoryId': categoryId.toString(),
      'locationId': locationId.toString(),
      'price': price,
      'currency': currency,
      'negotiable': negotiable.toString(),
      'firstName': firstName,
      'email': email,
      'phone': phone,
    };
  }

  static void forApartment(Map<String, String> fields, {
    String? transactionType,
    String? sellerType,
    String? compartmentation,
    String? usableArea,
    String? yearBuilt,
    String? floor,
  }) {
    if (transactionType != null) fields['transactionType'] = transactionType;
    if (sellerType != null) fields['sellerType'] = sellerType;
    if (compartmentation != null) fields['compartmentation'] = compartmentation;
    if (usableArea != null && usableArea.trim().isNotEmpty) fields['usableArea'] = usableArea.trim();
    if (yearBuilt != null) fields['yearBuilt'] = yearBuilt;
    if (floor != null) fields['floor'] = floor;
  }

  static void forHouse(Map<String, String> fields, {
    String? sellerType,
    String? transactionType,
    String? rooms,
    String? usableArea,
    String? furnished,
    String? additionalInfo,
    String? landArea,
    String? heatingType,
  }) {
    if (sellerType != null) fields['sellerType'] = sellerType;
    if (transactionType != null) fields['transactionType'] = transactionType;
    if (rooms != null) fields['rooms'] = rooms;
    if (usableArea != null && usableArea.trim().isNotEmpty) fields['usableArea'] = usableArea.trim();
    if (furnished != null) fields['furnished'] = furnished;
    if (additionalInfo != null) fields['additionalInfo'] = additionalInfo;
    if (landArea != null && landArea.trim().isNotEmpty) fields['landArea'] = landArea.trim();
    if (heatingType != null) fields['heatingType'] = heatingType;
  }

  static void forLand(Map<String, String> fields, {
    String? sellerType,
    String? transactionType,
    String? landArea,
    String? zoning,
  }) {
    if (sellerType != null) fields['sellerType'] = sellerType;
    if (transactionType != null) fields['transactionType'] = transactionType;
    if (landArea != null && landArea.trim().isNotEmpty) fields['landArea'] = landArea.trim();
    if (zoning != null) fields['zoning'] = zoning;
  }
}


