import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/commission_item.dart';
import '../models/chat_conversation.dart';
import '../models/calendar_event.dart';

class AppDataService extends ChangeNotifier {
  // Authentication & Onboarding state
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  // Current logged in user (Clean professional campus profile)
  UserProfile currentUser = UserProfile(
    id: 'user_xia',
    name: 'Xia',
    age: 20,
    birthday: 'May 18, 2004',
    email: 'xia@commissionhub.ph',
    title: 'Mobile UI/UX Specialist & Flutter Developer',
    bio: 'Mobile UI/UX Specialist & Flutter Developer at Batangas State University. Passionate about building clean mobile applications and responsive user interfaces.',
    role: UserRole.talent, // Default: Talent mode
    avatarUrl: '', // Blank placeholder for database connection
    isPhotoVerified: true,
    isCampusVerified: true,
    schoolLevel: 'College / University',
    schoolName: 'Batangas State University',
    employmentStatus: 'Working Student',
    location: 'Santo Tomas, Batangas',
    rating: 4.9,
    reviewsCount: 38,
    rateOrBudget: '₱350/hr',
    aboutMeInterests: [
      '💻 Flutter & Mobile Dev',
      '🎨 UI/UX Design',
      '📱 Figma Prototyping',
      '📚 Academic Tutoring',
      '🎮 Game Development',
      '🤖 AI Prompt Engineering',
    ],
    skillTags: [
      '#FLUTTER',
      '#FIGMA',
      '#MOBILEUI',
      '#DART',
      '#RESPONSIVE',
      '#TUTORING',
    ],
    portfolioPhotos: ['', '', '', '', ''], // Blank placeholders for database
    idVerification: const IdVerificationData(
      idType: 'Student ID',
      idNumber: 'BSU-2024-81923',
      isFrontUploaded: true,
      isBackUploaded: true,
      isVerified: true,
    ),
  );

  UserRole get currentRole => currentUser.role;

  void setRole(UserRole role) {
    if (currentUser.role != role) {
      currentUser = currentUser.copyWith(role: role);
      notifyListeners();
    }
  }

  void toggleRole() {
    currentUser = currentUser.copyWith(
      role: currentUser.role == UserRole.talent ? UserRole.client : UserRole.talent,
    );
    notifyListeners();
  }

  // Local in-memory image bytes cache for instant rendering
  Uint8List? avatarLocalBytes;
  final Map<int, Uint8List> _portfolioLocalBytes = {};
  final Map<int, String> _portfolioLocalCaptions = {};

  Uint8List? getPortfolioBytes(int index) => _portfolioLocalBytes[index];

  void setPortfolioBytes(int index, Uint8List bytes) {
    _portfolioLocalBytes[index] = bytes;
    notifyListeners();
  }

  String getPortfolioCaption(int index) {
    if (_portfolioLocalCaptions.containsKey(index)) {
      return _portfolioLocalCaptions[index]!;
    }
    return currentUser.getCaption(index);
  }

  void setPortfolioCaption(int index, String caption) {
    _portfolioLocalCaptions[index] = caption;
    final updatedCaptions = List<String>.from(currentUser.portfolioCaptions);
    while (updatedCaptions.length <= index) {
      updatedCaptions.add('');
    }
    updatedCaptions[index] = caption;
    currentUser = currentUser.copyWith(portfolioCaptions: updatedCaptions);
    notifyListeners();
  }

  void removePortfolioItem(int index) {
    _portfolioLocalBytes.remove(index);
    _portfolioLocalCaptions.remove(index);
    final updatedPhotos = List<String>.from(currentUser.portfolioPhotos);
    final updatedCaptions = List<String>.from(currentUser.portfolioCaptions);
    if (index < updatedPhotos.length) {
      updatedPhotos[index] = '';
    }
    if (index < updatedCaptions.length) {
      updatedCaptions[index] = '';
    }
    currentUser = currentUser.copyWith(
      portfolioPhotos: updatedPhotos,
      portfolioCaptions: updatedCaptions,
    );
    notifyListeners();
  }

  void setAvatarLocalBytes(Uint8List bytes) {
    avatarLocalBytes = bytes;
    notifyListeners();
  }

  // --- AUTHENTICATION FLOW METHODS ---
  void signIn({required String email, required String password}) {
    _isAuthenticated = true;
    notifyListeners();
  }

  void signUp({
    required String fullName,
    required int age,
    required String birthday,
    required String idType,
    required String idNumber,
    required List<String> interests,
    required UserRole role,
  }) {
    currentUser = currentUser.copyWith(
      name: fullName,
      age: age,
      birthday: birthday,
      role: role,
      aboutMeInterests: interests,
      idVerification: IdVerificationData(
        idType: idType,
        idNumber: idNumber,
        isFrontUploaded: true,
        isBackUploaded: true,
        isVerified: true,
      ),
    );
    _isAuthenticated = true;
    notifyListeners();
  }

