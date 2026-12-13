import 'dart:typed_data';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../models/commission_item.dart';
import '../models/commission_bid.dart';
import '../models/chat_conversation.dart';
import '../models/calendar_event.dart';

const _profileColumns =
    'id,full_name,age,birthday,role,avatar_url,school_level,school_name,employment_status,title,bio,rate_or_budget,about_me_interests,skill_tags,portfolio_urls,portfolio_captions,is_verified,rating,reviews_count,created_at';

class AppDataService extends ChangeNotifier {
  AppDataService() {
    _commissions.clear();
    _talents.clear();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen(
      (state) => _handleAuthChange(
        state.session,
        isRecovery: state.event == AuthChangeEvent.passwordRecovery,
      ),
      onError: (Object error, StackTrace stackTrace) {
        dataError = 'Authentication update failed: $error';
        notifyListeners();
      },
    );
    initialize();
  }

  final SupabaseClient _client = Supabase.instance.client;
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _tasksSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _bidsSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _conversationsSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _messagesSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _profilesSubscription;
  bool isLoading = true;
  bool isPasswordRecovery = false;
  String? dataError;

  // Authentication & Onboarding state
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  // Current logged in user (Clean professional campus profile)
  UserProfile currentUser = UserProfile(
    id: '',
    name: 'Student',
    age: 18,
    birthday: '',
    email: '',
    title: '',
    bio: '',
    role: UserRole.talent,
    avatarUrl: '',
    isPhotoVerified: false,
    isCampusVerified: false,
    schoolLevel: '',
    schoolName: '',
    employmentStatus: '',
    location: '',
    rating: 0,
    reviewsCount: 0,
    rateOrBudget: '',
    aboutMeInterests: [],
    skillTags: [],
    portfolioPhotos: [],
    idVerification: IdVerificationData(isVerified: false),
  );

  UserRole get currentRole => currentUser.role;

  void notifyDataChanged() => notifyListeners();

  @override
  void dispose() {
    _authSubscription?.cancel();
    _tasksSubscription?.cancel();
    _bidsSubscription?.cancel();
    _conversationsSubscription?.cancel();
    _messagesSubscription?.cancel();
    _profilesSubscription?.cancel();
    super.dispose();
  }

  Future<void> initialize() async {
    final session = _client.auth.currentSession;
    await _handleAuthChange(session);
    isLoading = false;
    notifyListeners();
  }

