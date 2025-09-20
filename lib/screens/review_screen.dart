import 'package:flutter/material.dart';
import '../models/question.dart';

class ReviewScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<int, String> answers;

  const ReviewScreen({
    super.key,
    required this.questions,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Xem lại bài làm",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF78C0A8), // Màu xanh mint đậm
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final question = questions[index];
          final selectedAnswer = answers[index];

          return _buildQuestionReviewCard(question, index, selectedAnswer);
        },
      ),
    );
  }

  Widget _buildQuestionReviewCard(Question question, int index, String? selectedAnswer) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Câu ${index + 1}/${questions.length}${question.mandatory ? " (Điểm Liệt)" : ""}",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: question.mandatory ? const Color(0xFFFF6B6B) : const Color(0xFF78C0A8),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              question.content,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            if (question.image != null && question.image!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      question.image!,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            ..._buildAnswerOptionsReview(question, selectedAnswer),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnswerOptionsReview(Question question, String? selectedAnswer) {
    final answers = [question.ansa, question.ansb, question.ansc, question.ansd];
    final List<Widget> answerWidgets = [];

    for (int i = 0; i < answers.length; i++) {
      if (answers[i] != null && answers[i]!.isNotEmpty) {
        final optionChar = String.fromCharCode(65 + i);
        final isSelected = selectedAnswer == optionChar;
        final isCorrect = optionChar == question.ansright;

        answerWidgets.add(
          _buildAnswerItem(
            answer: answers[i]!,
            prefix: optionChar,
            isSelected: isSelected,
            isCorrect: isCorrect,
          ),
        );
      }
    }
    return answerWidgets;
  }

  Widget _buildAnswerItem({
    required String answer,
    required String prefix,
    required bool isSelected,
    required bool isCorrect,
  }) {
    Color? iconColor;
    Color? textColor;
    IconData? icon;

    if (isSelected) {
      icon = isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined;
      iconColor = isCorrect ? const Color(0xFF78C0A8) : const Color(0xFFFF6B6B);
      textColor = isCorrect ? const Color(0xFF4B8B67) : const Color(0xFFD64545);
    } else if (isCorrect) {
      icon = Icons.check_circle_outline; // Sử dụng icon này để đồng bộ với kiểu viền
      iconColor = const Color(0xFF78C0A8);
      textColor = const Color(0xFF4B8B67);
    } else {
      icon = Icons.radio_button_unchecked;
      iconColor = Colors.grey.shade400;
      textColor = Colors.black87;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "$prefix. $answer",
              style: TextStyle(
                fontSize: 16,
                color: textColor,
                fontWeight: (isSelected || isCorrect) ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}