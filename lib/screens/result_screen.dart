import 'package:flutter/material.dart';
import '../models/question.dart';
import 'review_screen.dart'; // Import màn hình xem lại bài làm

class ResultScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<int, String> answers;
  final bool isPassed;
  final int correctCount;

  const ResultScreen({
    super.key,
    required this.questions,
    required this.answers,
    required this.isPassed,
    required this.correctCount,
  });

  @override
  Widget build(BuildContext context) {
    final totalQuestions = questions.length;
    final score = correctCount;

    // Định nghĩa màu sắc dựa trên kết quả thi
    final Color primaryColor = isPassed ? const Color(0xFF78C0A8) : const Color(0xFFFF6B6B);
    final Color secondaryColor = isPassed ? const Color(0xFFC8E6C9) : const Color(0xFFFFAD60);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Kết quả",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(isPassed, primaryColor),
              const SizedBox(height: 30),
              _buildScoreSummary(totalQuestions, score, primaryColor),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.home, color: Colors.white),
                label: const Text(
                  'Quay về trang chính',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 8,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReviewScreen(
                        questions: questions,
                        answers: answers,
                      ),
                    ),
                  );
                },
                icon: Icon(Icons.list_alt, color: primaryColor),
                label: Text(
                  'Xem lại bài làm',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: primaryColor, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isPassed, Color primaryColor) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Icon(
              isPassed ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: primaryColor,
              size: 100,
            ),
            const SizedBox(height: 16),
            Text(
              isPassed ? 'CHÚC MỪNG!' : 'RẤT TIẾC!',
              style: TextStyle(
                color: primaryColor,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isPassed ? 'Bạn đã thi đạt!' : 'Bạn đã thi trượt.',
              style: TextStyle(
                color: primaryColor,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreSummary(int totalQuestions, int score, Color primaryColor) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildScoreItem('Tổng số câu hỏi', '$totalQuestions', Colors.black87),
            _buildScoreItem('Số câu trả lời đúng', '$score', primaryColor),
            _buildScoreItem('Tỷ lệ', '${((score / totalQuestions) * 100).toStringAsFixed(0)}%', primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreItem(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}