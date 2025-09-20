import 'dart:async';
import 'package:flutter/material.dart';
import '../models/question.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;

  const QuizScreen({super.key, required this.questions});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  late List<Question> _questions;
  final PageController _pageController = PageController();

  late Timer _timer;
  int _remainingSeconds = 20 * 60; // 20 phút
  bool _isQuestionListVisible = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.questions;
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _finishQuiz(auto: true);
      }
    });
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  void _selectAnswer(int index) {
    setState(() => _selectedAnswers[_currentIndex] = index);
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
    }
  }

  void _prevQuestion() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
    }
  }

  void _finishQuiz({bool auto = false}) async {
    if (!auto) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: const Text("Xác nhận",
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text("Bạn có chắc muốn kết thúc bài thi không?",
              style: TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Hủy",
                  style:
                      TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15))),
              child: const Text("Kết thúc",
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    _timer.cancel();

    int correctCount = 0;
    bool hasMandatoryWrong = false;

    for (int i = 0; i < _questions.length; i++) {
      final selectedIndex = _selectedAnswers[i];
      final isCorrect = selectedIndex != null &&
          String.fromCharCode(65 + selectedIndex) == _questions[i].ansright;

      if (isCorrect) {
        correctCount++;
      }

      if (_questions[i].mandatory && !isCorrect) {
        hasMandatoryWrong = true;
      }
    }

    bool isPassed = !hasMandatoryWrong && correctCount >= 26;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          questions: _questions,
          answers: _selectedAnswers
              .map((key, value) => MapEntry(key, String.fromCharCode(65 + value))),
          isPassed: isPassed,
          correctCount: correctCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text(
          "Bài thi sát hạch B2",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF78C0A8), // Xanh mint đậm
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isQuestionListVisible = !_isQuestionListVisible;
              });
            },
            icon: Icon(
              _isQuestionListVisible ? Icons.visibility_off : Icons.visibility,
              color: Colors.white,
            ),
            tooltip: _isQuestionListVisible
                ? 'Ẩn danh sách câu hỏi'
                : 'Hiện danh sách câu hỏi',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTimeAndProgress(),
              const SizedBox(height: 16),
              Visibility(
                visible: _isQuestionListVisible,
                child: _buildQuestionListIndicator(),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _questions.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final question = _questions[index];
                    return _buildQuestionCard(question, index);
                  },
                ),
              ),
              _buildNavigationButtons(),
              _buildFinishButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeAndProgress() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer, color: Color(0xFFFFAD60), size: 24), // Cam san hô
              const SizedBox(width: 8),
              Text(
                "Thời gian: ${_formatTime(_remainingSeconds)}",
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFAD60)), // Cam san hô
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Đã làm: ${_selectedAnswers.length}/${_questions.length}',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF78C0A8), // Xanh mint
                fontSize: 16),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_selectedAnswers.length) / _questions.length,
            backgroundColor: Colors.grey.shade200,
            color: const Color(0xFF78C0A8), // Xanh mint
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionListIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8, // Tăng lên 8 cột để ô nhỏ hơn
          crossAxisSpacing: 6, // Giảm khoảng cách ngang
          mainAxisSpacing: 6, // Giảm khoảng cách dọc
          childAspectRatio: 0.8, // Giảm tỷ lệ để ô hẹp hơn một chút
        ),
        itemCount: _questions.length,
        itemBuilder: (context, index) {
          bool isCurrent = index == _currentIndex;
          bool isAnswered = _selectedAnswers.containsKey(index);

          return InkWell(
            onTap: () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeIn,
              );
            },
            borderRadius: BorderRadius.circular(50),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent
                    ? const Color(0xFF78C0A8) // Xanh mint đậm khi đang chọn
                    : isAnswered
                        ? const Color(0xFFC8E6C9) // Xanh mint nhạt khi đã trả lời
                        : Colors.grey.shade200,
                border: Border.all(
                  color: isCurrent
                      ? const Color(0xFF78C0A8)
                      : (isAnswered ? const Color(0xFF78C0A8) : Colors.grey.shade400),
                  width: isCurrent ? 3 : 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCurrent
                        ? Colors.white
                        : (isAnswered ? const Color(0xFF78C0A8) : Colors.blueGrey),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestionCard(Question question, int index) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Câu ${index + 1}/${_questions.length}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF78C0A8), // Xanh mint
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    question.content,
                    style: const TextStyle(fontSize: 18, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          if (question.image != null && question.image!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(question.image!,
                      fit: BoxFit.contain, height: 200),
                ),
              ),
            ),
          const SizedBox(height: 20),
          ..._buildAnswerOptions(question, index),
        ],
      ),
    );
  }

  List<Widget> _buildAnswerOptions(Question question, int questionIndex) {
    final answers = [question.ansa, question.ansb, question.ansc, question.ansd];
    final List<Widget> answerWidgets = [];

    for (int i = 0; i < answers.length; i++) {
      if (answers[i] != null && answers[i]!.isNotEmpty) {
        final isSelected = _selectedAnswers[questionIndex] == i;
        answerWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => _selectAnswer(i),
              borderRadius: BorderRadius.circular(15),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFDD9B5) : Colors.white, // Cam nhạt khi chọn
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFFFAD60) : Colors.grey.shade300, // Cam đậm hơn
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFFAD60).withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    Text(
                      "${String.fromCharCode(65 + i)}.",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isSelected ? const Color(0xFFFFAD60) : Colors.black, // Cam đậm
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        answers[i]!,
                        style: const TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }
    return answerWidgets;
  }

  Widget _buildNavigationButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_currentIndex > 0)
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF78C0A8), // Xanh mint đậm
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  elevation: 5,
                ),
                onPressed: _prevQuestion,
                icon: const Icon(Icons.arrow_back),
                label: const Text("Câu Trước",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          if (_currentIndex > 0 && _currentIndex < _questions.length - 1)
            const SizedBox(width: 16),
          if (_currentIndex < _questions.length - 1)
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF78C0A8), // Xanh mint đậm
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  elevation: 5,
                ),
                onPressed: _nextQuestion,
                icon: const Icon(Icons.arrow_forward),
                label: const Text("Câu Tiếp",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                iconAlignment: IconAlignment.end,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFinishButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent, // Màu đỏ nổi bật
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          elevation: 8,
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: () => _finishQuiz(),
        icon: const Icon(Icons.check_circle_outline, size: 18),
        label: const Text(
          "HOÀN THÀNH BÀI THI",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}