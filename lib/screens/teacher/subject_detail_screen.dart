// ============================================
// FILE: screens/teacher/subject_detail_screen.dart
// ============================================
import 'package:classsix/screens/teacher/add_quiz_screen.dart';
import 'package:flutter/material.dart';
import '../../models/question_model.dart';
import '../../services/firestore_service.dart';
import 'package:classsix/models/subject_model.dart';
import 'package:classsix/models/quiz_model.dart';
import 'package:classsix/screens/teacher/add_question_screen.dart';
import 'edit_subject_screen.dart'; // Import the edit screen

class SubjectDetailScreen extends StatefulWidget {
  final SubjectModel subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late String subjectName;
  final FirestoreService _firestoreService =
      FirestoreService(); // Service instance

  @override
  void initState() {
    super.initState();
    subjectName = widget.subject.name;
  }

  // Method to handle subject deletion
  Future<void> _deleteSubject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mata Pelajaran?'),
        content: const Text(
            'Semua kuis dan soal di dalamnya akan terhapus secara permanen. Tindakan ini tidak dapat diurungkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestoreService.deleteSubject(widget.subject.id);
        if (!mounted) return;
        Navigator.pop(context); // Go back to the previous screen
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mata pelajaran berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus mata pelajaran: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Method to handle subject editing
  Future<void> _editSubject() async {
    final newName = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => EditSubjectScreen(subject: widget.subject),
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      setState(() {
        subjectName = newName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        title: Text(
          subjectName, // Use state variable here
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            tooltip: 'Edit Mata Pelajaran',
            onPressed: _editSubject, // Call edit method
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            tooltip: 'Hapus Mata Pelajaran',
            onPressed: _deleteSubject, // Call delete method
          ),
        ],
      ),
      body: StreamBuilder<List<QuizModel>>(
        stream: _firestoreService.getQuizzes(widget.subject.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final quizzes = snapshot.data ?? [];

          if (quizzes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.quiz_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada kuis',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tambahkan kuis baru untuk memulai.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    title: Text(quiz.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${quiz.totalQuestions} Soal • Dibuat: ${quiz.createdAt.day}/${quiz.createdAt.month}/${quiz.createdAt.year}'),
                    children: [
                      StreamBuilder<List<QuestionModel>>(
                        stream: _firestoreService.getQuestions(
                            widget.subject.id, quiz.id),
                        builder: (context, questionSnapshot) {
                          if (questionSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ));
                          }
                          if (!questionSnapshot.hasData ||
                              questionSnapshot.data!.isEmpty) {
                            return ListTile(
                              title: const Text('Belum ada soal.'),
                              trailing: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddQuestionScreen(
                                        subjectId: widget.subject.id,
                                        quizId: quiz.id,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Tambah Soal'),
                              ),
                            );
                          }

                          final questions = questionSnapshot.data!;
                          return Column(
                            children: [
                              ...questions.asMap().entries.map((entry) {
                                int qIndex = entry.key;
                                QuestionModel question = entry.value;
                                // Find the index of the first occurrence of the correct answer.
                                final correctIndex = question.options
                                    .indexOf(question.correctAnswer);
                                final correctLetter = correctIndex != -1
                                    ? String.fromCharCode(65 + correctIndex)
                                    : '?';

                                return Padding(
                                  padding: const EdgeInsets.only(
                                      left: 12, right: 12, bottom: 16),
                                  child: Card(
                                    elevation: 1,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side:
                                          BorderSide(color: Colors.grey[200]!),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CircleAvatar(
                                                child: Text('${qIndex + 1}'),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Text(
                                                  question.question,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.edit,
                                                    color: Colors.blue),
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          AddQuestionScreen(
                                                        subjectId:
                                                            widget.subject.id,
                                                        quizId: quiz.id,
                                                        question: question,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          // Display options
                                          ...List.generate(
                                              question.options.length,
                                              (optIndex) {
                                            final option =
                                                question.options[optIndex];
                                            // Only highlight if the index matches the first found correct answer.
                                            final isCorrect =
                                                optIndex == correctIndex;
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 2.0),
                                              child: Row(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 14,
                                                    backgroundColor: isCorrect
                                                        ? Colors.green
                                                        : Colors.grey[200],
                                                    child: Text(
                                                      String.fromCharCode(65 +
                                                          optIndex), // A, B, C, D
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: isCorrect
                                                            ? Colors.white
                                                            : Colors.black,
                                                        fontWeight: isCorrect
                                                            ? FontWeight.bold
                                                            : FontWeight.normal,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(child: Text(option)),
                                                ],
                                              ),
                                            );
                                          }),
                                          const SizedBox(height: 8),
                                          const Divider(),
                                          const SizedBox(height: 4),
                                          Text.rich(
                                            TextSpan(
                                              text: 'Jawaban Benar: ',
                                              style: TextStyle(
                                                  color: Colors.grey[600]),
                                              children: [
                                                TextSpan(
                                                  text:
                                                      '$correctLetter. ${question.correctAnswer}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.green,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              // Button to add a new question to this quiz
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize:
                                        const Size(double.infinity, 40),
                                  ),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Tambah Soal ke Kuis Ini'),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddQuestionScreen(
                                          subjectId: widget.subject.id,
                                          quizId: quiz.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            ],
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to AddQuizScreen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddQuizScreen(subjectId: widget.subject.id),
            ),
          );
        },
        backgroundColor: Colors.blue,
        tooltip: 'Tambah Kuis Baru',
        icon: const Icon(Icons.add),
        label: const Text("Kuis Baru"),
      ),
    );
  }
}
