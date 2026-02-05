import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceGuideTimer extends StatefulWidget {
  const VoiceGuideTimer({super.key});

  @override
  State<VoiceGuideTimer> createState() => _VoiceGuideTimerState();
}

class _VoiceGuideTimerState extends State<VoiceGuideTimer> {
  final FlutterTts flutterTts = FlutterTts();
  Timer? _timer;
  int _secondsElapsed = 0;
  bool _isPlaying = false;
  bool _isLooping = false;
  
  // Fukiya Basic Motion Timings
  // 0s: Re (Bow)
  // 3s: Kamae (Posture)
  // 6s: Tsutsu o agete (Raise Tube)
  // 10s: Iki o haite (Exhale)
  // 15s: Iki o sutte (Inhale)
  // 18s: Fuku (Blow)
  // 20s: Zanshin (Follow through)
  // 25s: Re (Bow) -> End
  final Map<int, String> _guideTexts = {
    0: 'れい',
    3: 'かまえ',
    6: 'つつをあげて',
    10: 'いきをはいて',
    15: 'いきをすって',
    18: 'ふく',
    20: 'ざんしん',
    25: 'れい',
  };

  final Map<int, String> _displayTexts = {
    0: '礼',
    3: '構え',
    6: '筒を上げる',
    10: '息を吐く',
    15: '息を吸う',
    18: '吹く',
    20: '残身',
    25: '礼',
  };

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await flutterTts.setLanguage("ja-JP");
    await flutterTts.setSpeechRate(0.5); // Slow pace
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    flutterTts.stop();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isPlaying = true;
      _secondsElapsed = 0;
    });
    
    _processTick(); // 0s Start

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsElapsed++;
      });
      _processTick();

      if (_secondsElapsed >= 28) {
        // End of cycle (Buffer after 25s Re)
        if (_isLooping) {
           setState(() {
            _secondsElapsed = 0;
          });
          _processTick();
        } else {
          _stopTimer();
        }
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    flutterTts.stop();
    setState(() {
      _isPlaying = false;
      _secondsElapsed = 0;
    });
  }

  Future<void> _processTick() async {
    if (_guideTexts.containsKey(_secondsElapsed)) {
      await flutterTts.speak(_guideTexts[_secondsElapsed]!);
    }
  }

  String _getCurrentAction() {
    // Find the latest action that has passed
    final keys = _displayTexts.keys.toList()..sort();
    int currentKey = 0;
    for (final key in keys) {
      if (_secondsElapsed >= key) {
        currentKey = key;
      }
    }
    return _displayTexts[currentKey] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '基本動作ガイド',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Row(
                children: [
                   Text('ループ', style: TextStyle(
                      fontSize: 12, 
                      color: _isLooping ? Colors.indigo : Colors.grey
                    )),
                    Switch(
                      value: _isLooping,
                      onChanged: (val) {
                        setState(() {
                          _isLooping = val;
                        });
                      },
                    ),
                ],
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Timer Display
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${_secondsElapsed}s',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Current Action Display
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getCurrentAction(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                    ),
                    if (_isPlaying)
                      const Text(
                        '音声ガイド再生中...',
                        style: TextStyle(fontSize: 12, color: Colors.indigo),
                      ),
                  ],
                ),
              ),
              // Play/Stop Button
              IconButton.filled(
                onPressed: _isPlaying ? _stopTimer : _startTimer,
                icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                style: IconButton.styleFrom(
                  backgroundColor: _isPlaying ? Colors.red.shade100 : Colors.indigo,
                  foregroundColor: _isPlaying ? Colors.red : Colors.white,
                  iconSize: 32,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
