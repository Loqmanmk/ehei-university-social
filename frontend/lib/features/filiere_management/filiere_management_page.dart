import 'package:flutter/material.dart';

import 'filiere_management.dart';
import 'filiere_management_repository.dart';

class FiliereManagementPage extends StatefulWidget {
  const FiliereManagementPage({required this.repository, super.key});

  final FiliereManagementRepository repository;

  @override
  State<FiliereManagementPage> createState() => _FiliereManagementPageState();
}

class _FiliereManagementPageState extends State<FiliereManagementPage> {
  late Future<List<FiliereSummary>> _filieresFuture;

  @override
  void initState() {
    super.initState();
    _filieresFuture = widget.repository.list();
  }

  Future<void> _reload() async {
    final future = widget.repository.list();
    setState(() {
      _filieresFuture = future;
    });
    await future;
  }

  Future<void> _openForm([FiliereSummary? filiere]) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _FiliereFormSheet(repository: widget.repository, filiere: filiere),
    );
    if (result != true || !mounted) return;
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          filiere == null ? 'Filière créée.' : 'Filière mise à jour.',
        ),
      ),
    );
  }

  Future<void> _toggleStatus(FiliereSummary filiere) async {
    final nextStatus = filiere.isActive ? 'INACTIVE' : 'ACTIVE';
    try {
      await widget.repository.update(id: filiere.id, status: nextStatus);
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            filiere.isActive ? 'Filière désactivée.' : 'Filière réactivée.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier le statut.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des filières')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle filière'),
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<FiliereSummary>>(
          future: _filieresFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _FiliereError(onRetry: _reload);
            }
            final filieres = snapshot.data ?? const <FiliereSummary>[];
            if (filieres.isEmpty) {
              return _EmptyFilieres(onCreate: _openForm);
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: filieres.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final filiere = filieres[index];
                return _FiliereCard(
                  filiere: filiere,
                  onEdit: () => _openForm(filiere),
                  onToggleStatus: () => _toggleStatus(filiere),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _FiliereCard extends StatelessWidget {
  const _FiliereCard({
    required this.filiere,
    required this.onEdit,
    required this.onToggleStatus,
  });

  final FiliereSummary filiere;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          child: Text(filiere.code.isEmpty ? '?' : filiere.code[0]),
        ),
        title: Text(
          filiere.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${filiere.code} · ${filiere.classCount} classes · ${filiere.studentCount} étudiants',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'status') onToggleStatus();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Modifier')),
            PopupMenuItem(
              value: 'status',
              child: Text(filiere.isActive ? 'Désactiver' : 'Réactiver'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiliereFormSheet extends StatefulWidget {
  const _FiliereFormSheet({required this.repository, this.filiere});

  final FiliereManagementRepository repository;
  final FiliereSummary? filiere;

  @override
  State<_FiliereFormSheet> createState() => _FiliereFormSheetState();
}

class _FiliereFormSheetState extends State<_FiliereFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.filiere?.name ?? '');
    _codeController = TextEditingController(text: widget.filiere?.code ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      if (widget.filiere == null) {
        await widget.repository.create(
          name: _nameController.text.trim(),
          code: _codeController.text.trim(),
        );
      } else {
        await widget.repository.update(
          id: widget.filiere!.id,
          name: _nameController.text.trim(),
          code: _codeController.text.trim(),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’enregistrer la filière.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
              widget.filiere == null
                  ? 'Nouvelle filière'
                  : 'Modifier la filière',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nom'),
              validator: (value) => (value?.trim().length ?? 0) < 2
                  ? 'Le nom doit contenir au moins 2 caractères.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Code'),
              validator: (value) => (value?.trim().length ?? 0) < 2
                  ? 'Le code doit contenir au moins 2 caractères.'
                  : null,
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Enregistrement…' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFilieres extends StatelessWidget {
  const _EmptyFilieres({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_tree_outlined, size: 52),
            const SizedBox(height: 12),
            const Text('Aucune filière pour le moment'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Créer une filière'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiliereError extends StatelessWidget {
  const _FiliereError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 48),
          const SizedBox(height: 12),
          const Text('Impossible de charger les filières.'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}
