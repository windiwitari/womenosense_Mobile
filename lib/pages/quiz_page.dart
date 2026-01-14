import 'package:flutter/material.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _questionIndex = 0;
  int _score = 0;

  // Data Kuis
  final List<Map<String, Object>> _questions = [
    {
      'question': 'Apa langkah pertama yang paling penting dalam rutinitas skincare pagi?',
      'answers': [
        {'text': 'Eksfoliasi berat', 'score': 0},
        {'text': 'Mencuci muka (Cleansing)', 'score': 10},
        {'text': 'Memakai make-up tebal', 'score': 0},
        {'text': 'Langsung memakai bedak', 'score': 0},
      ],
    },
    {
      'question': 'Makanan apa yang baik untuk menjaga elastisitas kulit?',
      'answers': [
        {'text': 'Gorengan berminyak', 'score': 0},
        {'text': 'Minuman bersoda', 'score': 0},
        {'text': 'Buah bervitamin C & Kolagen', 'score': 10},
        {'text': 'Makanan sangat pedas', 'score': 0},
      ],
    },
    {
      'question': 'Berapa durasi tidur ideal untuk regenerasi kulit yang optimal?',
      'answers': [
        {'text': '3-4 Jam', 'score': 0},
        {'text': '7-9 Jam', 'score': 10},
        {'text': 'Lebih dari 12 jam', 'score': 0},
        {'text': 'Tidak perlu tidur', 'score': 0},
      ],
    },
  ];

  void _answerQuestion(int score) {
    setState(() {
      _score += score;
      _questionIndex++;
    });
  }

  void _resetQuiz() {
    setState(() {
      _questionIndex = 0;
      _score = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("KUIS KESEHATAN", 
          style: TextStyle(color: Color(0xFFC27676), fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFC27676)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _questionIndex < _questions.length
            ? _buildQuizInterface()
            : _buildResultInterface(),
      ),
    );
  }

  Widget _buildQuizInterface() {
    double progress = (_questionIndex + 1) / _questions.length;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFFFDEFEF),
            color: const Color(0xFFC27676),
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 30),
          Text(
            "Pertanyaan ${_questionIndex + 1}/${_questions.length}",
            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            _questions[_questionIndex]['question'] as String,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A4A4A)),
          ),
          const SizedBox(height: 40),
          // Pilihan Jawaban
          Expanded(
            child: ListView(
              children: (_questions[_questionIndex]['answers'] as List<Map<String, Object>>).map((answer) {
                return _buildAnswerOption(answer['text'] as String, () => _answerQuestion(answer['score'] as int));
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOption(String text, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF4A4A4A),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFFFDEFEF), width: 2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
            const Icon(Icons.chevron_right, color: Color(0xFFC27676)),
          ],
        ),
      ),
    );
  }

  Widget _buildResultInterface() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_outlined, size: 100, color: Color(0xFFC27676)),
            const SizedBox(height: 24),
            const Text("Luar Biasa!", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Kamu menyelesaikan kuis kesehatan hari ini.", 
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFDEFEF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Skor Kamu: ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  Text("$_score", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFC27676))),
                ],
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _resetQuiz,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC27676),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Coba Lagi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Kembali ke Beranda", style: TextStyle(color: Color(0xFFC27676))),
            )
          ],
        ),
      ),
    );
  }
}