import 'dart:async';

import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/network/session_store.dart';
import 'features/admin_dashboard/admin_dashboard_page.dart';
import 'features/admin_dashboard/admin_dashboard_repository.dart';
import 'features/auth/oidc_auth_repository.dart';
import 'features/class_management/class_management_repository.dart';
import 'features/user_management/user_management_repository.dart';
import 'features/invitation_management/invitation_management_repository.dart';
import 'features/invitation_management/invitation_management_page.dart';
import 'features/filiere_management/filiere_management_repository.dart';
import 'features/class_feed/class_post.dart';
import 'features/class_feed/class_posts_repository.dart';
import 'features/class_feed/class_comment.dart';
import 'features/class_feed/class_comments_repository.dart';
import 'features/messaging/direct_chat_page.dart';
import 'features/messaging/direct_messaging_repository.dart';
import 'features/messaging/messaging_realtime_client.dart';
import 'features/notifications/device_token_repository.dart';
import 'features/notifications/push_notification_service.dart';
import 'features/university_catalog/university_catalog_repository.dart';
import 'features/university_catalog/university_catalog.dart';
import 'features/university_management/university_management_repository.dart';

void main() {
  runApp(const UniversitySocialApp());
}

class UniversitySocialApp extends StatelessWidget {
  const UniversitySocialApp({super.key, this.signedIn, this.catalogRepository});

