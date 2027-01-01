import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import 'admin_dashboard.dart';
import 'admin_dashboard_repository.dart';
import '../university_management/university_management_page.dart';
import '../university_management/university_management_repository.dart';
import '../filiere_management/filiere_management_page.dart';
import '../filiere_management/filiere_management_repository.dart';
import '../class_management/class_management_page.dart';
import '../class_management/class_management_repository.dart';
import '../user_management/user_management_page.dart';
import '../user_management/user_management_repository.dart';
import '../invitation_management/invitation_management_page.dart';
import '../invitation_management/invitation_management_repository.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    required this.repository,
    required this.universityRepository,
    required this.filiereRepository,
    required this.classRepository,
    required this.userRepository,
    required this.invitationRepository,
    super.key,
  });

  final AdminDashboardRepository repository;
  final UniversityManagementRepository universityRepository;
  final FiliereManagementRepository filiereRepository;
  final ClassManagementRepository classRepository;
  final UserManagementRepository userRepository;
  final InvitationManagementRepository invitationRepository;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<AdminDashboard> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = widget.repository.load();
  }

  Future<void> _refresh() async {
    final future = widget.repository.load();
    setState(() => _dashboardFuture = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<AdminDashboard>(
          future: _dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _DashboardLoading();
            }
            if (snapshot.hasError) {
              return _DashboardError(
                error: snapshot.error,
                onRetry: () => setState(() {
                  _dashboardFuture = widget.repository.load();
                }),
              );
            }
            final dashboard = snapshot.data;
            if (dashboard == null) return const _DashboardError();
            return _DashboardContent(
              dashboard: dashboard,
              universityRepository: widget.universityRepository,
              filiereRepository: widget.filiereRepository,
              classRepository: widget.classRepository,
              userRepository: widget.userRepository,
              invitationRepository: widget.invitationRepository,
            );
          },
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.dashboard,
    required this.universityRepository,
    required this.filiereRepository,
    required this.classRepository,
    required this.userRepository,
    required this.invitationRepository,
  });

  final AdminDashboard dashboard;
  final UniversityManagementRepository universityRepository;
  final FiliereManagementRepository filiereRepository;
  final ClassManagementRepository classRepository;
  final UserManagementRepository userRepository;
  final InvitationManagementRepository invitationRepository;

  @override
  Widget build(BuildContext context) {
    final statistics = dashboard.statistics;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          dashboard.universityName,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Vue d’ensemble de votre université',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    UniversityManagementPage(repository: universityRepository),
              ),
            );
          },
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Gérer les informations de l’université'),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    FiliereManagementPage(repository: filiereRepository),
              ),
            );
          },
          icon: const Icon(Icons.account_tree_outlined),
          label: const Text('Gérer les filières'),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ClassManagementPage(repository: classRepository),
              ),
            );
          },
          icon: const Icon(Icons.class_outlined),
          label: const Text('Gérer les classes'),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UserManagementPage(repository: userRepository),
              ),
            );
          },
          icon: const Icon(Icons.people_alt_outlined),
          label: const Text('Gérer les utilisateurs'),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => InvitationManagementPage(
                  repository: invitationRepository,
                ),
              ),
            );
          },
          icon: const Icon(Icons.mark_email_unread_outlined),
          label: const Text('Gérer les invitations'),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 600 ? 4 : 2;
            return GridView.count(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns == 4 ? 1.35 : 1.2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _StatisticCard(
                  label: 'Utilisateurs actifs',
                  value: statistics.totalActiveUsers,
                  icon: Icons.people_alt_outlined,
                  color: Colors.indigo,
                ),
                _StatisticCard(
                  label: 'Étudiants',
                  value: statistics.students,
                  icon: Icons.school_outlined,
                  color: Colors.blue,
                ),
                _StatisticCard(
                  label: 'Professeurs',
                  value: statistics.professors,
                  icon: Icons.co_present_outlined,
                  color: Colors.deepPurple,
                ),
                _StatisticCard(
                  label: 'Invitations en attente',
                  value: statistics.pendingInvitations,
                  icon: Icons.mark_email_unread_outlined,
                  color: Colors.orange,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Structure universitaire',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                _SummaryRow(
                  icon: Icons.account_tree_outlined,
                  label: 'Filières actives',
                  value: statistics.filieres,
                ),
                _SummaryRow(
                  icon: Icons.class_outlined,
                  label: 'Classes actives',
                  value: statistics.classes,
                ),
                _SummaryRow(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Administrateurs actifs',
                  value: statistics.administrators,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Invitations récentes',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (dashboard.recentInvitations.isEmpty)
          const Card(
            elevation: 0,
            child: ListTile(
              key: ValueKey('empty-recent-invitations'),
              leading: Icon(Icons.inbox_outlined),
              title: Text('Aucune invitation récente'),
              subtitle: Text('Les nouvelles invitations apparaîtront ici.'),
            ),
          )
        else
          ...dashboard.recentInvitations.map(
            (invitation) => Card(
              elevation: 0,
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.mail_outline)),
                title: Text(invitation.email),
                subtitle: Text(
                  '${_roleLabel(invitation.role)} · ${_statusLabel(invitation.status)}',
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'STUDENT':
        return 'Étudiant';
      case 'PROFESSOR':
        return 'Professeur';
      case 'UNIVERSITY_ADMIN':
        return 'Administrateur';
      default:
        return role;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'PENDING':
        return 'En attente';
      case 'ACCEPTED':
        return 'Acceptée';
      case 'EXPIRED':
        return 'Expirée';
      case 'REVOKED':
        return 'Révoquée';
      default:
        return status;
    }
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(
              '$value',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 21),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      ),
    ],
  );
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({this.error, this.onRetry});

  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isForbidden =
        error is ApiException && (error! as ApiException).statusCode == 403;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 100),
        Icon(
          isForbidden ? Icons.lock_outline : Icons.cloud_off_outlined,
          size: 48,
        ),
        const SizedBox(height: 16),
        Text(
          isForbidden
              ? 'Accès réservé à l’administration'
              : 'Dashboard indisponible',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          isForbidden
              ? 'Votre compte ne possède pas les droits administrateur.'
              : 'Vérifiez votre connexion puis réessayez.',
          textAlign: TextAlign.center,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 20),
          Center(
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ),
        ],
      ],
    );
  }
}