  Future<void> _handleAuthChange(
    Session? session, {
    bool isRecovery = false,
  }) async {
    if (session == null) {
      _isAuthenticated = false;
      isPasswordRecovery = false;
      isLoading = false;
      _tasksSubscription?.cancel();
      _bidsSubscription?.cancel();
      _conversationsSubscription?.cancel();
      _messagesSubscription?.cancel();
      _profilesSubscription?.cancel();
      _commissions.clear();
      _talents.clear();
      conversations.clear();
      currentUser = UserProfile(
        id: '',
        name: 'Student',
        age: 18,
        birthday: '',
        email: '',
        title: '',
        bio: '',
        role: UserRole.talent,
        schoolLevel: '',
        schoolName: '',
        employmentStatus: '',
        location: '',
        rating: 0,
        reviewsCount: 0,
        rateOrBudget: '',
        aboutMeInterests: const [],
        skillTags: const [],
        portfolioPhotos: const [],
        idVerification: const IdVerificationData(isVerified: false),
      );
      avatarLocalBytes = null;
      _portfolioLocalBytes.clear();
      _portfolioLocalCaptions.clear();
      selectedCategory = 'All Skills';
      selectedCampus = 'All campuses';
      searchQuery = '';
      notifyListeners();
      return;
    }

    _isAuthenticated = true;
    isPasswordRecovery = isRecovery || isPasswordRecovery;
    isLoading = true;
    dataError = null;
    try {
      await _loadProfile(session.user);
      await refreshCommissions();
      await refreshTalents();
      await _loadConversations();
      _subscribeToLiveData();
    } catch (error) {
      dataError = 'Could not load your CommissionHub data: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadProfile(User authUser) async {
    final data = await _client
        .from('profiles')
        .select(_profileColumns)
        .eq('id', authUser.id)
        .maybeSingle();
    if (data == null)
      throw StateError(
        'Your profile is missing. Re-run the Supabase setup SQL.',
      );
    final role = data['role'] == 'client' ? UserRole.client : UserRole.talent;
    final interests = data['about_me_interests'];
    final skills = data['skill_tags'];
    final portfolio = data['portfolio_urls'];
    final captions = data['portfolio_captions'];
    final rating = data['rating'];
    currentUser = currentUser.copyWith(
      id: authUser.id,
      email: authUser.email ?? '',
      name: data['full_name']?.toString() ?? '',
      age: (data['age'] as num?)?.toInt() ?? 18,
      birthday: data['birthday']?.toString() ?? '',
      role: role,
      avatarUrl: data['avatar_url']?.toString() ?? '',
      isPhotoVerified: data['is_verified'] == true,
      isCampusVerified: data['is_verified'] == true,
      title: data['title']?.toString() ?? '',
      bio: data['bio']?.toString() ?? '',
      schoolLevel: data['school_level']?.toString() ?? '',
      schoolName: data['school_name']?.toString() ?? '',
      location: data['school_name']?.toString() ?? '',
      employmentStatus: data['employment_status']?.toString() ?? '',
      rating: rating is num
          ? rating.toDouble()
          : double.tryParse('$rating') ?? 0,
      reviewsCount: (data['reviews_count'] as num?)?.toInt() ?? 0,
      rateOrBudget: data['rate_or_budget']?.toString() ?? '',
      aboutMeInterests: interests is List
          ? interests.map((item) => item.toString()).toList()
          : const [],
      skillTags: skills is List
          ? skills.map((item) => item.toString()).toList()
          : const [],
      portfolioPhotos: portfolio is List
          ? portfolio.map((item) => item.toString()).toList()
          : const [],
      portfolioCaptions: captions is List
          ? captions.map((item) => item.toString()).toList()
          : const [],
    );
  }

  void _subscribeToLiveData() {
    _tasksSubscription?.cancel();
    _tasksSubscription = _client
        .from('commission_tasks')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .listen(
          (_) {
            _refreshLiveCommissions();
          },
          onError: (Object error, StackTrace stackTrace) {
            dataError = 'Live commission updates are unavailable: $error';
            notifyListeners();
          },
        );
    _bidsSubscription?.cancel();
    _bidsSubscription = _client
        .from('bids')
        .stream(primaryKey: ['id'])
        .listen(
          (_) {
            _refreshLiveCommissions();
          },
          onError: (Object error, StackTrace stackTrace) {
            dataError = 'Live bid updates are unavailable: $error';
            notifyListeners();
          },
        );

    _conversationsSubscription?.cancel();
    _conversationsSubscription = _client
        .from('conversations')
        .stream(primaryKey: ['id'])
        .listen(
          (_) {
            _refreshLiveConversations();
          },
          onError: (Object error, StackTrace stackTrace) {
            dataError = 'Live conversation updates are unavailable: $error';
            notifyListeners();
          },
        );
    _messagesSubscription?.cancel();
    _messagesSubscription = _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .listen(
          (_) {
            _refreshLiveConversations();
          },
          onError: (Object error, StackTrace stackTrace) {
            dataError = 'Live message previews are unavailable: $error';
            notifyListeners();
          },
        );
    _profilesSubscription?.cancel();
    _profilesSubscription = _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('role', 'talent')
        .listen(
          (_) {
            _refreshLiveTalents();
          },
          onError: (Object error, StackTrace stackTrace) {
            dataError = 'Live talent updates are unavailable: $error';
            notifyListeners();
          },
        );
  }

  void _replaceRemoteCommissions(List<Map<String, dynamic>> rows) {
    _commissions
      ..clear()
      ..addAll(rows.map(CommissionItem.fromMap));
    notifyListeners();
  }

  Future<void> _refreshLiveCommissions() async {
    try {
      await refreshCommissions();
    } catch (error) {
      dataError = 'Could not refresh commission tasks: $error';
      notifyListeners();
    }
  }

  Future<void> _refreshLiveTalents() async {
    try {
      await refreshTalents();
    } catch (error) {
      dataError = 'Could not refresh campus talent: $error';
      notifyListeners();
    }
  }

  Future<void> _refreshLiveConversations() async {
    try {
      await _loadConversations();
    } catch (error) {
      dataError = 'Could not refresh conversations: $error';
      notifyListeners();
    }
  }

  Future<void> refreshCommissions() async {
    final rows = List<Map<String, dynamic>>.from(
      await _client
          .from('commission_tasks')
          .select()
          .order('created_at', ascending: false),
    );
    if (rows.isNotEmpty) {
      final taskIds = rows.map((row) => row['id'].toString()).toList();
      final bidRows = List<Map<String, dynamic>>.from(
        await _client
            .from('bids')
            .select('task_id')
            .inFilter('task_id', taskIds),
      );
      final bidCounts = <String, int>{};
      for (final bid in bidRows) {
        final taskId = bid['task_id'].toString();
        bidCounts[taskId] = (bidCounts[taskId] ?? 0) + 1;
      }
      for (final row in rows) {
        row['current_bids'] = bidCounts[row['id'].toString()] ?? 0;
      }
    }
    _replaceRemoteCommissions(rows);
    dataError = null;
    notifyListeners();
  }

  Future<void> refreshTalents() async {
    final rows = await _client
        .from('profiles')
        .select(_profileColumns)
        .eq('role', 'talent')
        .order('created_at', ascending: false);
    _talents
      ..clear()
      ..addAll(
        List<Map<String, dynamic>>.from(rows).map((data) {
          final interests = data['about_me_interests'];
          final skills = data['skill_tags'];
          final portfolio = data['portfolio_urls'];
          final captions = data['portfolio_captions'];
          final rating = data['rating'];
          return UserProfile(
            id: data['id']?.toString() ?? '',
            name: data['full_name']?.toString() ?? 'Campus talent',
            age: (data['age'] as num?)?.toInt() ?? 18,
            birthday: data['birthday']?.toString() ?? '',
            email: '',
            title: data['title']?.toString() ?? '',
            bio: data['bio']?.toString() ?? '',
            role: UserRole.talent,
            avatarUrl: data['avatar_url']?.toString() ?? '',
            isPhotoVerified: data['is_verified'] == true,
            isCampusVerified: data['is_verified'] == true,
            schoolLevel: data['school_level']?.toString() ?? '',
            schoolName: data['school_name']?.toString() ?? '',
            employmentStatus: data['employment_status']?.toString() ?? '',
            location: data['school_name']?.toString() ?? '',
            rating: rating is num
                ? rating.toDouble()
                : double.tryParse('$rating') ?? 0,
            reviewsCount: (data['reviews_count'] as num?)?.toInt() ?? 0,
            rateOrBudget: data['rate_or_budget']?.toString() ?? '',
            aboutMeInterests: interests is List
                ? interests.map((item) => item.toString()).toList()
                : const [],
            skillTags: skills is List
                ? skills.map((item) => item.toString()).toList()
                : const [],
            portfolioPhotos: portfolio is List
                ? portfolio.map((item) => item.toString()).toList()
                : const [],
            portfolioCaptions: captions is List
                ? captions.map((item) => item.toString()).toList()
                : const [],
            idVerification: IdVerificationData(
              isVerified: data['is_verified'] == true,
            ),
          );
        }),
      );
    dataError = null;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
    await _handleAuthChange(_client.auth.currentSession);
  }

  Future<bool> registerAccount({
    required String email,
    required String password,
    required Map<String, dynamic> profile,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: profile,
      emailRedirectTo: 'commissionhub://auth-callback',
    );
    if (response.user == null) {
      throw const AuthException('Your account could not be created.');
    }
    if (response.session == null) {
      return false;
    }
    await _handleAuthChange(response.session);
    return true;
  }

  Future<void> requestPhoneSignUpCode({
    required String phone,
    required Map<String, dynamic> profile,
  }) async {
    await _client.auth.signInWithOtp(
      phone: phone,
      shouldCreateUser: true,
      data: profile,
    );
  }

  Future<void> requestPhoneSignInCode(String phone) async {
    await _client.auth.signInWithOtp(phone: phone, shouldCreateUser: false);
  }

  Future<void> resendPhoneCode(String phone) async {
    await _client.auth.resend(type: OtpType.sms, phone: phone);
  }

  Future<void> verifyPhoneCode({
    required String phone,
    required String token,
  }) async {
    final response = await _client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );
    await _handleAuthChange(response.session ?? _client.auth.currentSession);
  }

  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'commissionhub://reset-password',
    );
  }

  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
    isPasswordRecovery = false;
    notifyListeners();
  }

  Future<void> savePrivateIdentityDocuments(Map<String, String> paths) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null)
      throw const AuthException('Sign in before saving identity documents.');
    if (paths.isEmpty) return;

    await _client
        .from('private_identity')
        .update({
          ...paths,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('user_id', userId);
  }

  void setRole(UserRole role) {
    if (currentUser.role != role) {
      currentUser = currentUser.copyWith(role: role);
      selectedCampus = 'All campuses';
      notifyListeners();
    }
  }

  void toggleRole() {
    currentUser = currentUser.copyWith(
      role: currentUser.role == UserRole.talent
          ? UserRole.client
          : UserRole.talent,
    );
    selectedCampus = 'All campuses';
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

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  void completeFaceVerification() {
    currentUser = currentUser.copyWith(isPhotoVerified: true);
    notifyListeners();
  }

  // Active Category Filter
  String selectedCategory = 'All Skills';
  String searchQuery = '';
  String selectedCampus = 'All campuses';

  List<String> get campuses {
    final names =
        (currentRole == UserRole.client
                ? _talents.map((talent) => talent.schoolName)
                : _commissions.map((item) => item.campusName))
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return ['All campuses', ...names];
  }

  void setSearchQuery(String query) {
    searchQuery = query.trim();
    notifyListeners();
  }

  void setCampus(String campus) {
    selectedCampus = campus;
    notifyListeners();
  }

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
    return _commissions.where((commission) {
      final categoryMatches =
          selectedCategory == 'All Skills' ||
          commission.category == selectedCategory;
      final campusMatches =
          selectedCampus == 'All campuses' ||
          commission.campusName == selectedCampus;
      final query = searchQuery.toLowerCase();
      final searchMatches =
          query.isEmpty ||
          '${commission.title} ${commission.description} ${commission.category} ${commission.campusName} ${commission.skillTags.join(' ')}'
              .toLowerCase()
              .contains(query);
      return categoryMatches && campusMatches && searchMatches;
    }).toList();
  }

  List<CommissionItem> get myCommissions => _commissions
      .where((commission) => commission.clientId == currentUser.id)
      .toList();

  Future<void> addCommission(
    CommissionItem item, {
    required DateTime deadline,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null)
      throw const AuthException('Sign in before posting a commission.');
    await _client.from('commission_tasks').insert({
      'client_id': userId,
      'title': item.title,
      'description': item.description,
      'category': item.category,
      'budget': item.budget,
      'budget_type': item.budgetType,
      'deadline': deadline.toIso8601String().split('T').first,
      'cover_image_url': item.coverImageUrl,
      'location': item.location,
      'skill_tags': item.skillTags,
    });
    await refreshCommissions();
  }

  Stream<List<CommissionBid>> watchBids(String taskId) {
    return _client
        .from('bids')
        .stream(primaryKey: ['id'])
        .eq('task_id', taskId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(CommissionBid.fromMap).toList());
  }

  Future<ChatConversation> openDirectConversation(String talentId) async {
    final conversationId = await _client.rpc(
      'create_direct_conversation',
      params: {'p_talent_id': talentId},
    );
    await _loadConversations();
    return conversations.firstWhere(
      (conversation) => conversation.id == conversationId.toString(),
    );
  }

  Future<void> submitBid({
    required CommissionItem task,
    required String proposal,
    required double proposedBudget,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null)
      throw const AuthException('Sign in before submitting a bid.');
    await _client.from('bids').insert({
      'task_id': task.id,
      'talent_id': userId,
      'proposal': proposal,
      'proposed_budget': proposedBudget,
    });
  }

  Future<void> updateBidStatus(CommissionBid bid, String status) async {
    if (status == 'accepted') {
      await _client.rpc('accept_commission_bid', params: {'p_bid_id': bid.id});
    } else {
      await _client.from('bids').update({'status': status}).eq('id', bid.id);
    }
    await _loadConversations();
    await refreshCommissions();
  }

  Future<void> markBidCompleted(CommissionBid bid) async {
    await _client.rpc(
      'complete_commission_project',
      params: {'p_bid_id': bid.id},
    );
  }

  Future<void> submitReview({
    required String taskId,
    required String revieweeId,
    required int rating,
    required String comment,
  }) async {
    final reviewerId = _client.auth.currentUser?.id;
    if (reviewerId == null)
      throw const AuthException('Sign in before leaving a review.');
    await _client.from('reviews').insert({
      'task_id': taskId,
      'reviewer_id': reviewerId,
      'reviewee_id': revieweeId,
      'rating': rating,
      'comment': comment.trim(),
    });
    await _loadProfile(_client.auth.currentUser!);
    notifyListeners();
  }

  Future<bool> hasReviewedTask(String taskId) async {
    final reviewerId = _client.auth.currentUser?.id;
    if (reviewerId == null) return false;
    final review = await _client
        .from('reviews')
        .select('id')
        .eq('task_id', taskId)
        .eq('reviewer_id', reviewerId)
        .maybeSingle();
    return review != null;
  }

  Future<void> _loadConversations() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    final rows = await _client
        .from('conversations')
        .select()
        .or('client_id.eq.$userId,talent_id.eq.$userId')
        .order('created_at', ascending: false);
    final conversationsData = List<Map<String, dynamic>>.from(rows);
    final partnerIds = conversationsData
        .map(
          (row) => row['client_id'] == userId
              ? row['talent_id'].toString()
              : row['client_id'].toString(),
        )
        .toSet()
        .toList();
    final profiles = partnerIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('profiles')
                .select('id,full_name,avatar_url,is_verified,school_name')
                .inFilter('id', partnerIds),
          );
    final profileMap = {
      for (final profile in profiles) profile['id'].toString(): profile,
    };
    final conversationIds = conversationsData
        .map((row) => row['id'].toString())
        .toList();
    final messageRows = conversationIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('messages')
                .select()
                .inFilter('conversation_id', conversationIds)
                .order('created_at', ascending: false),
          );
    final latestMessages = <String, Map<String, dynamic>>{};
    for (final message in messageRows) {
      latestMessages.putIfAbsent(
        message['conversation_id'].toString(),
        () => message,
      );
    }

    conversations
      ..clear()
      ..addAll(
        conversationsData.map((row) {
          final partnerId = row['client_id'] == userId
              ? row['talent_id'].toString()
              : row['client_id'].toString();
          final profile = profileMap[partnerId] ?? const <String, dynamic>{};
          final latest = latestMessages[row['id'].toString()];
          final sentAt = DateTime.tryParse(
            latest?['created_at']?.toString() ?? '',
          );
          return ChatConversation(
            id: row['id'].toString(),
            otherUserId: partnerId,
            otherUserName: profile['full_name']?.toString() ?? 'Campus member',
            otherUserAvatar: profile['avatar_url']?.toString() ?? '',
            isVerified: profile['is_verified'] == true,
            otherUserRole:
                profile['school_name']?.toString() ?? 'CommissionHub member',
            lastMessage: latest?['body']?.toString() ?? 'Project conversation',
            lastMessageTime: sentAt == null
                ? ''
                : '${sentAt.toLocal().hour.toString().padLeft(2, '0')}:${sentAt.toLocal().minute.toString().padLeft(2, '0')}',
            isYourMove: latest != null && latest['sender_id'] != userId,
            activeJobTitle: null,
            messages: <ChatMessage>[],
          );
        }),
      );
    notifyListeners();
  }

  Stream<List<Map<String, dynamic>>> watchMessages(String conversationId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at');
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
      aboutMeInterests: [
        '💻 Python',
        '🌐 Web Apps',
        '🤖 Machine Learning',
        '📊 Data Analysis',
      ],
      skillTags: ['#PYTHON', '#FASTAPI', '#REACT', '#POSTGRES'],
      portfolioPhotos: ['', '', ''],
      idVerification: const IdVerificationData(
        idType: 'Student ID',
        isVerified: true,
      ),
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
      aboutMeInterests: [
        '🎨 Illustration',
        '🖌️ Concept Art',
        '🧊 3D Modeling',
        '🎮 Game Assets',
      ],
      skillTags: ['#BLENDER', '#ILLUSTRATOR', '#PHOTOSHOP', '#3D'],
      portfolioPhotos: ['', '', ''],
      idVerification: const IdVerificationData(
        idType: 'National ID',
        isVerified: true,
      ),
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
      aboutMeInterests: [
        '📚 Calculus',
        '📐 Physics',
        '📈 Statistics',
        '🔬 Research',
      ],
      skillTags: ['#CALCULUS', '#STATISTICS', '#PHYSICS', '#TUTORING'],
      portfolioPhotos: ['', ''],
      idVerification: const IdVerificationData(
        idType: 'Student ID',
        isVerified: true,
      ),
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
      aboutMeInterests: [
        '✍️ Academic Writing',
        '🌐 Translation',
        '📑 Proofreading',
        '📖 Journalism',
      ],
      skillTags: ['#WRITING', '#TRANSLATION', '#PROOFREADING', '#APA'],
      portfolioPhotos: ['', ''],
      idVerification: const IdVerificationData(
        idType: 'Passport',
        isVerified: true,
      ),
    ),
  ];

  List<UserProfile> get talents {
    if (selectedCategory == 'All Skills') {
      return _talents;
    }
    // Filter talents by matching category in skills or interests
    return _talents.where((t) {
      final text =
          '${t.title} ${t.aboutMeInterests.join(" ")} ${t.skillTags.join(" ")}'
              .toLowerCase();
      final query = searchQuery.toLowerCase();
      final categoryMatches =
          selectedCategory == 'All Skills' ||
          text.contains(selectedCategory.toLowerCase());
      final searchMatches =
          query.isEmpty ||
          '${t.name} ${t.title} ${t.bio} ${t.schoolName} ${t.skillTags.join(" ")}'
              .toLowerCase()
              .contains(query);
      final campusMatches =
          selectedCampus == 'All campuses' || t.schoolName == selectedCampus;
      return categoryMatches && searchMatches && campusMatches;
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
      lastMessage:
          'Awesome work Xia! I just locked \$350.00 into the Escrow Vault.',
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
          text:
              'Awesome work Xia! I just locked \$350.00 into the Escrow Vault.',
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
      lastMessage:
          'I scheduled our Calculus session on the calendar for tomorrow 4 PM.',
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

  Future<void> sendMessage(String conversationId, String text) async {
    final senderId = _client.auth.currentUser?.id;
    if (senderId == null)
      throw const AuthException('Sign in before sending a message.');
    await _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': senderId,
      'body': text.trim(),
    });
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
        text:
            '🎉 Escrow Vault Released: \$${amount.toStringAsFixed(2)} successfully credited to Talent.',
        isMe: true,
        timestamp: 'Just now',
        isEscrowAction: true,
        escrowActionDetails: '✅ 100% Escrow Payout Released',
      ),
    );
    notifyListeners();
  }
}