  void completeProfile({
    required String schoolLevel,
    required String schoolName,
    required String employmentStatus,
    String? title,
    String? bio,
    String? rateOrBudget,
    List<String>? portfolioPhotos,
  }) {
    currentUser = currentUser.copyWith(
      schoolLevel: schoolLevel,
      schoolName: schoolName,
      employmentStatus: employmentStatus,
      title: title ?? currentUser.title,
      bio: bio ?? currentUser.bio,
      rateOrBudget: rateOrBudget ?? currentUser.rateOrBudget,
      portfolioPhotos: portfolioPhotos ?? currentUser.portfolioPhotos,
    );
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void completeFaceVerification() {
    currentUser = currentUser.copyWith(isPhotoVerified: true);
    notifyListeners();
  }

  // Active Category Filter
  String selectedCategory = 'All Skills';

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  // --- ESCROW VAULT METRICS ---
  double escrowVaultTotal = 650.00;
  double pendingPayouts = 350.00;
  double completedEarnings = 1820.00;
  double platformFeeRate = 0.00; // 100% Free

  // --- COMMISSIONS (Tasks posted by clients for talents to browse & apply) ---
  final List<CommissionItem> _commissions = [
    CommissionItem(
      id: 'comm_1',
      title: 'Mobile App Marketplace UI & Escrow Integration',
      description: 'Need a Flutter specialist to build a clean marketplace feed with category pills and calendar scheduling.',
      category: 'Coding',
      budget: 3500.00,
      budgetType: 'Fixed Rate (₱)',
      clientName: 'Gian Christian Vitug',
      clientAvatar: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      campusName: 'BSU 2028',
      skillTags: ['#FLUTTER', '#DART', '#UI/UX', '#MOBILE'],
      deadline: 'Due: Nov 24, 2026',
      currentBids: 5,
      coverImageUrl: '',
      location: 'Local • Santo Tomas',
      isEscrowGuaranteed: true,
    ),
    CommissionItem(
      id: 'comm_2',
      title: 'Esports Team Vector Logo & 3D Jersey Mascot',
      description: 'Looking for a verified graphic designer to create vector SVG assets and 3D character mockups for student tournament.',
      category: 'Design',
      budget: 1800.00,
      budgetType: 'Fixed Rate (₱)',
      clientName: 'Sofia Delgado',
      clientAvatar: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      campusName: 'UST',
      skillTags: ['#FIGMA', '#BRANDING', '#3D', '#VECTOR'],
      deadline: 'Due: Nov 22, 2026',
      currentBids: 8,
      coverImageUrl: '',
      location: 'Remote',
      isEscrowGuaranteed: true,
    ),
    CommissionItem(
      id: 'comm_3',
      title: 'Calculus III Multi-Variable Prep (1-on-1 Session)',
      description: 'Need 3 hours of intensive exam review for partial derivatives and multiple integrals. Session scheduled via app calendar.',
      category: 'Tutoring',
      budget: 850.00,
      budgetType: 'Hourly (₱)',
      clientName: 'Dr. Aaron Vance',
      clientAvatar: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      campusName: 'DLSU',
      skillTags: ['#CALCULUS', '#MATH', '#EXAMPREP'],
      deadline: 'Due: Tomorrow, 4 PM',
      currentBids: 3,
      coverImageUrl: '',
      location: 'Remote (Google Meet)',
      isEscrowGuaranteed: true,
    ),
    CommissionItem(
      id: 'comm_4',
      title: 'Research Paper Proofreading & Academic Formatting',
      description: 'Looking for a meticulous writer to proofread a 15-page computer science research paper in APA 7th format.',
      category: 'Writing',
      budget: 1200.00,
      budgetType: 'Fixed Rate (₱)',
      clientName: 'Patricia Lim',
      clientAvatar: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      campusName: 'UP Diliman',
      skillTags: ['#WRITING', '#PROOFREADING', '#APA7'],
      deadline: 'Due: Nov 26, 2026',
      currentBids: 4,
      coverImageUrl: '',
      location: 'Remote',
      isEscrowGuaranteed: true,
    ),
  ];

  List<CommissionItem> get commissions {
    if (selectedCategory == 'All Skills') {
      return _commissions;
    }
    return _commissions.where((c) => c.category == selectedCategory).toList();
  }

  void addCommission(CommissionItem item) {
    _commissions.insert(0, item);
    escrowVaultTotal += item.budget;
    notifyListeners();
  }

  // --- VERIFIED CAMPUS TALENTS (For Clients to browse & hire in Client Mode) ---
  final List<UserProfile> _talents = [
    UserProfile(
      id: 'talent_1',
      name: 'Marcus Chen',
      age: 21,
      birthday: 'Jan 12, 2003',
      title: 'Full-Stack Developer & Python Engineer',
      bio: 'Dean\'s lister in Computer Science at UP Diliman. 3+ years experience building web systems, APIs, and automation scripts.',
      role: UserRole.talent,
      avatarUrl: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      schoolLevel: 'College / University',
      schoolName: 'UP Diliman',
      employmentStatus: 'Student',
      location: 'Quezon City',
      rating: 5.0,
      reviewsCount: 29,
      rateOrBudget: '₱400/hr',
      aboutMeInterests: ['💻 Python', '🌐 Web Apps', '🤖 Machine Learning', '📊 Data Analysis'],
      skillTags: ['#PYTHON', '#FASTAPI', '#REACT', '#POSTGRES'],
      portfolioPhotos: ['', '', ''],
      idVerification: const IdVerificationData(idType: 'Student ID', isVerified: true),
    ),
    UserProfile(
      id: 'talent_2',
      name: 'Bea Santos',
      age: 20,
      birthday: 'Sept 4, 2004',
      title: 'Digital Illustrator & 3D Character Artist',
      bio: 'Fine Arts student at UST specializing in game character concept art, vector branding, and 3D Blender modeling.',
      role: UserRole.talent,
      avatarUrl: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      schoolLevel: 'College / University',
      schoolName: 'University of Santo Tomas',
      employmentStatus: 'Freelancer / Self-Employed',
      location: 'Manila',
      rating: 4.9,
      reviewsCount: 42,
      rateOrBudget: '₱350/hr',
      aboutMeInterests: ['🎨 Illustration', '🖌️ Concept Art', '🧊 3D Modeling', '🎮 Game Assets'],
      skillTags: ['#BLENDER', '#ILLUSTRATOR', '#PHOTOSHOP', '#3D'],
      portfolioPhotos: ['', '', ''],
      idVerification: const IdVerificationData(idType: 'National ID', isVerified: true),
    ),
    UserProfile(
      id: 'talent_3',
      name: 'Lance Rivera',
      age: 22,
      birthday: 'March 29, 2002',
      title: 'Advanced Mathematics & Physics Tutor',
      bio: 'Applied Math senior at DLSU with 100+ hours of tutoring experience in Calculus, Statistics, and Engineering Mechanics.',
      role: UserRole.talent,
      avatarUrl: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      schoolLevel: 'College / University',
      schoolName: 'De La Salle University',
      employmentStatus: 'Working Student',
      location: 'Taft, Manila',
      rating: 4.95,
      reviewsCount: 51,
      rateOrBudget: '₱300/hr',
      aboutMeInterests: ['📚 Calculus', '📐 Physics', '📈 Statistics', '🔬 Research'],
      skillTags: ['#CALCULUS', '#STATISTICS', '#PHYSICS', '#TUTORING'],
      portfolioPhotos: ['', ''],
      idVerification: const IdVerificationData(idType: 'Student ID', isVerified: true),
    ),
    UserProfile(
      id: 'talent_4',
      name: 'Danica Ocampo',
      age: 19,
      birthday: 'Nov 14, 2005',
      title: 'Academic Content Writer & English-Tagalog Translator',
      bio: 'Communications major at Ateneo. Specializing in technical writing, academic formatting (APA/MLA), and bilingual translation.',
      role: UserRole.talent,
      avatarUrl: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      schoolLevel: 'College / University',
      schoolName: 'Ateneo de Manila University',
      employmentStatus: 'Student',
      location: 'Loyola Heights',
      rating: 4.88,
      reviewsCount: 23,
      rateOrBudget: '₱250/hr',
      aboutMeInterests: ['✍️ Academic Writing', '🌐 Translation', '📑 Proofreading', '📖 Journalism'],
      skillTags: ['#WRITING', '#TRANSLATION', '#PROOFREADING', '#APA'],
      portfolioPhotos: ['', ''],
      idVerification: const IdVerificationData(idType: 'Passport', isVerified: true),
    ),
  ];

  List<UserProfile> get talents {
    if (selectedCategory == 'All Skills') {
      return _talents;
    }
    // Filter talents by matching category in skills or interests
    return _talents.where((t) {
      final text = '${t.title} ${t.aboutMeInterests.join(" ")} ${t.skillTags.join(" ")}'.toLowerCase();
      return text.contains(selectedCategory.toLowerCase());
    }).toList();
  }

  // --- CALENDAR & SCHEDULING SYSTEM ---
  final List<CalendarEvent> calendarEvents = [
    CalendarEvent(
      id: 'cal_1',
      title: 'Calculus III Multi-Variable Prep',
      partnerName: 'Dr. Aaron Vance',
      dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
      duration: '1.5 hrs',
      eventType: '1-on-1 Tutoring Session',
      escrowLinked: 60.00,
    ),
    CalendarEvent(
      id: 'cal_2',
      title: 'Mobile App Milestone 1 Review',
      partnerName: 'Gian Christian Vitug',
      dateTime: DateTime.now().add(const Duration(days: 3, hours: 4)),
      duration: '45 mins',
      eventType: 'Milestone Deliverable Due',
      escrowLinked: 350.00,
    ),
    CalendarEvent(
      id: 'cal_3',
      title: 'Esports Vector Logo Draft Submission',
      partnerName: 'Sofia Delgado',
      dateTime: DateTime.now().add(const Duration(days: 4)),
      duration: '30 mins',
      eventType: 'Live Design Review',
      escrowLinked: 120.00,
    ),
  ];

  void addCalendarEvent(CalendarEvent event) {
    calendarEvents.add(event);
    notifyListeners();
  }

  // --- CHATS & MESSAGES ---
  final List<ChatConversation> conversations = [
    ChatConversation(
      id: 'chat_1',
      otherUserName: 'Gian Christian Vitug',
      otherUserAvatar: '',
      isVerified: true,
      otherUserRole: 'Client • BSU 2028',
      lastMessage: 'Awesome work Xia! I just locked \$350.00 into the Escrow Vault.',
      lastMessageTime: '5:28 PM',
      isYourMove: true,
      isMatchStory: false,
      activeJobTitle: 'Mobile App Marketplace UI & Escrow',
      escrowAmount: 350.00,
      escrowStatus: 'Escrow Vault Secured (\$350.00) 🔒',
      messages: [
        ChatMessage(
          id: 'm1',
          text: 'Hi Xia! We love your portfolio from BSU. Would you be open to building our marketplace feed?',
          isMe: false,
          timestamp: '5:20 PM',
        ),
        ChatMessage(
          id: 'm2',
          text: 'Yes Gian! I can deliver pixel-perfect Flutter UI with built-in calendar scheduling.',
          isMe: true,
          timestamp: '5:24 PM',
        ),
        ChatMessage(
          id: 'm3',
          text: 'Escrow Vault Deposit: Gian deposited \$350.00 into Escrow. Funds will be released upon your milestone approval.',
          isMe: false,
          timestamp: '5:26 PM',
          isEscrowAction: true,
          escrowActionDetails: '🔒 \$350.00 Secured in Escrow Vault',
        ),
        ChatMessage(
          id: 'm4',
          text: 'Awesome work Xia! I just locked \$350.00 into the Escrow Vault.',
          isMe: false,
          timestamp: '5:28 PM',
        ),
      ],
    ),
    ChatConversation(
      id: 'chat_2',
      otherUserName: 'Dr. Aaron Vance',
      otherUserAvatar: '',
      isVerified: true,
      otherUserRole: 'Client • DLSU',
      lastMessage: 'I scheduled our Calculus session on the calendar for tomorrow 4 PM.',
      lastMessageTime: 'Yesterday',
      isYourMove: false,
      isMatchStory: false,
      activeJobTitle: 'Calculus III Multi-Variable Prep',
      escrowAmount: 60.00,
      escrowStatus: 'Session Scheduled 📅',
      messages: [
        ChatMessage(
          id: 'a1',
          text: 'I scheduled our Calculus session on the calendar for tomorrow 4 PM.',
          isMe: false,
          timestamp: 'Yesterday',
        ),
      ],
    ),
  ];

  void sendMessage(String conversationId, String text) {
    final conv = conversations.firstWhere((c) => c.id == conversationId);
    conv.messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isMe: true,
        timestamp: 'Just now',
      ),
    );
    notifyListeners();
  }

  void releaseEscrowPayment(String conversationId) {
    releaseEscrowVaultFunds(conversationId);
  }

  void releaseEscrowVaultFunds(String conversationId) {
    final conv = conversations.firstWhere((c) => c.id == conversationId);
    final amount = conv.escrowAmount ?? 0;
    escrowVaultTotal -= amount;
    completedEarnings += amount;

    conv.messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🎉 Escrow Vault Released: \$${amount.toStringAsFixed(2)} successfully credited to Talent.',
        isMe: true,
        timestamp: 'Just now',
        isEscrowAction: true,
        escrowActionDetails: '✅ 100% Escrow Payout Released',
      ),
    );
    notifyListeners();
  }
}
