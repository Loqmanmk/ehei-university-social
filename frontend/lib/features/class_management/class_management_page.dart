import 'package:flutter/material.dart';

import 'class_management.dart';
import 'class_management_repository.dart';

class ClassManagementPage extends StatefulWidget {
  const ClassManagementPage({required this.repository, super.key});

  final ClassManagementRepository repository;

  @override
  State<ClassManagementPage> createState() => _ClassManagementPageState();
}

class _ClassManagementPageState extends State<ClassManagementPage> {
  late Future<List<ManagedClass>> _classesFuture;
  late Future<ClassManagementOptions> _optionsFuture;

  @override
  void initState() {
    super.initState();
    _classesFuture = widget.repository.list();
    _optionsFuture = widget.repository.options();
  }

  Future<void> _reload() async {
    final classes = widget.repository.list();
    setState(() {
      _classesFuture = classes;
      _optionsFuture = widget.repository.options();
    });
    await classes;
  }

  Future<void> _openForm({ManagedClass? managedClass}) async {
    final options = await _optionsFuture;
    if (!mounted) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ClassFormSheet(
        repository: widget.repository,
        options: options,
        managedClass: managedClass,
      ),
    );
    if (result != true || !mounted) return;
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          managedClass == null ? 'Classe créée.' : 'Classe mise à jour.',
        ),
      ),
    );
  }

  Future<void> _toggleStatus(ManagedClass managedClass) async {
    try {
      await widget.repository.update(
        id: managedClass.id,
        status: managedClass.isActive ? 'INACTIVE' : 'ACTIVE',
      );
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            managedClass.isActive ? 'Classe désactivée.' : 'Classe réactivée.',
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
      appBar: AppBar(title: const Text('Gestion des classes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle classe'),
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<ManagedClass>>(
          future: _classesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _ClassError(onRetry: _reload);
            }
            final classes = snapshot.data ?? const <ManagedClass>[];
            if (classes.isEmpty) {
              return _EmptyClasses(onCreate: () => _openForm());
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: classes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final managedClass = classes[index];
                return _ClassCard(
                  managedClass: managedClass,
                  onEdit: () => _openForm(managedClass: managedClass),
                  onToggleStatus: () => _toggleStatus(managedClass),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.managedClass,
    required this.onEdit,
    required this.onToggleStatus,
  });

  final ManagedClass managedClass;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(child: Text(managedClass.code[0])),
        title: Text(
          managedClass.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${managedClass.code} · ${managedClass.academicYear}\n'
          '${managedClass.filiereName} · ${managedClass.professorName}\n'
          '${managedClass.studentCount} étudiants',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'status') onToggleStatus();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Modifier')),
            PopupMenuItem(
              value: 'status',
              child: Text(managedClass.isActive ? 'Désactiver' : 'Réactiver'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassFormSheet extends StatefulWidget {
  const _ClassFormSheet({
    required this.repository,
    required this.options,
    this.managedClass,
  });

  final ClassManagementRepository repository;
  final ClassManagementOptions options;
  final ManagedClass? managedClass;

  @override
  State<_ClassFormSheet> createState() => _ClassFormSheetState();
}

class _ClassFormSheetState extends State<_ClassFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _academicYearController;
  final _formKey = GlobalKey<FormState>();
  String? _filiereId;
  String? _professorId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final managedClass = widget.managedClass;
    _nameController = TextEditingController(text: managedClass?.name ?? '');
    _codeController = TextEditingController(text: managedClass?.code ?? '');
    _academicYearController = TextEditingController(
      text: managedClass?.academicYear ?? '2025-2026',
    );
    _filiereId = managedClass?.filiereId;
    _professorId = managedClass?.professorAdminId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      if (widget.managedClass == null) {
        await widget.repository.create(
          name: _nameController.text.trim(),
          code: _codeController.text.trim(),
          academicYear: _academicYearController.text.trim(),
          filiereId: _filiereId!,
          professorAdminId: _professorId!,
        );
      } else {
        await widget.repository.update(
          id: widget.managedClass!.id,
          name: _nameController.text.trim(),
          code: _codeController.text.trim(),
          academicYear: _academicYearController.text.trim(),
          filiereId: _filiereId,
          professorAdminId: _professorId,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’enregistrer la classe.')),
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.managedClass == null
                    ? 'Nouvelle classe'
                    : 'Modifier la classe',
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _academicYearController,
                decoration: const InputDecoration(
                  labelText: 'Année académique',
                ),
                validator: (value) => (value?.trim().length ?? 0) < 4
                    ? 'Indiquez une année académique valide.'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _filiereId,
                decoration: const InputDecoration(labelText: 'Filière'),
                items: widget.options.filieres
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text('${item.name} (${item.code})'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _filiereId = value),
                validator: (value) =>
                    value == null ? 'Sélectionnez une filière.' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _professorId,
                decoration: const InputDecoration(
                  labelText: 'Professeur administrateur',
                ),
                items: widget.options.professors
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name.isEmpty ? item.email : item.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _professorId = value),
                validator: (value) =>
                    value == null ? 'Sélectionnez un professeur.' : null,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: Text(_isSaving ? 'Enregistrement…' : 'Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyClasses extends StatelessWidget {
  const _EmptyClasses({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.class_outlined, size: 52),
        const SizedBox(height: 12),
        const Text('Aucune classe pour le moment'),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add),
          label: const Text('Créer une classe'),
        ),
      ],
    ),
  );
}

class _ClassError extends StatelessWidget {
  const _ClassError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off_outlined, size: 48),
        const SizedBox(height: 12),
        const Text('Impossible de charger les classes.'),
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
