import 'package:flutter/material.dart';
import '../../models/subject_model.dart';
import '../../services/firestore_service.dart';

class EditSubjectScreen extends StatefulWidget {
  final SubjectModel subject;
  const EditSubjectScreen({super.key, required this.subject});

  @override
  State<EditSubjectScreen> createState() => _EditSubjectScreenState();
}

class _EditSubjectScreenState extends State<EditSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject.name);
  }

  Future<void> _editSubject() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final newName = _nameController.text.trim();
    await FirestoreService().updateSubject(widget.subject.id, newName);
    if (mounted) Navigator.pop(context, newName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Mata Pelajaran')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration:
                    const InputDecoration(labelText: 'Nama Mata Pelajaran'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Nama tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _editSubject,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
