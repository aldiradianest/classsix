// ============================================
// FILE: screens/teacher/add_question_screen.dart
// ============================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/question_model.dart';

class AddQuestionScreen extends StatefulWidget {
  final String subjectId;
  final String quizId;
  final QuestionModel? question; // Tambahkan ini

  const AddQuestionScreen({
    super.key,
    required this.subjectId,
    required this.quizId,
    this.question,
  });

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionController;
  late TextEditingController _optionAController;
  late TextEditingController _optionBController;
  late TextEditingController _optionCController;
  late TextEditingController _optionDController;
  String _correctAnswer = 'A';
  bool _isLoading = false;

  // Untuk animasi
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _questionController =
        TextEditingController(text: widget.question?.question ?? '');
    _optionAController = TextEditingController(
      text: widget.question?.options.isNotEmpty == true
          ? widget.question!.options[0]
          : '',
    );

    _optionBController = TextEditingController(
      text: widget.question?.options.isNotEmpty == true
          ? widget.question!.options[1]
          : '',
    );
    _optionCController = TextEditingController(
      text: widget.question?.options.isNotEmpty == true
          ? widget.question!.options[2]
          : '',
    );
    _optionDController = TextEditingController(
      text: widget.question?.options.isNotEmpty == true
          ? widget.question!.options[3]
          : '',
    );
    // Tentukan jawaban benar (A/B/C/D) dari data
    if (widget.question?.options != null) {
      final idx =
          widget.question!.options.indexOf(widget.question!.correctAnswer);
      if (idx >= 0 && idx < 4) {
        _correctAnswer = ['A', 'B', 'C', 'D'][idx];
      }
    }

    // Inisialisasi animasi
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  Future<void> _addQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = FirestoreService();
    final user = authService.currentUser;

    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Error: Pengguna tidak terautentikasi. Silakan login kembali.'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      List<String> options = [
        _optionAController.text.trim(),
        _optionBController.text.trim(),
        _optionCController.text.trim(),
        _optionDController.text.trim(),
      ];

      String correctAnswer = options[_getCorrectIndex()];

      if (widget.question == null) {
        // Tambah soal baru
        await firestoreService.addQuestion(
          subjectId: widget.subjectId,
          quizId: widget.quizId,
          question: _questionController.text.trim(),
          options: options,
          correctAnswer: correctAnswer,
          teacherId: user.id,
        );
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Soal berhasil ditambahkan'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Edit soal
        await firestoreService.updateQuestion(
          subjectId: widget.subjectId,
          quizId: widget.quizId,
          questionId: widget.question!.id,
          question: _questionController.text.trim(),
          options: options,
          correctAnswer: correctAnswer,
        );
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Soal berhasil diupdate'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _getCorrectIndex() {
    return ['A', 'B', 'C', 'D'].indexOf(_correctAnswer);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.question == null ? 'Tambah Soal' : 'Edit Soal'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _addQuestion,
        label: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(widget.question == null ? 'Simpan Soal' : 'Update Soal'),
        icon: const Icon(Icons.save),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.fromLTRB(24, 24, 24, 100), // Added bottom padding
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pertanyaan
              TextFormField(
                controller: _questionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Pertanyaan',
                  hintText: 'Contoh: 2 + 3 = ?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Pertanyaan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Opsi Jawaban
              const Text(
                'Pilihan Jawaban',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Opsi A
              _buildOptionField(_optionAController, 'A'),
              const SizedBox(height: 12),

              // Opsi B
              _buildOptionField(_optionBController, 'B'),
              const SizedBox(height: 12),

              // Opsi C
              _buildOptionField(_optionCController, 'C'),
              const SizedBox(height: 12),

              // Opsi D
              _buildOptionField(_optionDController, 'D'),
              const SizedBox(height: 24),

              // Pilih Jawaban Benar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jawaban Benar:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['A', 'B', 'C', 'D'].map((option) {
                        final isCurrentlySelected = _correctAnswer == option;
                        return ScaleTransition(
                          scale: isCurrentlySelected
                              ? _scaleAnimation
                              : const AlwaysStoppedAnimation(1.0),
                          child: ChoiceChip(
                            label: Text(option),
                            selected: isCurrentlySelected,
                            onSelected: (isSelected) {
                              if (isSelected) {
                                setState(() => _correctAnswer = option);
                                // Jalankan animasi saat chip dipilih
                                _animationController.forward(from: 0.0);
                              }
                            },
                            selectedColor: Colors.green,
                            labelStyle: TextStyle(
                              color: isCurrentlySelected
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fungsi bantu untuk membangun TextFormField opsi
  Widget _buildOptionField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: 'Opsi $label',
        prefixIcon: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Text(label, style: const TextStyle(color: Colors.white)),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Opsi $label tidak boleh kosong';
        }
        return null;
      },
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    _optionAController.dispose();
    _optionBController.dispose();
    _optionCController.dispose();
    _optionDController.dispose();
    _animationController.dispose(); // Jangan lupa dispose controller
    super.dispose();
  }
}
