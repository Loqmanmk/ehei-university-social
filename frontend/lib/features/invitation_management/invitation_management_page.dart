import 'package:flutter/material.dart';

import 'invitation_management.dart';
import 'invitation_management_repository.dart';

class InvitationManagementPage extends StatefulWidget {
  const InvitationManagementPage({required this.repository, super.key});

  final InvitationManagementRepository repository;

  @override
  State<InvitationManagementPage> createState() =>
      _InvitationManagementPageState();
}

class _InvitationManagementPageState extends State<InvitationManagementPage> {
  late Future<List<AdministrativeInvitation>> _invitationsFuture;

  @override
  void initState() {
    super.initState();
    _invitationsFuture = widget.repository.list();
  }

  Future<void> _reload() async {
    final future = widget.repository.list();
    setState(() {
      _invitationsFuture = future;
    });
    await future;
  }

  Future<void> _openCreate() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _InvitationForm(repository: widget.repository),
    );
    if (result != true || !mounted) return;
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Invitation créée.')));
  }

  Future<void> _revoke(AdministrativeInvitation invitation) async {
    try {
      await widget.repository.revoke(invitation.id);
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Invitation révoquée.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de révoquer l’invitation.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invitations administratives')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('create-invitation'),
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle invitation'),
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<AdministrativeInvitation>>(
          future: _invitationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: FilledButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              );
            }
            final invitations =
                snapshot.data ?? const <AdministrativeInvitation>[];
            if (invitations.isEmpty) {
              return const Center(child: Text('Aucune invitation.'));
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: invitations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final invitation = invitations[index];
                return Card(
                  elevation: 0,
                  child: ListTile(
                    key: ValueKey('invitation-${invitation.id}'),
                    leading: const CircleAvatar(
                      child: Icon(Icons.mail_outline),
                    ),
                    title: Text(
                      invitation.email,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${_roleLabel(invitation.role)} · ${_statusLabel(invitation.status)}',
                    ),
                    trailing: invitation.status == 'PENDING'
                        ? IconButton(
                            onPressed: () => _revoke(invitation),
                            icon: const Icon(Icons.cancel_outlined),
                            tooltip: 'Révoquer',
                          )
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _roleLabel(String role) => role == 'STUDENT'
      ? 'Étudiant'
      : role == 'PROFESSOR'
      ? 'Professeur'
      : role;
  String _statusLabel(String status) => status == 'PENDING'
      ? 'En attente'
      : status == 'ACCEPTED'
      ? 'Acceptée'
      : status == 'REVOKED'
      ? 'Révoquée'
      : status;
}

class _InvitationForm extends StatefulWidget {
  const _InvitationForm({required this.repository});
  final InvitationManagementRepository repository;

  @override
  State<_InvitationForm> createState() => _InvitationFormState();
}

class _InvitationFormState extends State<_InvitationForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String _role = 'STUDENT';
  bool _saving = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.repository.create(
        email: _emailController.text.trim(),
        role: _role,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de créer l’invitation.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: 20,
      right: 20,
      top: 20,
      bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Nouvelle invitation',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Adresse e-mail'),
            validator: (value) => value != null && value.contains('@')
                ? null
                : 'Adresse e-mail invalide.',
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Rôle'),
            items: const [
              DropdownMenuItem(value: 'STUDENT', child: Text('Étudiant')),
              DropdownMenuItem(value: 'PROFESSOR', child: Text('Professeur')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _role = value);
            },
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: const ValueKey('submit-invitation'),
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Envoi…' : 'Envoyer l’invitation'),
          ),
        ],
      ),
    ),
  );
}
