// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListingImage _$ListingImageFromJson(Map<String, dynamic> json) => ListingImage(
  id: (json['id'] as num).toInt(),
  imageUrl: json['imageUrl'] as String,
  isPrimary: json['isPrimary'] as bool,
);

Map<String, dynamic> _$ListingImageToJson(ListingImage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'imageUrl': instance.imageUrl,
      'isPrimary': instance.isPrimary,
    };

ListingLocation _$ListingLocationFromJson(Map<String, dynamic> json) =>
    ListingLocation(
      city: json['city'] as String,
      county: json['county'] as String,
    );

Map<String, dynamic> _$ListingLocationToJson(ListingLocation instance) =>
    <String, dynamic>{'city': instance.city, 'county': instance.county};

ListingCategory _$ListingCategoryFromJson(Map<String, dynamic> json) =>
    ListingCategory(name: json['name'] as String, slug: json['slug'] as String);

Map<String, dynamic> _$ListingCategoryToJson(ListingCategory instance) =>
    <String, dynamic>{'name': instance.name, 'slug': instance.slug};

Listing _$ListingFromJson(Map<String, dynamic> json) => Listing(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  slug: json['slug'] as String,
  price: (json['price'] as num).toDouble(),
  currency: json['currency'] as String,
  description: json['description'] as String,
  location: ListingLocation.fromJson(json['location'] as Map<String, dynamic>),
  category: ListingCategory.fromJson(json['category'] as Map<String, dynamic>),
  images: (json['images'] as List<dynamic>)
      .map((e) => ListingImage.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  isFavorite: json['isFavorite'] as bool? ?? false,
);

Map<String, dynamic> _$ListingToJson(Listing instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'slug': instance.slug,
  'price': instance.price,
  'currency': instance.currency,
  'description': instance.description,
  'location': instance.location,
  'category': instance.category,
  'images': instance.images,
  'createdAt': instance.createdAt.toIso8601String(),
  'isFavorite': instance.isFavorite,
};
