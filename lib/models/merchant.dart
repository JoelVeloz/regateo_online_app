class MerchantUser {
  final String id;
  final String name;
  final String email;
  final bool emailVerified;
  final String createdAt;
  final String updatedAt;

  MerchantUser({
    required this.id,
    required this.name,
    required this.email,
    required this.emailVerified,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MerchantUser.fromJson(Map<String, dynamic> json) {
    return MerchantUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      emailVerified: json['emailVerified'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class MerchantImage {
  final String id;
  final String url;
  final String filename;
  final String originalName;

  MerchantImage({
    required this.id,
    required this.url,
    required this.filename,
    required this.originalName,
  });

  factory MerchantImage.fromJson(Map<String, dynamic> json) {
    return MerchantImage(
      id: json['id'] ?? '',
      url: json['url'] ?? '',
      filename: json['filename'] ?? '',
      originalName: json['originalName'] ?? '',
    );
  }
}

class Merchant {
  final String id;
  final String slug;
  final String userId;
  final bool verified;
  final String businessName;
  final String businessAddress;
  final String nationalId;
  final String city;
  final String phone;
  final String coordinates;
  final String createdAt;
  final String updatedAt;
  final MerchantUser? user;
  final MerchantImage? profileImage;
  final MerchantImage? nationalIdImage;
  final MerchantImage? storeFrontImage;

  Merchant({
    required this.id,
    required this.slug,
    required this.userId,
    required this.verified,
    required this.businessName,
    required this.businessAddress,
    required this.nationalId,
    required this.city,
    required this.phone,
    required this.coordinates,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.profileImage,
    this.nationalIdImage,
    this.storeFrontImage,
  });

  factory Merchant.fromJson(Map<String, dynamic> json) {
    return Merchant(
      id: json['id'] ?? '',
      slug: json['slug'] ?? '',
      userId: json['userId'] ?? '',
      verified: json['verified'] ?? false,
      businessName: json['businessName'] ?? '',
      businessAddress: json['businessAddress'] ?? '',
      nationalId: json['nationalId'] ?? '',
      city: json['city'] ?? '',
      phone: json['phone'] ?? '',
      coordinates: json['coordinates'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      user: json['user'] != null ? MerchantUser.fromJson(json['user']) : null,
      profileImage: json['profileImage'] != null
          ? MerchantImage.fromJson(json['profileImage'])
          : null,
      nationalIdImage: json['nationalIdImage'] != null
          ? MerchantImage.fromJson(json['nationalIdImage'])
          : null,
      storeFrontImage: json['storeFrontImage'] != null
          ? MerchantImage.fromJson(json['storeFrontImage'])
          : null,
    );
  }

  double? get latitude {
    if (coordinates.isEmpty) return null;
    final parts = coordinates.split(',');
    if (parts.length != 2) return null;
    return double.tryParse(parts[0].trim());
  }

  double? get longitude {
    if (coordinates.isEmpty) return null;
    final parts = coordinates.split(',');
    if (parts.length != 2) return null;
    return double.tryParse(parts[1].trim());
  }
}
