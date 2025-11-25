// FILE: screens/teacher/subject_detail_screen.dart
// ============================================
import 'package:flutter/material.dart';
import '../../models/question_model.dart';
import '../../services/firestore_service.dart';
import 'package:classsix/models/subject_model.dart';
import 'package:classsix/models/quiz_model.dart';
import 'package:classsix/screens/teacher/add_question_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  final SubjectModel subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late String subjectName;

  @override
  void initState() {
    super.initState();
    subjectName = widget.subject.name;
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3), // Biru standar Material
        elevation: 0,
        title: Text(
          subjectName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Mata Pelajaran',
            onPressed: () async {
              final nameController = TextEditingController(text: subjectName);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Edit Nama Mata Pelajaran'),
                  content: TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Mata Pelajaran',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
              );
              if (confirm == true && nameController.text.trim().isNotEmpty) {
                await firestoreService.updateSubject(
                  widget.subject.id,
                  nameController.text.trim(),
                );
                setState(() {
                  subjectName = nameController.text.trim();
                });
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Nama mata pelajaran berhasil diubah'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Hapus Mata Pelajaran',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Mata Pelajaran'),
                  content:
                      const Text('Yakin ingin menghapus mata pelajaran ini?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await firestoreService.deleteSubject(widget.subject.id);
                // ignore: use_build_context_synchronously
                Navigator.pop(context);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Mata pelajaran berhasil dihapus'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<QuizModel>>(
        stream: firestoreService.getQuizzes(widget.subject.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final quizzes = snapshot.data!;
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return ExpansionTile(
                title: Text(quiz.title),
                subtitle: Text(
                  '${quiz.totalQuestions} soal • ${quiz.description}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'add_question') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddQuestionScreen(
                            subjectId: widget.subject.id,
                            quizId: quiz.id,
                          ),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'add_question',
                      child: Text('Tambah Soal'),
                    ),
                  ],
                ),
                children: [
                  StreamBuilder<List<QuestionModel>>(
                    stream: firestoreService.getQuestions(
                        widget.subject.id, quiz.id),
                    builder: (context, questionSnapshot) {
                      if (!questionSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final questions = questionSnapshot.data!;
                      if (questions.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Belum ada soal pada kuis ini.'),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: questions.length,
                        itemBuilder: (context, qIndex) {
                          final question = questions[qIndex];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.blueAccent,
                                    child: Text(
                                      '${qIndex + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          question.question,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        ...List.generate(
                                            question.options.length, (optIdx) {
                                          final abcd =
                                              String.fromCharCode(97 + optIdx);
                                          final isCorrect =
                                              question.options[optIdx] ==
                                                  question.correctAnswer;
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 2),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  isCorrect
                                                      ? Icons.check_circle
                                                      : Icons
                                                          .radio_button_unchecked,
                                                  color: isCorrect
                                                      ? Colors.green
                                                      : Colors.grey,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '${abcd.toUpperCase()}. ${question.options[optIdx]}',
                                                  style: TextStyle(
                                                    color: isCorrect
                                                        ? Colors.green
                                                        : Colors.black87,
                                                    fontWeight: isCorrect
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Jawaban benar: ${question.correctAnswer}',
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.orange),
                                    tooltip: 'Edit Soal',
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddQuestionScreen(
                                            subjectId: widget.subject.id,
                                            quizId: quiz.id,
                                            question: question,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
