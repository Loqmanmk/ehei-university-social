import 'package:flutter/material.dart';

import 'user_management.dart';
import 'user_management_repository.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({required this.repository, super.key});

  final UserManagementRepository repository;

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  late Future<List<ManagedUser>> _usersFuture;
  final _searchController = TextEditingController();
  String? _role;
  String? _status;

  @override
  void initState() {
    super.initState();
    _usersFuture = _loadUsers();
  }

  Future<List<ManagedUser>> _loadUsers() {
    return widget.repository.list(
      query: _searchController.text.trim(),
      role: _role,
      status: _status,
    );
  }

  void _applyFilters() {
    setState(() => _usersFuture = _loadUsers());
  }

  Future<void> _updateStatus(ManagedUser user) async {
    final nextStatus = user.status == 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE';
    try {
      await widget.repository.updateStatus(id: user.id, status: nextStatus);
      if (!mounted) return;
      setState(() => _usersFuture = _loadUsers());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextStatus == 'ACTIVE' ? 'Compte réactivé.' : 'Compte suspendu.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier le compte.')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des utilisateurs')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _applyFilters(),
              decoration: InputDecoration(
                labelText: 'Rechercher un utilisateur',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _applyFilters,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _role,
                    decoration: const InputDecoration(labelText: 'Rôle'),
                    items: const [
                      DropdownMenuItem(
                        value: 'STUDENT',
                        child: Text('Étudiants'),
                      ),
                      DropdownMenuItem(
                        value: 'PROFESSOR',
                        child: Text('Professeurs'),
                      ),
                      DropdownMenuItem(
                        value: 'UNIVERSITY_ADMIN',
                        child: Text('Administrateurs'),
                      ),
                    ],
                    onChanged: (value) {
                      _role = value;
                      _applyFilters();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Statut'),
                    items: const [
                      DropdownMenuItem(value: 'ACTIVE', child: Text('Actifs')),
                      DropdownMenuItem(
                        value: 'SUSPENDED',
                        child: Text('Suspendus'),
                      ),
                      DropdownMenuItem(
                        value: 'DEACTIVATED',
                        child: Text('Désactivés'),
                      ),
                      DropdownMenuItem(
                        value: 'INVITED',
                        child: Text('Invités'),
                      ),
                    ],
                    onChanged: (value) {
                      _status = value;
                      _applyFilters();
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async =>
                  setState(() => _usersFuture = _loadUsers()),
              child: FutureBuilder<List<ManagedUser>>(
                future: _usersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _UserError(onRetry: _applyFilters);
                  }
                  final users = snapshot.data ?? const <ManagedUser>[];
                  if (users.isEmpty) return const _EmptyUsers();
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: users.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return _UserCard(
                        user: user,
                        onUpdateStatus: user.status == 'INVITED'
                            ? null
                            : () => _updateStatus(user),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.onUpdateStatus});

  final ManagedUser user;
  final VoidCallback? onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(child: Text(user.displayName[0].toUpperCase())),
        title: Text(
          user.displayName,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${user.email}\n${_roleLabel(user.role)} · ${_statusLabel(user.status)}\n'
          '${user.enrollmentCount} inscriptions · ${user.classAdminCount} classes administrées',
        ),
        isThreeLine: true,
        trailing: onUpdateStatus == null
            ? null
            : PopupMenuButton<String>(
                onSelected: (_) => onUpdateStatus!(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'status',
                    child: Text(
                      user.status == 'ACTIVE' ? 'Suspendre' : 'Réactiver',
                    ),
                  ),
                ],
              ),
      ),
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
      case 'ACTIVE':
        return 'Actif';
      case 'SUSPENDED':
        return 'Suspendu';
      case 'DEACTIVATED':
        return 'Désactivé';
      case 'INVITED':
        return 'Invité';
      default:
        return status;
    }
  }
}

class _EmptyUsers extends StatelessWidget {
  const _EmptyUsers();

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Aucun utilisateur trouvé.'));
}

class _UserError extends StatelessWidget {
  const _UserError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh),
      label: const Text('Réessayer'),
    ),
  );
}
