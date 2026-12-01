import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:prop_crm/core/config/app_config.dart';
import 'package:prop_crm/core/constants/api_constants.dart';
import 'package:prop_crm/core/widgets/app_network_image.dart';
import 'package:prop_crm/features/auth/data/models/user_model.dart';
import 'package:prop_crm/features/branches/data/models/branch_model.dart';
import 'package:prop_crm/features/categories/data/models/category_model.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/stylists/data/models/stylist_model.dart';
import 'package:prop_crm/features/home/data/models/banner_model.dart';
import 'package:prop_crm/features/bookings/data/models/booking_model.dart';
import 'package:prop_crm/features/notifications/data/models/notification_model.dart';

void main() {
  setUpAll(() {
    AppConfig.initialize(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Prop-CRM',
        appVersion: '1.0.0',
        apiBaseUrl: 'http://157.20.51.180:5004',
      ),
    );
  });

  group('ApiConstants.resolveImageUrl tests', () {
    test('returns null for null, empty, or placeholder strings', () {
      expect(ApiConstants.resolveImageUrl(null), isNull);
      expect(ApiConstants.resolveImageUrl(''), isNull);
      expect(ApiConstants.resolveImageUrl('   '), isNull);
      expect(ApiConstants.resolveImageUrl('null'), isNull);
      expect(ApiConstants.resolveImageUrl('undefined'), isNull);
    });

    test('preserves base64 data URIs', () {
      const dataUri = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA...';
      expect(ApiConstants.resolveImageUrl(dataUri), equals(dataUri));
    });

    test('preserves local asset paths', () {
      const assetPath = 'assets/images/logo.png';
      expect(ApiConstants.resolveImageUrl(assetPath), equals(assetPath));
      expect(
        ApiConstants.resolveImageUrl('asset:assets/images/logo.png'),
        equals(assetPath),
      );
    });

    test('resolves relative forward-slash paths with active base URL', () {
      expect(
        ApiConstants.resolveImageUrl('/uploads/branches/branch_1.jpg'),
        equals('http://157.20.51.180:5004/uploads/branches/branch_1.jpg'),
      );
      expect(
        ApiConstants.resolveImageUrl('uploads/services/haircut.png'),
        equals('http://157.20.51.180:5004/uploads/services/haircut.png'),
      );
    });

    test('resolves relative backslash paths from Windows backend', () {
      expect(
        ApiConstants.resolveImageUrl(r'uploads\categories\spa.jpg'),
        equals('http://157.20.51.180:5004/uploads/categories/spa.jpg'),
      );
    });

    test('preserves valid external HTTP/HTTPS URLs', () {
      const externalUrl = 'https://images.unsplash.com/photo-1560066984';
      expect(ApiConstants.resolveImageUrl(externalUrl), equals(externalUrl));
    });

    test('rewrites localhost/127.0.0.1 to actual backend server', () {
      const localhostUrl = 'http://localhost:5004/uploads/avatar.png';
      expect(
        ApiConstants.resolveImageUrl(localhostUrl),
        equals('http://157.20.51.180:5004/uploads/avatar.png'),
      );
    });
  });

  group('Model Image Parsing Tests', () {
    test('UserModel resolves profile image from various field names', () {
      final user1 = UserModel.fromJson({
        'id': 'usr_1',
        'name': 'Sophia Reynolds',
        'mobileNumber': '9876543210',
        'email': 'sophia@example.com',
        'profilePhoto': '/uploads/profiles/sophia.jpg',
      });
      expect(
        user1.profileImage,
        equals('http://157.20.51.180:5004/uploads/profiles/sophia.jpg'),
      );

      final user2 = UserModel.fromJson({
        'id': 'usr_2',
        'name': 'John Doe',
        'phone': '9876543211',
        'email': 'john@example.com',
        'avatar': 'https://example.com/avatar.png',
      });
      expect(user2.profileImage, equals('https://example.com/avatar.png'));
    });

    test('BranchModel resolves image from imageUrl, image, or images list', () {
      final branch1 = BranchModel.fromJson({
        'id': 'br_1',
        'name': 'Indiranagar Branch',
        'address': '100ft Road',
        'image': '/uploads/branches/indiranagar.jpg',
      });
      expect(
        branch1.imageUrl,
        equals('http://157.20.51.180:5004/uploads/branches/indiranagar.jpg'),
      );

      final branch2 = BranchModel.fromJson({
        'id': 'br_2',
        'name': 'Koramangala Branch',
        'address': 'Sony World Signal',
        'images': [
          '/uploads/branches/kora_1.jpg',
          '/uploads/branches/kora_2.jpg',
        ],
      });
      expect(
        branch2.imageUrl,
        equals('http://157.20.51.180:5004/uploads/branches/kora_1.jpg'),
      );
    });

    test('CategoryModel resolves category image', () {
      final category = CategoryModel.fromJson({
        'id': 'cat_1',
        'name': 'Hair Care',
        'description': 'Premium hair services',
        'image': 'uploads/categories/hair.jpg',
      });
      expect(
        category.image,
        equals('http://157.20.51.180:5004/uploads/categories/hair.jpg'),
      );
    });

    test('ServiceModel resolves service image', () {
      final service = ServiceModel.fromJson({
        'id': 'srv_1',
        'categoryId': 'cat_1',
        'name': 'Balayage Hair Color',
        'description': 'French hand-painted highlights',
        'startingPrice': 2499,
        'image': '/uploads/services/balayage.png',
      });
      expect(
        service.image,
        equals('http://157.20.51.180:5004/uploads/services/balayage.png'),
      );
    });

    test('StylistModel resolves stylist avatar and work photos', () {
      final stylist = StylistModel.fromJson({
        'id': 'sty_1',
        'name': 'Elena Rostova',
        'role': 'Master Stylist',
        'profileImage': '/uploads/stylists/elena.jpg',
      });
      expect(
        stylist.imageUrl,
        equals('http://157.20.51.180:5004/uploads/stylists/elena.jpg'),
      );
    });

    test('BannerModel resolves banner image', () {
      final banner = BannerModel.fromJson({
        'id': 'ban_1',
        'title': 'Monsoon Glow',
        'subtitle': '50% off',
        'bannerImage': '/uploads/banners/monsoon.png',
      });
      expect(
        banner.imageUrl,
        equals('http://157.20.51.180:5004/uploads/banners/monsoon.png'),
      );
    });

    test('BookingModel parses service image and branch image', () {
      final booking = BookingModel.fromJson({
        'id': 'bk_1',
        'service': {
          'id': 'srv_1',
          'name': 'Executive Haircut',
          'image': '/uploads/services/haircut.jpg',
          'price': 499,
        },
        'branch': {
          'id': 'br_1',
          'name': 'Indiranagar Branch',
          'image': '/uploads/branches/indiranagar.jpg',
        },
        'scheduledDate': '2026-12-01',
        'timeSlot': '10:00 AM',
      });
      expect(
        booking.service.image,
        equals('http://157.20.51.180:5004/uploads/services/haircut.jpg'),
      );
      expect(
        booking.branch?.imageUrl,
        equals('http://157.20.51.180:5004/uploads/branches/indiranagar.jpg'),
      );
    });

    test('SalonNotificationModel parses and resolves image', () {
      final notif = SalonNotificationModel.fromJson({
        'id': 'notif_1',
        'title': 'Weekend Offer',
        'message': 'Get 30% off this weekend!',
        'imageUrl': '/uploads/promos/weekend.jpg',
      });
      expect(
        notif.imageUrl,
        equals('http://157.20.51.180:5004/uploads/promos/weekend.jpg'),
      );
    });
  });

  group('AppNetworkImage.provider Tests', () {
    test('returns null for null or empty URL', () {
      expect(AppNetworkImage.provider(null), isNull);
      expect(AppNetworkImage.provider(''), isNull);
    });

    test('returns NetworkImage for remote and resolved URLs', () {
      final provider = AppNetworkImage.provider('/uploads/test.png');
      expect(provider, isA<NetworkImage>());
      expect(
        (provider as NetworkImage).url,
        equals('http://157.20.51.180:5004/uploads/test.png'),
      );
    });

    test('returns AssetImage for local assets', () {
      final provider = AppNetworkImage.provider('assets/images/logo.png');
      expect(provider, isA<AssetImage>());
      expect(
        (provider as AssetImage).assetName,
        equals('assets/images/logo.png'),
      );
    });
  });
}
