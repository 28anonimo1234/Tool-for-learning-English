import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LearnWithMusic(),
    );
  }
}

class LearnWithMusic extends StatefulWidget {
  const LearnWithMusic({super.key});

  @override
  State<LearnWithMusic> createState() => _LearnWithMusicState();
}

class _LearnWithMusicState extends State<LearnWithMusic> {
  final player = AudioPlayer();
  int currentBlank = 0;
  bool waitingAnswer = false;

  final blanks = [
    {
      "timestamp": 5.0,
      "answer": "alive",
      "options": ["alive", "sound", "make"]
    },
    {
      "timestamp": 10.0,
      "answer": "heart",
      "options": ["mind", "heart", "soul"]
    }
  ];

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    await player.setUrl(
      "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
    );

    player.positionStream.listen((pos) {
      if (currentBlank < blanks.length) {
        final b = blanks[currentBlank];
        if (pos.inSeconds >= b["timestamp"] && !waitingAnswer) {
          setState(() {
            waitingAnswer = true;
          });
          player.pause();
        }
      }
    });
  }

  Future<void> checkAnswer(String option) async {
    final b = blanks[currentBlank];
    if (option == b["answer"]) {
      setState(() {
        currentBlank++;
        waitingAnswer = false;
      });
      player.play();
    } else {
      await player.seek(Duration(
        seconds: (b["timestamp"] as double).toInt() - 2,
      ));
      setState(() {
        waitingAnswer = false;
      });
      player.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Aprenda com música")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          StreamBuilder<Duration>(
            stream: player.positionStream,
            builder: (_, snapshot) {
              return Text(
                "Tempo: ${snapshot.data?.inSeconds ?? 0}s",
                style: const TextStyle(fontSize: 18),
              );
            },
          ),
          const SizedBox(height: 20),
          if (currentBlank >= blanks.length)
            const Text("Parabéns! Você completou.", style: TextStyle(fontSize: 20))
          else if (waitingAnswer)
            Column(
              children: [
                const Text("Complete a lacuna:", style: TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: (blanks[currentBlank]["options"] as List<String>)
                      .map(
                        (opt) => ElevatedButton(
                          onPressed: () => checkAnswer(opt),
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                )
              ],
            )
          else
            ElevatedButton(
              onPressed: () => player.play(),
              child: const Text("Tocar música"),
            )
        ],
      ),
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }
}
