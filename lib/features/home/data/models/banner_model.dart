import 'package:prop_crm/core/constants/api_constants.dart';

class BannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String? discountTag;
  final String? actionRoute;
  final bool isActive;

  const BannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.discountTag,
    this.actionRoute,
    this.isActive = true,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    final rawImage = json['imageUrl'] ??
        json['image'] ??
        json['bannerImage'] ??
        json['banner'] ??
        json['photo'] ??
        json['thumbnail'] ??
        (json['images'] is List && (json['images'] as List).isNotEmpty
            ? (json['images'] as List).first
            : null);
    final parsedImageUrl = ApiConstants.resolveImageUrl(rawImage);

    return BannerModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageUrl: parsedImageUrl,
      discountTag: json['discountTag'] as String?,
      actionRoute: json['actionRoute'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'discountTag': discountTag,
      'actionRoute': actionRoute,
      'isActive': isActive,
    };
  }
}
