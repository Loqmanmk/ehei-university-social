import 'package:flutter/material.dart';

import 'university_management.dart';
import 'university_management_repository.dart';

class UniversityManagementPage extends StatefulWidget {
  const UniversityManagementPage({required this.repository, super.key});

  final UniversityManagementRepository repository;

  @override
  State<UniversityManagementPage> createState() =>
      _UniversityManagementPageState();
}

class _UniversityManagementPageState extends State<UniversityManagementPage> {
  late Future<UniversityProfile> _universityFuture;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isSaving = false;
  bool _hasLoadedName = false;

  @override
  void initState() {
    super.initState();
    _universityFuture = widget.repository.load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final university = await widget.repository.updateName(
        _nameController.text.trim(),
      );
      if (!mounted) return;
      _hasLoadedName = true;
      _nameController.text = university.name;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nom de l’université mis à jour.')),
      );
      setState(() => _universityFuture = Future.value(university));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer les modifications.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion de l’université')),
      body: FutureBuilder<UniversityProfile>(
        future: _universityFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _UniversityError(
              onRetry: () => setState(() {
                _universityFuture = widget.repository.load();
              }),
            );
          }
          final university = snapshot.data!;
          if (!_hasLoadedName) {
            _nameController.text = university.name;
            _hasLoadedName = true;
          }
          return _UniversityForm(
            formKey: _formKey,
            nameController: _nameController,
            university: university,
            isSaving: _isSaving,
            onSave: _save,
          );
        },
      ),
    );
  }
}

class _UniversityForm extends StatelessWidget {
  const _UniversityForm({
    required this.formKey,
    required this.nameController,
    required this.university,
    required this.isSaving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final UniversityProfile university;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  child: Text(
                    university.name.isEmpty
                        ? 'U'
                        : university.name[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Informations générales',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Nom de l’université',
              prefixIcon: Icon(Icons.school_outlined),
            ),
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.length < 2) {
                return 'Le nom doit contenir au moins 2 caractères.';
              }
              if (name.length > 120) {
                return 'Le nom ne peut pas dépasser 120 caractères.';
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: const Text('Statut'),
            subtitle: Text(_statusLabel(university.status)),
            trailing: const Chip(label: Text('Lecture seule')),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: isSaving ? null : onSave,
          icon: isSaving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: Text(isSaving ? 'Enregistrement…' : 'Enregistrer'),
        ),
      ],
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'ACTIVE':
        return 'Active';
      case 'INACTIVE':
        return 'Inactive';
      default:
        return status;
    }
  }
}

class _UniversityError extends StatelessWidget {
  const _UniversityError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger les informations de l’université.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
