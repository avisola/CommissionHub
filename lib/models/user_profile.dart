enum UserRole { client, talent }

class IdVerificationData {
  final String idType;
  final String idNumber;
  final bool isFrontUploaded;
  final bool isBackUploaded;
  final bool isVerified;

  const IdVerificationData({
    this.idType = 'Student ID',
    this.idNumber = '',
    this.isFrontUploaded = false,
    this.isBackUploaded = false,
    this.isVerified = true,
  });

  IdVerificationData copyWith({
    String? idType,
    String? idNumber,
    bool? isFrontUploaded,
    bool? isBackUploaded,
    bool? isVerified,
  }) {
    return IdVerificationData(
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
      isFrontUploaded: isFrontUploaded ?? this.isFrontUploaded,
      isBackUploaded: isBackUploaded ?? this.isBackUploaded,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class UserProfile {
  final String id;
  final String name;
  final int age;
  final String birthday;
  final String email;
  final String title;
  final String bio;
  final UserRole role; // Client (hire) vs Talent (work)
  final String avatarUrl; // Blank placeholder for database connection
  final bool isPhotoVerified;
  final bool isCampusVerified;
  final String schoolLevel; // Elementary, Junior High, Senior High, College, Vocational, Graduate
  final String schoolName; // Specific school / university manually entered
  final String employmentStatus; // Student, Working Student, Full-Time, Part-Time, Freelancer, Unemployed
  final String location;
  final double rating;
  final int reviewsCount;
  final String rateOrBudget;
  final List<String> aboutMeInterests; // Selected and custom-added interests
  final List<String> skillTags;
  final List<String> portfolioPhotos; // Blank placeholders for database later
  final List<String> portfolioCaptions; // Custom captions/descriptions for portfolio work samples
  final IdVerificationData idVerification;

  // Compatibility and display helpers
  String get campus => schoolName.isNotEmpty ? schoolName : 'Campus Not Specified';
  String get institution => campus;
  List<String> get skills => skillTags;
  List<String> get portfolioImages => portfolioPhotos;

  String getCaption(int index) {
    if (index >= 0 && index < portfolioCaptions.length && portfolioCaptions[index].isNotEmpty) {
      return portfolioCaptions[index];
    }
    return '';
  }

  List<String> get aboutMeChips => [
        if (schoolLevel.isNotEmpty) '🎓 $schoolLevel',
        if (schoolName.isNotEmpty) '🏛️ $schoolName',
        if (employmentStatus.isNotEmpty) '💼 $employmentStatus',
        ...aboutMeInterests,
      ];
  int get completionPercentage => 95;
  bool get isFaceVerified => isPhotoVerified;

  const UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.birthday,
    this.email = 'user@commissionhub.ph',
    required this.title,
    required this.bio,
    required this.role,
    this.avatarUrl = '',
    this.isPhotoVerified = true,
    this.isCampusVerified = true,
    required this.schoolLevel,
    required this.schoolName,
    required this.employmentStatus,
    required this.location,
    this.rating = 5.0,
    this.reviewsCount = 12,
    this.rateOrBudget = '₱350/hr',
    required this.aboutMeInterests,
    required this.skillTags,
    this.portfolioPhotos = const ['', '', '', ''],
    this.portfolioCaptions = const ['', '', '', ''],
    this.idVerification = const IdVerificationData(),
  });

  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? birthday,
    String? email,
    String? title,
    String? bio,
    UserRole? role,
    String? avatarUrl,
    bool? isPhotoVerified,
    bool? isCampusVerified,
    String? schoolLevel,
    String? schoolName,
    String? employmentStatus,
    String? location,
    double? rating,
    int? reviewsCount,
    String? rateOrBudget,
    List<String>? aboutMeInterests,
    List<String>? skillTags,
    List<String>? portfolioPhotos,
    List<String>? portfolioCaptions,
    IdVerificationData? idVerification,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      birthday: birthday ?? this.birthday,
      email: email ?? this.email,
      title: title ?? this.title,
      bio: bio ?? this.bio,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isPhotoVerified: isPhotoVerified ?? this.isPhotoVerified,
      isCampusVerified: isCampusVerified ?? this.isCampusVerified,
      schoolLevel: schoolLevel ?? this.schoolLevel,
      schoolName: schoolName ?? this.schoolName,
      employmentStatus: employmentStatus ?? this.employmentStatus,
      location: location ?? this.location,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      rateOrBudget: rateOrBudget ?? this.rateOrBudget,
      aboutMeInterests: aboutMeInterests ?? this.aboutMeInterests,
      skillTags: skillTags ?? this.skillTags,
      portfolioPhotos: portfolioPhotos ?? this.portfolioPhotos,
      portfolioCaptions: portfolioCaptions ?? this.portfolioCaptions,
      idVerification: idVerification ?? this.idVerification,
    );
  }
}
