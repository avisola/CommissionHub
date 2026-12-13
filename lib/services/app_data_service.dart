import 'dart:typed_data';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../models/commission_item.dart';
import '../models/commission_bid.dart';
import '../models/chat_conversation.dart';
import '../models/calendar_event.dart';
import '../data/demo_profiles.dart' as demo_data;

const _profileColumns =
    'id,full_name,age,birthday,role,avatar_url,school_level,school_name,employment_status,title,bio,rate_or_budget,about_me_interests,skill_tags,portfolio_urls,portfolio_captions,is_verified,rating,reviews_count,created_at';
const _profileColumnsWithoutSkillTags =
    'id,full_name,age,birthday,role,avatar_url,school_level,school_name,employment_status,title,bio,rate_or_budget,about_me_interests,portfolio_urls,portfolio_captions,is_verified,rating,reviews_count,created_at';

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
        _appendDataError('Authentication update failed: $error');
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
  StreamSubscription<List<Map<String, dynamic>>>? _schedulesSubscription;
  bool isLoading = true;
  bool isPasswordRecovery = false;
  bool isDemoMode = false;
  String? dataError;
  String? _profileSchemaWarning;
  final Map<String, List<CommissionBid>> _demoBids = {};
  final Set<String> _demoReviews = {};
  final List<Map<String, dynamic>> _demoReviewRecords = [];
  final List<CalendarEvent> _demoCalendarEvents = [];
  final List<CalendarEvent> _calendarEvents = [];
  final Map<String, StreamController<List<CommissionBid>>> _demoBidStreams = {};
  final Map<String, StreamController<List<Map<String, dynamic>>>>
  _demoMessageStreams = {};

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
  List<UserProfile> get demoProfiles => demo_data.demoProfiles;

  void enterDemoMode(UserRole role) {
    _tasksSubscription?.cancel();
    _bidsSubscription?.cancel();
    _conversationsSubscription?.cancel();
    _messagesSubscription?.cancel();
    _profilesSubscription?.cancel();
    _schedulesSubscription?.cancel();
    _demoCalendarEvents.clear();
    isDemoMode = true;
    isLoading = false;
    isPasswordRecovery = false;
    _isAuthenticated = true;
    dataError = null;
    final demoUser = demo_data.demoProfiles.firstWhere(
      (profile) => profile.role == role,
    );
    currentUser = demoUser.copyWith(
      email: role == UserRole.talent
          ? 'talent.demo@commissionhub.local'
          : 'client.demo@commissionhub.local',
    );
    selectedCategory = 'All Skills';
    selectedCampus = 'All campuses';
    searchQuery = '';

    final demoClient = demo_data.demoProfiles.firstWhere(
      (profile) => profile.role == UserRole.client,
    );
    final demoTalent = demo_data.demoProfiles.firstWhere(
      (profile) => profile.role == UserRole.talent,
    );
    _commissions
      ..clear()
      ..addAll([
        CommissionItem(
          id: 'demo-task-design',
          clientId: demoClient.id,
          title: 'Campus event poster and social media kit',
          description: 'Create a bright event poster plus a matching set of social posts for a student organization.',
          category: 'Design',
          budget: 1800,
          budgetType: 'Fixed Rate (PHP)',
          clientName: demoClient.name,
          clientAvatar: demoClient.avatarUrl,
          isPhotoVerified: false,
          isCampusVerified: false,
          campusName: demoClient.schoolName,
          skillTags: ['#CANVA', '#BRANDING', '#SOCIAL'],
          deadline: 'Due: in 5 days',
          currentBids: 1,
          coverImageUrl: '',
          location: 'Remote',
          isEscrowGuaranteed: false,
        ),
        CommissionItem(
          id: 'demo-task-coding',
          clientId: demoClient.id,
          title: 'Portfolio landing page for a campus club',
          description: 'Build a responsive one-page portfolio site with an events section and contact details.',
          category: 'Coding',
          budget: 3200,
          budgetType: 'Fixed Rate (PHP)',
          clientName: demoClient.name,
          clientAvatar: demoClient.avatarUrl,
          isPhotoVerified: false,
          isCampusVerified: false,
          campusName: demoClient.schoolName,
          skillTags: ['#FLUTTER', '#WEB', '#UI'],
          deadline: 'Due: in 8 days',
          currentBids: 0,
          coverImageUrl: '',
          location: 'Remote',
          isEscrowGuaranteed: false,
        ),
      ]);
    _talents
      ..clear()
      ..addAll(
        demo_data.demoProfiles.where(
          (profile) => profile.role == UserRole.talent,
        ),
      );
    _demoBids.clear();
    _demoBids['demo-task-design'] = [
      CommissionBid(
        id: 'demo-bid-design-1',
        taskId: 'demo-task-design',
        talentId: demoTalent.id,
        talentName: demoTalent.name,
        campusName: demoTalent.schoolName,
        proposal: 'I can create a consistent poster and social pack, and share a first concept for feedback.',
        proposedBudget: 1600,
        status: 'pending',
      ),
    ];
    conversations
      ..clear()
      ..add(
        ChatConversation(
          id: 'demo-chat-1',
          otherUserId: role == UserRole.client ? demoTalent.id : demoClient.id,
          otherUserName: role == UserRole.client
              ? demoTalent.name
              : demoClient.name,
          otherUserAvatar: '',
          isVerified: false,
          otherUserRole: role == UserRole.client
              ? 'Talent · Sample Campus'
              : 'Client · Sample Campus',
          lastMessage: 'Welcome to the local demo workspace.',
          lastMessageTime: 'Now',
          isYourMove: false,
          activeJobTitle: 'Campus event poster and social media kit',
          messages: [
            ChatMessage(
              id: 'demo-message-1',
              text: 'Welcome to the local demo workspace.',
              isMe: false,
              timestamp: 'Now',
            ),
          ],
        ),
      );
    notifyListeners();
  }

  void notifyDataChanged() => notifyListeners();

  bool _isMissingSkillTagsColumn(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('skill_tags') &&
        (message.contains('does not exist') ||
            message.contains('42703') ||
            message.contains('schema cache'));
  }

  bool _isMissingMessagesTable(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('public.messages') ||
        (message.contains('messages') &&
            (message.contains('schema cache') ||
                message.contains('pgrst205')));
  }

  void _appendDataError(String message) {
    if (dataError == null || dataError!.isEmpty) {
      dataError = message;
    } else if (!dataError!.contains(message)) {
      dataError = '${dataError!}\n$message';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _tasksSubscription?.cancel();
    _bidsSubscription?.cancel();
    _conversationsSubscription?.cancel();
    _messagesSubscription?.cancel();
    _profilesSubscription?.cancel();
    _schedulesSubscription?.cancel();
    for (final stream in _demoBidStreams.values) {
      stream.close();
    }
    for (final stream in _demoMessageStreams.values) {
      stream.close();
    }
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
    bool forceReset = false,
  }) async {
    if (session == null && isDemoMode && !forceReset) return;
    if (session == null) {
      isDemoMode = false;
      _isAuthenticated = false;
      isPasswordRecovery = false;
      isLoading = false;
      _profileSchemaWarning = null;
      _tasksSubscription?.cancel();
      _bidsSubscription?.cancel();
      _conversationsSubscription?.cancel();
      _messagesSubscription?.cancel();
      _profilesSubscription?.cancel();
      _schedulesSubscription?.cancel();
      _calendarEvents.clear();
      _demoCalendarEvents.clear();
      for (final stream in _demoBidStreams.values) {
        stream.close();
      }
      for (final stream in _demoMessageStreams.values) {
        stream.close();
      }
      _demoBidStreams.clear();
      _demoMessageStreams.clear();
      _demoBids.clear();
      _demoReviews.clear();
      _demoReviewRecords.clear();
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

    isDemoMode = false;
    _isAuthenticated = true;
    isPasswordRecovery = isRecovery || isPasswordRecovery;
    isLoading = true;
    dataError = null;
    _profileSchemaWarning = null;
    try {
      await _loadProfile(session.user);
      await refreshCommissions();
      await refreshTalents();
      try {
        await _loadConversations();
      } catch (error) {
        _appendDataError(
          'Chat setup is incomplete: $error. Run supabase/schema.sql in the same project configured in lib/main.dart.',
        );
      }
      _subscribeToLiveData();
    } catch (error) {
      _appendDataError('Could not load your CommissionHub data: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadProfile(User authUser) async {
    Map<String, dynamic>? data;
    try {
      data = await _client
          .from('profiles')
          .select(_profileColumns)
          .eq('id', authUser.id)
          .maybeSingle();
    } catch (error) {
      if (!_isMissingSkillTagsColumn(error)) rethrow;
      _profileSchemaWarning =
          'Supabase is missing profiles.skill_tags. Loaded your profile without skill tags; run supabase/schema.sql in the same project configured in lib/main.dart.';
      data = await _client
          .from('profiles')
          .select(_profileColumnsWithoutSkillTags)
          .eq('id', authUser.id)
          .maybeSingle();
    }
    if (data == null) {
      throw StateError(
        'Your profile is missing. Re-run the Supabase setup SQL.',
      );
    }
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
            _appendDataError('Live commission updates are unavailable: $error');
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
            _appendDataError('Live bid updates are unavailable: $error');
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
            _appendDataError('Live conversation updates are unavailable: $error');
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
            _appendDataError('Live message previews are unavailable: $error');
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
            _appendDataError('Live talent updates are unavailable: $error');
          },
        );
    _schedulesSubscription?.cancel();
    _schedulesSubscription = _client
        .from('commission_schedules')
        .stream(primaryKey: ['id'])
        .listen(
          (_) {
            _refreshLiveCalendarEvents();
          },
          onError: (Object error, StackTrace stackTrace) {
            _appendDataError('Live calendar updates are unavailable: $error');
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
      _appendDataError('Could not refresh commission tasks: $error');
    }
  }

  Future<void> _refreshLiveTalents() async {
    try {
      await refreshTalents();
    } catch (error) {
      _appendDataError('Could not refresh campus talent: $error');
    }
  }

  Future<void> _refreshLiveConversations() async {
    try {
      await _loadConversations();
    } catch (error) {
      _appendDataError('Could not refresh conversations: $error');
    }
  }

  Future<void> refreshCommissions() async {
    if (isDemoMode) return;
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
    dataError = _profileSchemaWarning;
    notifyListeners();
  }

  Future<void> refreshTalents() async {
    if (isDemoMode) return;
    List<Map<String, dynamic>> rows;
    try {
      rows = List<Map<String, dynamic>>.from(
        await _client
            .from('profiles')
            .select(_profileColumns)
            .eq('role', 'talent')
            .order('created_at', ascending: false),
      );
    } catch (error) {
      if (!_isMissingSkillTagsColumn(error)) rethrow;
      _profileSchemaWarning ??=
          'Supabase is missing profiles.skill_tags. Loaded profiles without skill tags; run supabase/schema.sql in the same project configured in lib/main.dart.';
      rows = List<Map<String, dynamic>>.from(
        await _client
            .from('profiles')
            .select(_profileColumnsWithoutSkillTags)
            .eq('role', 'talent')
            .order('created_at', ascending: false),
      );
    }
    _talents
      ..clear()
      ..addAll(rows.map(_userProfileFromData));
    dataError = _profileSchemaWarning;
    notifyListeners();
  }

  UserProfile _userProfileFromData(Map<String, dynamic> data) {
    final interests = data['about_me_interests'];
    final skills = data['skill_tags'];
    final portfolio = data['portfolio_urls'];
    final captions = data['portfolio_captions'];
    final rating = data['rating'];
    final isVerified = data['is_verified'] == true;
    return UserProfile(
      id: data['id']?.toString() ?? '',
      name: data['full_name']?.toString() ?? 'Campus member',
      age: (data['age'] as num?)?.toInt() ?? 18,
      birthday: data['birthday']?.toString() ?? '',
      email: '',
      title: data['title']?.toString() ?? '',
      bio: data['bio']?.toString() ?? '',
      role: data['role'] == 'client' ? UserRole.client : UserRole.talent,
      avatarUrl: data['avatar_url']?.toString() ?? '',
      isPhotoVerified: isVerified,
      isCampusVerified: isVerified,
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
      idVerification: IdVerificationData(isVerified: isVerified),
    );
  }

  Future<UserProfile?> getPublicProfile(String userId) async {
    if (isDemoMode) {
      if (currentUser.id == userId) return currentUser;
      for (final profile in [..._talents, ...demo_data.demoProfiles]) {
        if (profile.id == userId) return profile;
      }
      return null;
    }

    Map<String, dynamic>? row;
    try {
      row = await _client
          .from('profiles')
          .select(_profileColumns)
          .eq('id', userId)
          .maybeSingle();
    } catch (error) {
      if (!_isMissingSkillTagsColumn(error)) rethrow;
      row = await _client
          .from('profiles')
          .select(_profileColumnsWithoutSkillTags)
          .eq('id', userId)
          .maybeSingle();
    }
    return row == null ? null : _userProfileFromData(row);
  }

  Future<List<Map<String, dynamic>>> getPublicReviews(String userId) async {
    if (isDemoMode) {
      return _demoReviewRecords
          .where((review) => review['reviewee_id'] == userId)
          .map((review) => Map<String, dynamic>.from(review))
          .toList();
    }
    final reviews = List<Map<String, dynamic>>.from(
      await _client
          .from('reviews')
          .select('id,reviewer_id,rating,comment,created_at')
          .eq('reviewee_id', userId)
          .order('created_at', ascending: false),
    );
    if (reviews.isEmpty) return const [];

    final reviewerIds = reviews
        .map((review) => review['reviewer_id'].toString())
        .toSet()
        .toList();
    final profiles = List<Map<String, dynamic>>.from(
      await _client
          .from('profiles')
          .select('id,full_name')
          .inFilter('id', reviewerIds),
    );
    final namesById = {
      for (final profile in profiles)
        profile['id'].toString():
            profile['full_name']?.toString() ?? 'Campus member',
    };
    return reviews
        .map(
          (review) => {
            ...review,
            'reviewer_name':
                namesById[review['reviewer_id'].toString()] ?? 'Campus member',
          },
        )
        .toList();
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
    if (userId == null) {
      throw const AuthException('Sign in before saving identity documents.');
    }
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
      if (isDemoMode) {
        final demoUser = demo_data.demoProfiles.firstWhere(
          (profile) => profile.role == role,
        );
        currentUser = demoUser.copyWith(
          email: role == UserRole.talent
              ? 'talent.demo@commissionhub.local'
              : 'client.demo@commissionhub.local',
        );
      } else {
        currentUser = currentUser.copyWith(role: role);
      }
      selectedCampus = 'All campuses';
      notifyListeners();
    }
  }

  void toggleRole() {
    setRole(
      currentUser.role == UserRole.talent ? UserRole.client : UserRole.talent,
    );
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

  void clearPortfolioBytes(int index) {
    _portfolioLocalBytes.remove(index);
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

  void clearAvatarLocalBytes() {
    avatarLocalBytes = null;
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
    if (isDemoMode) {
      await _handleAuthChange(null, forceReset: true);
      return;
    }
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
    if (isDemoMode) {
      if (currentRole != UserRole.client) {
        throw StateError('Switch to Client Mode to post a commission.');
      }
      _commissions.insert(
        0,
        item.copyWith(
          id: 'demo-task-${DateTime.now().microsecondsSinceEpoch}',
          clientId: currentUser.id,
          clientName: currentUser.name,
          campusName: currentUser.schoolName,
          deadline: 'Due: ${deadline.toLocal().toString().split(' ').first}',
          isPhotoVerified: currentUser.isPhotoVerified,
          isCampusVerified: currentUser.isCampusVerified,
        ),
      );
      notifyListeners();
      return;
    }
    if (currentRole != UserRole.client) {
      throw StateError('Switch to Client Mode to post a commission.');
    }
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sign in before posting a commission.');
    }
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
    if (isDemoMode) {
      final controller = _demoBidStreams.putIfAbsent(
        taskId,
        () => StreamController<List<CommissionBid>>.broadcast(),
      );
      scheduleMicrotask(() {
        if (!controller.isClosed) {
          controller.add(List.unmodifiable(_demoBids[taskId] ?? const []));
        }
      });
      return controller.stream;
    }
    return _client
        .from('bids')
        .stream(primaryKey: ['id'])
        .eq('task_id', taskId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(CommissionBid.fromMap).toList());
  }

  void _emitDemoBids(String taskId) {
    final controller = _demoBidStreams[taskId];
    if (controller != null && !controller.isClosed) {
      controller.add(List.unmodifiable(_demoBids[taskId] ?? const []));
    }
  }

  Future<ChatConversation> openDirectConversation(String talentId) async {
    if (isDemoMode) {
      for (final conversation in conversations) {
        if (conversation.otherUserId == talentId) return conversation;
      }
      final talent = _talents.firstWhere(
        (profile) => profile.id == talentId,
        orElse: () => demo_data.demoProfiles.firstWhere(
          (profile) => profile.role == UserRole.talent,
        ),
      );
      final conversation = ChatConversation(
        id: 'demo-chat-${DateTime.now().microsecondsSinceEpoch}',
        otherUserId: talent.id,
        otherUserName: talent.name,
        otherUserAvatar: talent.avatarUrl,
        isVerified: talent.isCampusVerified,
        otherUserRole: 'Talent · ${talent.schoolName}',
        lastMessage: 'Project conversation started.',
        lastMessageTime: 'Now',
        isYourMove: false,
        messages: [
          ChatMessage(
            id: 'demo-message-${DateTime.now().microsecondsSinceEpoch}',
            text: 'Project conversation started.',
            isMe: false,
            timestamp: 'Now',
          ),
        ],
      );
      conversations.insert(0, conversation);
      notifyListeners();
      return conversation;
    }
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
    if (isDemoMode) {
      if (currentRole != UserRole.talent) {
        throw StateError('Switch to Talent Mode to send a proposal.');
      }
      final bids = _demoBids.putIfAbsent(task.id, () => []);
      if (bids.any((bid) => bid.talentId == currentUser.id)) {
        throw StateError('You already sent a proposal for this task.');
      }
      bids.add(
        CommissionBid(
          id: 'demo-bid-${DateTime.now().microsecondsSinceEpoch}',
          taskId: task.id,
          talentId: currentUser.id,
          talentName: currentUser.name,
          campusName: currentUser.schoolName,
          proposal: proposal,
          proposedBudget: proposedBudget,
          status: 'pending',
        ),
      );
      final taskIndex = _commissions.indexWhere(
        (commission) => commission.id == task.id,
      );
      if (taskIndex >= 0) {
        _commissions[taskIndex] = _commissions[taskIndex].copyWith(
          currentBids: bids.length,
        );
      }
      _emitDemoBids(task.id);
      notifyListeners();
      return;
    }
    if (currentRole != UserRole.talent) {
      throw StateError('Switch to Talent Mode to send a proposal.');
    }
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sign in before submitting a bid.');
    }
    await _client.from('bids').insert({
      'task_id': task.id,
      'talent_id': userId,
      'proposal': proposal,
      'proposed_budget': proposedBudget,
    });
  }

  Future<void> updateBidStatus(CommissionBid bid, String status) async {
    if (isDemoMode) {
      if (status == 'accepted' ||
          status == 'declined' ||
          status == 'completed') {
        if (currentRole != UserRole.client) {
          throw StateError('Switch to Client Mode to manage proposals.');
        }
      }
      final bids = _demoBids[bid.taskId] ?? [];
      final index = bids.indexWhere((item) => item.id == bid.id);
      if (index < 0) throw StateError('This sample proposal no longer exists.');
      bids[index] = CommissionBid(
        id: bid.id,
        taskId: bid.taskId,
        talentId: bid.talentId,
        talentName: bid.talentName,
        campusName: bid.campusName,
        proposal: bid.proposal,
        proposedBudget: bid.proposedBudget,
        status: status,
        conversationId: bid.conversationId,
      );
      if (status == 'accepted') {
        await openDirectConversation(bid.talentId);
      }
      _emitDemoBids(bid.taskId);
      notifyListeners();
      return;
    }
    if (status == 'accepted' ||
        status == 'declined' ||
        status == 'completed') {
      if (currentRole != UserRole.client) {
        throw StateError('Switch to Client Mode to manage proposals.');
      }
    }
    if (status == 'accepted') {
      await _client.rpc('accept_commission_bid', params: {'p_bid_id': bid.id});
    } else {
      await _client.from('bids').update({'status': status}).eq('id', bid.id);
    }
    await _loadConversations();
    await refreshCommissions();
  }

  Future<void> markBidCompleted(CommissionBid bid) async {
    if (currentRole != UserRole.client) {
      throw StateError('Switch to Client Mode to complete a project.');
    }
    if (isDemoMode) {
      await updateBidStatus(bid, 'completed');
      return;
    }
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
    if (isDemoMode) {
      if (rating < 1 || rating > 5) {
        throw ArgumentError.value(rating, 'rating', 'Must be between 1 and 5.');
      }
      final key = '$taskId:${currentUser.id}';
      if (!_demoReviews.add(key)) {
        throw StateError(
          'A sample review was already submitted for this task.',
        );
      }
      _demoReviewRecords.add({
        'id': 'demo-review-${DateTime.now().microsecondsSinceEpoch}',
        'reviewer_id': currentUser.id,
        'reviewer_name': currentUser.name,
        'reviewee_id': revieweeId,
        'rating': rating,
        'comment': comment.trim(),
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
      final index = _talents.indexWhere((profile) => profile.id == revieweeId);
      if (index >= 0) {
        final profile = _talents[index];
        final nextCount = profile.reviewsCount + 1;
        _talents[index] = profile.copyWith(
          rating:
              ((profile.rating * profile.reviewsCount + rating) / nextCount),
          reviewsCount: nextCount,
        );
      }
      notifyListeners();
      return;
    }
    final reviewerId = _client.auth.currentUser?.id;
    if (reviewerId == null) {
      throw const AuthException('Sign in before leaving a review.');
    }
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
    if (isDemoMode) {
      return _demoReviews.contains('$taskId:${currentUser.id}');
    }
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
    final conversationsData = List<Map<String, dynamic>>.from(rows)
        .where(
          (row) => row['client_id'] == userId
              ? row['client_hidden'] != true
              : row['talent_hidden'] != true,
        )
        .toList();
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
    var messageRows = <Map<String, dynamic>>[];
    if (conversationIds.isNotEmpty) {
      try {
        messageRows = List<Map<String, dynamic>>.from(
          await _client
              .from('messages')
              .select()
              .inFilter('conversation_id', conversationIds)
              .order('created_at', ascending: false),
        );
      } catch (error) {
        if (!_isMissingMessagesTable(error)) rethrow;
        _appendDataError(
          'Chat messages are unavailable because public.messages is missing. Run supabase/schema.sql in the same project configured in lib/main.dart.',
        );
      }
    }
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
    if (isDemoMode) {
      final controller = _demoMessageStreams.putIfAbsent(
        conversationId,
        () => StreamController<List<Map<String, dynamic>>>.broadcast(),
      );
      scheduleMicrotask(() {
        if (!controller.isClosed) {
          controller.add(_demoMessageRows(conversationId));
        }
      });
      return controller.stream;
    }
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at');
  }

  List<Map<String, dynamic>> _demoMessageRows(String conversationId) {
    ChatConversation? conversation;
    for (final item in conversations) {
      if (item.id == conversationId) {
        conversation = item;
        break;
      }
    }
    if (conversation == null) return const [];
    final now = DateTime.now().toUtc();
    return conversation.messages
        .asMap()
        .entries
        .map(
          (entry) {
            final message = entry.value;
            return <String, dynamic>{
              'id': message.id,
              'body': message.text,
              'sender_id': message.isMe
                  ? currentUser.id
                  : conversation!.otherUserId,
              'created_at': now
                  .subtract(
                    Duration(
                      seconds: conversation!.messages.length - entry.key,
                    ),
                  )
                  .toIso8601String(),
              'attachment_path': message.attachmentPath,
              'attachment_name': message.attachmentName,
              'attachment_content_type': message.attachmentContentType,
              'attachment_size': message.attachmentSize,
              'attachment_bytes': message.attachmentBytes,
            };
          },
        )
        .toList();
  }

  void _emitDemoMessages(String conversationId) {
    final controller = _demoMessageStreams[conversationId];
    if (controller != null && !controller.isClosed) {
      controller.add(_demoMessageRows(conversationId));
    }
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

  // --- COMMISSION-BASED CALENDAR & SCHEDULING ---
  List<CalendarEvent> get calendarEvents => List.unmodifiable(
    isDemoMode ? _demoCalendarEvents : _calendarEvents,
  );

  Future<List<CalendarScheduleOption>> getSchedulableCommissions() async {
    if (isDemoMode) {
      final options = <CalendarScheduleOption>[];
      for (final bids in _demoBids.values) {
        for (final bid in bids.where((item) => item.status == 'accepted')) {
          CommissionItem? commission;
          for (final item in _commissions) {
            if (item.id == bid.taskId) {
              commission = item;
              break;
            }
          }
          if (commission == null) continue;
          if (currentRole == UserRole.client &&
              commission.clientId == currentUser.id) {
            options.add(
              CalendarScheduleOption(
                bidId: bid.id,
                taskId: bid.taskId,
                title: commission.title,
                partnerName: bid.talentName,
              ),
            );
          } else if (currentRole == UserRole.talent &&
              bid.talentId == currentUser.id) {
            options.add(
              CalendarScheduleOption(
                bidId: bid.id,
                taskId: bid.taskId,
                title: commission.title,
                partnerName: commission.clientName,
              ),
            );
          }
        }
      }
      return options;
    }

    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sign in before scheduling a commission.');
    }
    final bids = List<Map<String, dynamic>>.from(
      await _client
          .from('bids')
          .select('id,task_id,talent_id,talent_name')
          .eq('status', 'accepted'),
    );
    if (bids.isEmpty) return const [];
    final taskIds = bids.map((bid) => bid['task_id'].toString()).toSet();
    final tasks = List<Map<String, dynamic>>.from(
      await _client
          .from('commission_tasks')
          .select('id,title,client_id,client_name')
          .inFilter('id', taskIds.toList()),
    );
    final tasksById = {for (final task in tasks) task['id'].toString(): task};
    final options = <CalendarScheduleOption>[];
    for (final bid in bids) {
      final task = tasksById[bid['task_id'].toString()];
      if (task == null) continue;
      final isClient = task['client_id'] == userId;
      final isTalent = bid['talent_id'] == userId;
      if ((currentRole == UserRole.client && isClient) ||
          (currentRole == UserRole.talent && isTalent)) {
        options.add(
          CalendarScheduleOption(
            bidId: bid['id'].toString(),
            taskId: bid['task_id'].toString(),
            title: task['title']?.toString() ?? 'Commission',
            partnerName: currentRole == UserRole.client
                ? bid['talent_name']?.toString() ?? 'Campus talent'
                : task['client_name']?.toString() ?? 'Campus client',
          ),
        );
      }
    }
    return options;
  }

  Future<void> refreshCalendarEvents() async {
    if (isDemoMode) {
      notifyListeners();
      return;
    }
    await _refreshLiveCalendarEvents();
  }

  Future<void> _refreshLiveCalendarEvents() async {
    if (isDemoMode || _client.auth.currentUser == null) return;
    final rows = List<Map<String, dynamic>>.from(
      await _client
          .from('commission_schedules')
          .select('id,bid_id,task_id,scheduled_by,scheduled_at,duration_minutes')
          .order('scheduled_at'),
    );
    if (rows.isEmpty) {
      _calendarEvents.clear();
      notifyListeners();
      return;
    }
    final bidIds = rows.map((row) => row['bid_id'].toString()).toSet();
    final taskIds = rows.map((row) => row['task_id'].toString()).toSet();
    final bids = List<Map<String, dynamic>>.from(
      await _client
          .from('bids')
          .select('id,talent_id,talent_name')
          .inFilter('id', bidIds.toList()),
    );
    final tasks = List<Map<String, dynamic>>.from(
      await _client
          .from('commission_tasks')
          .select('id,title,client_id,client_name')
          .inFilter('id', taskIds.toList()),
    );
    final bidsById = {for (final bid in bids) bid['id'].toString(): bid};
    final tasksById = {for (final task in tasks) task['id'].toString(): task};
    final userId = _client.auth.currentUser!.id;
    _calendarEvents
      ..clear()
      ..addAll(
        rows.map((row) {
          final bid = bidsById[row['bid_id'].toString()];
          final task = tasksById[row['task_id'].toString()];
          final partnerName = currentRole == UserRole.client
              ? (bid == null
                    ? 'Campus talent'
                    : bid['talent_name']?.toString() ?? 'Campus talent')
              : (task == null
                    ? 'Campus client'
                    : task['client_name']?.toString() ?? 'Campus client');
          return CalendarEvent(
            id: row['id'].toString(),
            bidId: row['bid_id'].toString(),
            taskId: row['task_id'].toString(),
            title: task?['title']?.toString() ?? 'Commission',
            partnerName: partnerName,
            dateTime: DateTime.parse(row['scheduled_at'].toString()).toLocal(),
            durationMinutes: (row['duration_minutes'] as num).toInt(),
            scheduledBy: row['scheduled_by']?.toString() ?? userId,
          );
        }),
      );
    notifyListeners();
  }

  Future<void> scheduleCommission({
    required CalendarScheduleOption commission,
    required DateTime dateTime,
    required int durationMinutes,
  }) async {
    if (durationMinutes < 15 || durationMinutes > 480) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'Duration must be between 15 and 480 minutes.',
      );
    }
    if (isDemoMode) {
      _demoCalendarEvents.add(
        CalendarEvent(
          id: 'demo-schedule-${DateTime.now().microsecondsSinceEpoch}',
          bidId: commission.bidId,
          taskId: commission.taskId,
          title: commission.title,
          partnerName: commission.partnerName,
          dateTime: dateTime,
          durationMinutes: durationMinutes,
          scheduledBy: currentUser.id,
        ),
      );
      notifyListeners();
      return;
    }
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sign in before scheduling a commission.');
    }
    await _client.from('commission_schedules').insert({
      'bid_id': commission.bidId,
      'task_id': commission.taskId,
      'scheduled_by': userId,
      'scheduled_at': dateTime.toUtc().toIso8601String(),
      'duration_minutes': durationMinutes,
    });
    await _refreshLiveCalendarEvents();
  }

  Future<void> deleteCalendarEvent(CalendarEvent event) async {
    if (isDemoMode) {
      _demoCalendarEvents.removeWhere((item) => item.id == event.id);
      notifyListeners();
      return;
    }
    await _client
        .from('commission_schedules')
        .delete()
        .eq('id', event.id)
        .eq('scheduled_by', currentUser.id);
    await _refreshLiveCalendarEvents();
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
    if (isDemoMode) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index < 0) {
        throw StateError('This sample conversation is unavailable.');
      }
      final conversation = conversations[index];
      final now = DateTime.now();
      final message = ChatMessage(
        id: 'demo-message-${now.microsecondsSinceEpoch}',
        text: text.trim(),
        isMe: true,
        timestamp:
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      );
      conversations[index] = conversation.copyWith(
        lastMessage: message.text,
        lastMessageTime: message.timestamp,
        isYourMove: true,
        messages: [...conversation.messages, message],
      );
      _emitDemoMessages(conversationId);
      notifyListeners();
      return;
    }
    final senderId = _client.auth.currentUser?.id;
    if (senderId == null) {
      throw const AuthException('Sign in before sending a message.');
    }
    await _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': senderId,
      'body': text.trim(),
    });
  }

  Future<void> sendMessageAttachment({
    required String conversationId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    String caption = '',
  }) async {
    final trimmedCaption = caption.trim();
    if (isDemoMode) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index < 0) {
        throw StateError('This sample conversation is unavailable.');
      }
      final now = DateTime.now();
      final message = ChatMessage(
        id: 'demo-message-${now.microsecondsSinceEpoch}',
        text: trimmedCaption,
        isMe: true,
        timestamp:
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        attachmentName: fileName,
        attachmentContentType: contentType,
        attachmentSize: bytes.length,
        attachmentBytes: bytes,
      );
      conversations[index] = conversations[index].copyWith(
        lastMessage: trimmedCaption.isEmpty ? fileName : trimmedCaption,
        lastMessageTime: message.timestamp,
        isYourMove: true,
        messages: [...conversations[index].messages, message],
      );
      _emitDemoMessages(conversationId);
      notifyListeners();
      return;
    }

    final senderId = _client.auth.currentUser?.id;
    if (senderId == null) {
      throw const AuthException('Sign in before uploading message media.');
    }
    final safeFileName = fileName.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]'),
      '_',
    );
    final path =
        '$conversationId/$senderId/${DateTime.now().microsecondsSinceEpoch}_$safeFileName';
    await _client.storage.from('messages').uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType),
    );

    try {
      await _client.from('messages').insert({
        'conversation_id': conversationId,
        'sender_id': senderId,
        'body': trimmedCaption.isEmpty ? fileName : trimmedCaption,
        'attachment_path': path,
        'attachment_name': fileName,
        'attachment_content_type': contentType,
        'attachment_size': bytes.length,
      });
    } catch (error, stackTrace) {
      try {
        await _client.storage.from('messages').remove([path]);
      } catch (cleanupError) {
        _appendDataError('Uploaded message media could not be cleaned up: $cleanupError');
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<String> createMessageAttachmentUrl(String path) async {
    if (isDemoMode) {
      throw StateError('Sample conversation attachments are stored only in memory.');
    }
    final response = await _client.storage
        .from('messages')
        .createSignedUrl(path, 3600);
    return response;
  }

  Future<void> deleteConversation(String conversationId) async {
    if (isDemoMode) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index < 0) {
        throw StateError('This sample conversation is no longer available.');
      }
      conversations.removeAt(index);
      await _demoMessageStreams.remove(conversationId)?.close();
      notifyListeners();
      return;
    }
    if (_client.auth.currentUser == null) {
      throw const AuthException('Sign in before deleting a conversation.');
    }
    await _client.rpc(
      'hide_commission_conversation',
      params: {'p_conversation_id': conversationId},
    );
    await _loadConversations();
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