  /// Only used by widget tests to avoid depending on platform secure storage.
  final bool? signedIn;
  final UniversityCatalogRepository? catalogRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Réseau Universitaire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B4BDB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      home: AuthGate(
        initialSignedIn: signedIn,
        catalogRepository: catalogRepository,
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.initialSignedIn, this.catalogRepository});

  final bool? initialSignedIn;
  final UniversityCatalogRepository? catalogRepository;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AppConfig _config = AppConfig.fromEnvironment();
  late final SessionStore _sessionStore = const SessionStore();
  late final ApiClient _apiClient = ApiClient(
    config: _config,
    sessionStore: _sessionStore,
  );
  late final ClassPostsRepository _postsRepository = ClassPostsRepository(
    _apiClient,
  );
  late final ClassCommentsRepository _commentsRepository =
      ClassCommentsRepository(_apiClient);
  late final UniversityCatalogRepository _catalogRepository =
      widget.catalogRepository ?? ApiUniversityCatalogRepository(_apiClient);
  late final PushNotificationService _pushNotificationService =
      PushNotificationService(DeviceTokenRepository(_apiClient));
  late final DirectMessagingRepository _messagingRepository =
      DirectMessagingRepository(_apiClient);
  late final AdminDashboardRepository _adminDashboardRepository =
      ApiAdminDashboardRepository(_apiClient);
  late final UniversityManagementRepository _universityManagementRepository =
      ApiUniversityManagementRepository(_apiClient);
  late final FiliereManagementRepository _filiereManagementRepository =
      ApiFiliereManagementRepository(_apiClient);
  late final ClassManagementRepository _classManagementRepository =
      ApiClassManagementRepository(_apiClient);
  late final UserManagementRepository _userManagementRepository =
      ApiUserManagementRepository(_apiClient);
  late final InvitationManagementRepository _invitationManagementRepository =
      ApiInvitationManagementRepository(_apiClient);
  late final MessagingRealtimeClient _realtimeClient = MessagingRealtimeClient(
    apiBaseUrl: _config.apiBaseUrl,
    sessionStore: _sessionStore,
  );
  late final OidcAuthRepository _authRepository = OidcAuthRepository(
    config: _config,
    sessionStore: _sessionStore,
  );
  late Future<bool> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = widget.initialSignedIn != null
        ? Future.value(widget.initialSignedIn!)
        : _hasSession();
  }

  Future<bool> _hasSession() async {
    final token = await _sessionStore.readAccessToken();
    return token != null && token.isNotEmpty;
  }

  void _refreshSession() {
    setState(() => _sessionFuture = _hasSession());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingScreen();
        }
        if (snapshot.data == true) {
          return HomeShell(
            onSignedOut: _refreshSession,
            authRepository: _authRepository,
            postsRepository: _postsRepository,
            commentsRepository: _commentsRepository,
            classGroupId: _config.defaultClassGroupId,
            messagingRepository: _messagingRepository,
            catalogRepository: _catalogRepository,
            pushNotificationService: _pushNotificationService,
            enablePushNotifications: widget.initialSignedIn == null,
            realtimeClient: _realtimeClient,
            conversationId: _config.defaultConversationId,
            adminDashboardRepository: _adminDashboardRepository,
            universityManagementRepository: _universityManagementRepository,
            filiereManagementRepository: _filiereManagementRepository,
            classManagementRepository: _classManagementRepository,
            userManagementRepository: _userManagementRepository,
            invitationManagementRepository: _invitationManagementRepository,
          );
        }
        return LoginPage(
          config: _config,
          authRepository: _authRepository,
          onSignedIn: _refreshSession,
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.config,
    required this.authRepository,
    required this.onSignedIn,
    super.key,
  });

  final AppConfig config;
  final OidcAuthRepository authRepository;
  final VoidCallback onSignedIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authRepository.signIn();
      if (mounted) widget.onSignedIn();
    } on AuthConfigurationException {
      setState(
        () => _error =
            'La connexion n’est pas encore configurée pour cet environnement.',
      );
    } catch (_) {
      setState(() => _error = 'Connexion annulée ou impossible. Réessayez.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.school,
                      color: colors.onPrimaryContainer,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Bienvenue sur EHEI Connect',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Le fil privé de votre université pour apprendre, échanger et rester connecté à vos classes.',
                  ),
                  const SizedBox(height: 28),
                  Card(
                    elevation: 0,
                    color: colors.surfaceContainerHighest,
                    child: const Padding(
                      padding: EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Icon(Icons.verified_user_outlined),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Accès sécurisé par le compte de votre université.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: TextStyle(color: colors.error)),
                  ],
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isLoading ? null : _signIn,
                      icon: _isLoading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.login),
                      label: Text(
                        _isLoading
                            ? 'Connexion…'
                            : 'Se connecter avec mon université',
                      ),
                    ),
                  ),
                  if (!widget.config.isOidcConfigured) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Pour le développement local, configurez OIDC_ISSUER_URL et OIDC_CLIENT_ID.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.onSignedOut,
    required this.authRepository,
    required this.postsRepository,
    required this.commentsRepository,
    required this.classGroupId,
    required this.messagingRepository,
    required this.realtimeClient,
    required this.catalogRepository,
    required this.pushNotificationService,
    required this.enablePushNotifications,
    required this.conversationId,
    required this.adminDashboardRepository,
    required this.universityManagementRepository,
    required this.filiereManagementRepository,
    required this.classManagementRepository,
    required this.userManagementRepository,
    required this.invitationManagementRepository,
    super.key,
  });

  final VoidCallback onSignedOut;
  final OidcAuthRepository authRepository;
  final ClassPostsRepository postsRepository;
  final ClassCommentsRepository commentsRepository;
  final String classGroupId;
  final DirectMessagingRepository messagingRepository;
  final MessagingRealtimeClient realtimeClient;
  final UniversityCatalogRepository catalogRepository;
  final PushNotificationService pushNotificationService;
  final bool enablePushNotifications;
  final String conversationId;
  final AdminDashboardRepository adminDashboardRepository;
  final UniversityManagementRepository universityManagementRepository;
  final FiliereManagementRepository filiereManagementRepository;
  final ClassManagementRepository classManagementRepository;
  final UserManagementRepository userManagementRepository;
  final InvitationManagementRepository invitationManagementRepository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  late String _selectedClassId = widget.classGroupId;

  @override
  void initState() {
    super.initState();
    if (widget.enablePushNotifications) {
      unawaited(widget.pushNotificationService.initialize());
    }
  }

  List<Widget> get _pages => [
    FeedPage(
      postsRepository: widget.postsRepository,
      commentsRepository: widget.commentsRepository,
      classGroupId: _selectedClassId,
    ),
    ClassesPage(
      repository: widget.catalogRepository,
      selectedClassId: _selectedClassId,
      onClassSelected: (classId) {
        setState(() {
          _selectedClassId = classId;
          _selectedIndex = 0;
        });
      },
    ),
    DirectChatPage(
      repository: widget.messagingRepository,
      realtimeClient: widget.realtimeClient,
      conversationId: widget.conversationId,
    ),
    ProfilePage(
      onOpenAdminDashboard: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AdminDashboardPage(
              repository: widget.adminDashboardRepository,
              universityRepository: widget.universityManagementRepository,
              filiereRepository: widget.filiereManagementRepository,
              classRepository: widget.classManagementRepository,
              userRepository: widget.userManagementRepository,
              invitationRepository: widget.invitationManagementRepository,
            ),
          ),
        );
      },
      onSignOut: () async {
        await widget.pushNotificationService.dispose();
        await widget.authRepository.signOut();
        widget.onSignedOut();
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class FeedPage extends StatefulWidget {
  const FeedPage({
    required this.postsRepository,
    required this.commentsRepository,
    required this.classGroupId,
    super.key,
  });

  final ClassPostsRepository postsRepository;
  final ClassCommentsRepository commentsRepository;
  final String classGroupId;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late Future<List<ClassPost>>? _postsFuture;
  final _composerController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _postsFuture = widget.classGroupId.isEmpty
        ? null
        : widget.postsRepository.listForClass(widget.classGroupId);
  }

  @override
  void didUpdateWidget(covariant FeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.classGroupId != widget.classGroupId) {
      _postsFuture = widget.classGroupId.isEmpty
          ? null
          : widget.postsRepository.listForClass(widget.classGroupId);
    }
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    final content = _composerController.text.trim();
    if (content.isEmpty || _isSubmitting || widget.classGroupId.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await widget.postsRepository.create(widget.classGroupId, content);
      _composerController.clear();
      await _reload();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Publication envoyée.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Impossible de publier. Vérifiez vos droits et votre connexion.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _confirmDelete(ClassPost post) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la publication ?'),
        content: const Text(
          'La publication sera masquée pour tous les membres de la classe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    try {
      await widget.postsRepository.delete(widget.classGroupId, post.id);
      await _reload();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Publication supprimée.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  Future<void> _openComments(ClassPost post) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => CommentsSheet(
        classGroupId: widget.classGroupId,
        post: post,
        repository: widget.commentsRepository,
      ),
    );
  }

  Future<void> _reload() async {
    if (widget.classGroupId.isEmpty) return;
    setState(() {
      _postsFuture = widget.postsRepository.listForClass(widget.classGroupId);
    });
    await _postsFuture;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour, étudiant 👋',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Les nouvelles de votre communauté',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(Icons.person, color: colors.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          sliver: SliverToBoxAdapter(
            child: Card(
              elevation: 0,
              color: colors.primary,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, color: colors.onPrimary, size: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Découvrez les discussions de vos classes.',
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                if (widget.classGroupId.isNotEmpty) ...[
                  _buildComposer(context),
                  const SizedBox(height: 16),
                ],
                _buildPosts(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComposer(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const CircleAvatar(child: Icon(Icons.person_outline)),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _composerController,
                minLines: 1,
                maxLines: 5,
                maxLength: 2000,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'Partager avec votre classe…',
                  border: InputBorder.none,
                  counterText: '',
                ),
                enabled: !_isSubmitting,
              ),
            ),
            IconButton.filled(
              onPressed: _isSubmitting ? null : _createPost,
              tooltip: 'Publier',
              icon: _isSubmitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPosts(BuildContext context) {
    if (_postsFuture == null) {
      return const Column(
        children: [
          PostCard(
            author: 'Configuration requise',
            time: 'Environnement local',
            title: 'Votre fil de classe arrive ici',
            content: 'Sélectionnez une classe dans l’onglet Classes pour charger ses publications sécurisées.',
            icon: Icons.school_outlined,
          ),
        ],
      );
    }

    return FutureBuilder<List<ClassPost>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snapshot.hasError) {
          return Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.cloud_off_outlined),
              title: const Text('Fil indisponible'),
              subtitle: const Text('Vérifiez votre connexion puis réessayez.'),
              trailing: IconButton(
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
                tooltip: 'Réessayer',
              ),
            ),
          );
        }
        final posts = snapshot.data ?? const <ClassPost>[];
        if (posts.isEmpty) {
          return const Card(
            elevation: 0,
            child: ListTile(
              leading: Icon(Icons.forum_outlined),
              title: Text('Aucune publication'),
              subtitle: Text('Soyez le premier à lancer la discussion.'),
            ),
          );
        }
        return Column(
          children: posts
              .map(
                (post) => PostCard(
                  author: post.author?.displayName ?? 'Membre de la classe',
                  time: _relativeTime(post.createdAt),
                  title: 'Discussion de classe',
                  content: post.content,
                  icon: post.author?.role == 'PROFESSOR'
                      ? Icons.school_outlined
                      : Icons.person_outline,
                  onDelete: post.canDelete ? () => _confirmDelete(post) : null,
                  onReply: () => _openComments(post),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }

  String _relativeTime(DateTime createdAt) {
    final age = DateTime.now().difference(createdAt);
    if (age.inMinutes < 1) return 'À l’instant';
    if (age.inHours < 1) return 'Il y a ${age.inMinutes} min';
    if (age.inDays < 1) return 'Il y a ${age.inHours} h';
    return 'Il y a ${age.inDays} j';
  }
}

class PostCard extends StatelessWidget {
  const PostCard({
    required this.author,
    required this.time,
    required this.title,
    required this.content,
    required this.icon,
    this.onDelete,
    this.onReply,
    super.key,
  });

  final String author;
  final String time;
  final String title;
  final String content;
  final IconData icon;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(child: Icon(icon, size: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        author,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(time, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (onDelete != null)
                  PopupMenuButton<String>(
                    tooltip: 'Actions',
                    onSelected: (value) {
                      if (value == 'delete') onDelete!();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(content),
            const SizedBox(height: 14),
            InkWell(
              onTap: onReply,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 19),
                    SizedBox(width: 6),
                    Text('Répondre'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    required this.classGroupId,
    required this.post,
    required this.repository,
    super.key,
  });

  final String classGroupId;
  final ClassPost post;
  final ClassCommentsRepository repository;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  late Future<List<ClassComment>> _commentsFuture;
  final _controller = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _commentsFuture = _loadComments();
  }

  Future<List<ClassComment>> _loadComments() =>
      widget.repository.listForPost(widget.classGroupId, widget.post.id);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _commentsFuture = _loadComments());
    await _commentsFuture;
  }

  Future<void> _submit() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await widget.repository.create(
        widget.classGroupId,
        widget.post.id,
        content,
      );
      _controller.clear();
      await _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’envoyer la réponse.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _delete(ClassComment comment) async {
    try {
      await widget.repository.delete(
        widget.classGroupId,
        widget.post.id,
        comment.id,
      );
      await _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de supprimer la réponse.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Réponses',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Fermer',
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<ClassComment>>(
                future: _commentsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: TextButton.icon(
                        onPressed: _reload,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Recharger les réponses'),
                      ),
                    );
                  }
                  final comments = snapshot.data ?? const <ClassComment>[];
                  if (comments.isEmpty) {
                    return const Center(
                      child: Text('Aucune réponse. Lancez la discussion !'),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: comments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(
                          comment.author.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(comment.content),
                        trailing: comment.canDelete
                            ? IconButton(
                                onPressed: () => _delete(comment),
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Supprimer',
                              )
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 10, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLength: 2000,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Écrire une réponse…',
                        counterText: '',
                      ),
                      enabled: !_isSubmitting,
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _isSubmitting ? null : _submit,
                    tooltip: 'Envoyer',
                    icon: _isSubmitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClassesPage extends StatefulWidget {
  const ClassesPage({
    required this.repository,
    required this.onClassSelected,
    this.selectedClassId,
    super.key,
  });

  final UniversityCatalogRepository repository;
  final String? selectedClassId;
  final ValueChanged<String> onClassSelected;

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  late Future<List<UniversityClass>> _classesFuture;

  @override
  void initState() {
    super.initState();
    _classesFuture = widget.repository.listClasses();
  }

  Future<void> _reload() async {
    setState(() => _classesFuture = widget.repository.listClasses());
    await _classesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<List<UniversityClass>>(
        future: _classesFuture,
        builder: (context, snapshot) {
          final classes = snapshot.data ?? const <UniversityClass>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Mes classes',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Retrouvez vos espaces pédagogiques.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                _CatalogError(onRetry: _reload)
              else if (classes.isEmpty)
                const _EmptyCatalog()
              else
                ...classes.map(
                  (item) => ClassTile(
                    title: item.name,
                    subtitle: [
                      if (item.filiereName != null) item.filiereName!,
                      if (item.professorName != null) item.professorName!,
                      item.academicYear,
                    ].join(' • '),
                    icon: Icons.school_outlined,
                    selected: item.id == widget.selectedClassId,
                    onTap: () => widget.onClassSelected(item.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_off_outlined),
        title: const Text('Impossible de charger vos classes'),
        subtitle: const Text('Vérifiez votre connexion puis réessayez.'),
        trailing: IconButton(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          tooltip: 'Réessayer',
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.school_outlined),
        title: Text('Aucune classe pour le moment'),
        subtitle: Text('Votre administration vous ajoutera à une classe.'),
      ),
    );
  }
}

class ClassTile extends StatelessWidget {
  const ClassTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        onTap: onTap,
        selected: selected,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: Icon(selected ? Icons.check_circle : Icons.chevron_right),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.onSignOut,
    this.onOpenAdminDashboard,
    super.key,
  });

  final Future<void> Function() onSignOut;
  final VoidCallback? onOpenAdminDashboard;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Mon profil',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        const Card(
          elevation: 0,
          child: ListTile(
            contentPadding: EdgeInsets.all(18),
            leading: CircleAvatar(radius: 28, child: Icon(Icons.person)),
            title: Text(
              'Étudiant',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('Filière Développement informatique'),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          elevation: 0,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.notifications_outlined),
                title: Text('Notifications'),
                trailing: Icon(Icons.chevron_right),
              ),
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Confidentialité'),
                trailing: Icon(Icons.chevron_right),
              ),
              ListTile(
                leading: Icon(Icons.help_outline),
                title: Text('Aide'),
                trailing: Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          child: ListTile(
            onTap: onOpenAdminDashboard,
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Espace administration'),
            subtitle: const Text('Consulter les statistiques de l’université'),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}
