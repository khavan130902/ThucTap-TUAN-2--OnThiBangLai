import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/db_helper.dart';

class TheoryScreen extends StatefulWidget {
  const TheoryScreen({super.key});

  @override
  State<TheoryScreen> createState() => _TheoryScreenState();
}

class _TheoryScreenState extends State<TheoryScreen> {
  List<Question> _questions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTheoryQuestions();
  }

  Future<void> _loadTheoryQuestions() async {
    try {
      final rawQuestions = await DBHelper().getAllQuestions();
      setState(() {
        _questions = rawQuestions.map((map) => Question.fromMap(map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading theory questions: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải câu hỏi lý thuyết')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: _isLoading
          ? _buildLoadingScreen()
          : _questions.isEmpty
              ? _buildEmptyState()
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      title: const Text(
                        'Học lý thuyết',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      centerTitle: true,
                      backgroundColor: const Color(0xFF78C0A8), // Xanh mint đậm
                      iconTheme: const IconThemeData(color: Colors.white),
                      floating: true,
                      snap: true,
                      elevation: 4,
                      toolbarHeight: 80,
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final question = _questions[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: _buildQuestionExpansionTile(question, index),
                          );
                        },
                        childCount: _questions.length,
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildLoadingScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF78C0A8)), // Xanh mint đậm
          SizedBox(height: 20),
          Text('Đang tải câu hỏi...', style: TextStyle(fontSize: 16, color: Colors.blueGrey)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text('Không có câu hỏi nào để học.',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _loadTheoryQuestions,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF78C0A8), // Xanh mint đậm
              foregroundColor: Colors.white,
            ),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionExpansionTile(Question question, int index) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Câu ${index + 1}: ${question.content}',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            if (question.mandatory)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  '(Câu hỏi điểm liệt)',
                  style: TextStyle(
                      color: Color(0xFFFF6B6B), // Đỏ san hô
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500),
                ),
              ),
            if (question.image != null && question.image!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    question.image!,
                    height: 150,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
          ],
        ),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: _buildAnswerOptions(question),
      ),
    );
  }

  List<Widget> _buildAnswerOptions(Question question) {
    final answers = [question.ansa, question.ansb, question.ansc, question.ansd];
    final List<Widget> answerWidgets = [];

    for (int i = 0; i < answers.length; i++) {
      if (answers[i] != null && answers[i]!.isNotEmpty) {
        final isCorrect = String.fromCharCode(65 + i) == question.ansright;
        answerWidgets.add(
          _buildAnswer(answers[i]!, String.fromCharCode(65 + i), isCorrect),
        );
      }
    }
    return answerWidgets;
  }

  Widget _buildAnswer(String answer, String prefix, bool isCorrect) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFFE6F3F0) : Colors.transparent, 
        borderRadius: BorderRadius.circular(10),
        border: isCorrect
            ? Border.all(color: const Color(0xFF78C0A8), width: 1.5) 
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: isCorrect ? const Color(0xFF78C0A8) : Colors.blueGrey, 
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$prefix. $answer',
              style: TextStyle(
                fontSize: 15,
                fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                color: isCorrect ? const Color(0xFF4B8B67) : Colors.black87, // Xanh lá cây đậm
              ),
            ),
          ),
        ],
      ),
    );
  }
}