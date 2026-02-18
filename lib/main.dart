import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  static const int _maxStat = 100;
  static const int _minStat = 0;

  final TextEditingController _nameController = TextEditingController();

  String _petName = 'Your Pet';
  int _happinessLevel = 50;
  int _hungerLevel = 50;

  int _energyLevel = 70;
  String _selectedActivity = 'Run';
  final List<String> _activities = <String>['Run', 'Sleep', 'Train', 'Relax'];

  DateTime? _highHappinessStart;
  bool _hasWon = false;
  bool _hasLost = false;

  Timer? _hungerTimer;
  Timer? _winTimer;

  @override
  void initState() {
    super.initState();
    _nameController.text = _petName;
    _startTimers();
    _updateWinTracking();
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _startTimers() {
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted || _hasWon || _hasLost) return;
      setState(() {
        _hungerLevel = (_hungerLevel + 5).clamp(_minStat, _maxStat);
        if (_hungerLevel > 90) {
          _happinessLevel = (_happinessLevel - 5).clamp(_minStat, _maxStat);
        }
        _updateWinTracking();
      });
      _checkLossCondition();
    });

    _winTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _hasWon || _hasLost) return;
      _checkWinCondition();
    });
  }

  void _setPetName() {
    final String typedName = _nameController.text.trim();
    if (typedName.isEmpty) return;

    setState(() {
      _petName = typedName;
    });
  }

  void _playWithPet() {
    if (_hasWon || _hasLost) return;

    setState(() {
      _happinessLevel = (_happinessLevel + 10).clamp(_minStat, _maxStat);
      _hungerLevel = (_hungerLevel + 8).clamp(_minStat, _maxStat);
      _energyLevel = (_energyLevel - 10).clamp(_minStat, _maxStat);
      _updateWinTracking();
    });

    _checkLossCondition();
  }

  void _feedPet() {
    if (_hasWon || _hasLost) return;

    setState(() {
      _hungerLevel = (_hungerLevel - 15).clamp(_minStat, _maxStat);
      if (_hungerLevel < 30) {
        _happinessLevel = (_happinessLevel + 8).clamp(_minStat, _maxStat);
      } else {
        _happinessLevel = (_happinessLevel + 3).clamp(_minStat, _maxStat);
      }
      _energyLevel = (_energyLevel + 4).clamp(_minStat, _maxStat);
      _updateWinTracking();
    });

    _checkLossCondition();
  }

  void _doSelectedActivity() {
    if (_hasWon || _hasLost) return;

    setState(() {
      switch (_selectedActivity) {
        case 'Run':
          _happinessLevel = (_happinessLevel + 12).clamp(_minStat, _maxStat);
          _energyLevel = (_energyLevel - 18).clamp(_minStat, _maxStat);
          _hungerLevel = (_hungerLevel + 10).clamp(_minStat, _maxStat);
          break;
        case 'Sleep':
          _energyLevel = (_energyLevel + 22).clamp(_minStat, _maxStat);
          _happinessLevel = (_happinessLevel + 4).clamp(_minStat, _maxStat);
          _hungerLevel = (_hungerLevel + 7).clamp(_minStat, _maxStat);
          break;
        case 'Train':
          _happinessLevel = (_happinessLevel + 8).clamp(_minStat, _maxStat);
          _energyLevel = (_energyLevel - 14).clamp(_minStat, _maxStat);
          _hungerLevel = (_hungerLevel + 9).clamp(_minStat, _maxStat);
          break;
        case 'Relax':
          _happinessLevel = (_happinessLevel + 6).clamp(_minStat, _maxStat);
          _energyLevel = (_energyLevel + 8).clamp(_minStat, _maxStat);
          _hungerLevel = (_hungerLevel + 3).clamp(_minStat, _maxStat);
          break;
      }
      _updateWinTracking();
    });

    _checkLossCondition();
  }

  void _updateWinTracking() {
    if (_happinessLevel > 80) {
      _highHappinessStart ??= DateTime.now();
    } else {
      _highHappinessStart = null;
    }
  }

  void _checkWinCondition() {
    if (_highHappinessStart == null || _hasWon || _hasLost) return;

    final Duration elapsed = DateTime.now().difference(_highHappinessStart!);
    if (elapsed >= const Duration(minutes: 3)) {
      _hasWon = true;
      _hungerTimer?.cancel();
      _winTimer?.cancel();
      _showResultDialog(
        title: 'You Win!',
        message: '$_petName stayed very happy for 3 minutes. Great job!',
      );
    }
  }

  void _checkLossCondition() {
    if (_hasWon || _hasLost) return;

    if (_hungerLevel >= 100 && _happinessLevel <= 10) {
      _hasLost = true;
      _hungerTimer?.cancel();
      _winTimer?.cancel();
      _showResultDialog(
        title: 'Game Over',
        message: '$_petName is too hungry and too unhappy.',
      );
    }
  }

  void _showResultDialog({required String title, required String message}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    });
  }

  Color _moodColor(int happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green;
    }
    if (happinessLevel >= 30) {
      return Colors.yellow;
    }
    return Colors.red;
  }

  String _moodLabel() {
    if (_happinessLevel > 70) return 'Happy 😊';
    if (_happinessLevel >= 30) return 'Neutral 😐';
    return 'Unhappy 😟';
  }

  String _timeToWinText() {
    if (_highHappinessStart == null) {
      return 'Keep happiness above 80 to start win timer.';
    }

    final Duration elapsed = DateTime.now().difference(_highHappinessStart!);
    final int leftSeconds = (180 - elapsed.inSeconds).clamp(0, 180);
    final int minutes = leftSeconds ~/ 60;
    final int seconds = leftSeconds % 60;
    return 'Win timer: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Pet'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Enter pet name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _setPetName,
              child: const Text('Set Pet Name'),
            ),
            const SizedBox(height: 16),
            Text(
              'Name: $_petName',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Center(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(_happinessLevel),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/cat.png',
                  height: 180,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Mood: ${_moodLabel()}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Happiness Level: $_happinessLevel'),
                    Text('Hunger Level: $_hungerLevel'),
                    Text('Energy Level: $_energyLevel'),
                    const SizedBox(height: 8),
                    const Text('Energy Bar'),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: _energyLevel / 100,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _timeToWinText(),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _playWithPet,
              child: const Text('Play with Your Pet'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _feedPet,
              child: const Text('Feed Your Pet'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedActivity,
              decoration: const InputDecoration(
                labelText: 'Choose activity',
                border: OutlineInputBorder(),
              ),
              items: _activities
                  .map(
                    (String activity) => DropdownMenuItem<String>(
                      value: activity,
                      child: Text(activity),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value == null) return;
                setState(() {
                  _selectedActivity = value;
                });
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _doSelectedActivity,
              child: const Text('Do Activity'),
            ),
            const SizedBox(height: 12),
            if (_hasWon)
              const Text(
                'Status: You won! 🎉',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            if (_hasLost)
              const Text(
                'Status: Game Over 💀',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}