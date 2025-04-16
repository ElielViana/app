import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame> {
  static const int rows = 20;
  static const int columns = 20;
  static const Duration tickRate = Duration(milliseconds: 200);

  final Random _random = Random();
  late Timer _timer;

  List<Point<int>> _snake = [const Point(10, 10)];
  Point<int> _food = const Point(5, 5);
  String _direction = 'up';
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _snake = [const Point(10, 10)];
    _direction = 'up';
    _generateFood();
    _gameOver = false;

    _timer = Timer.periodic(tickRate, (_) => _moveSnake());
  }

  void _endGame() {
    _timer.cancel();
    setState(() {
      _gameOver = true;
    });
  }

  void _generateFood() {
    _food = Point(
      _random.nextInt(columns),
      _random.nextInt(rows),
    );
    while (_snake.contains(_food)) {
      _food = Point(
        _random.nextInt(columns),
        _random.nextInt(rows),
      );
    }
  }

  void _moveSnake() {
    final head = _snake.first;
    Point<int> newHead;

    switch (_direction) {
      case 'up':
        newHead = Point(head.x, head.y - 1);
        break;
      case 'down':
        newHead = Point(head.x, head.y + 1);
        break;
      case 'left':
        newHead = Point(head.x - 1, head.y);
        break;
      case 'right':
        newHead = Point(head.x + 1, head.y);
        break;
      default:
        return;
    }

    if (newHead.x < 0 ||
        newHead.x >= columns ||
        newHead.y < 0 ||
        newHead.y >= rows ||
        _snake.contains(newHead)) {
      _endGame();
      return;
    }

    setState(() {
      _snake.insert(0, newHead);
      if (newHead == _food) {
        _generateFood();
      } else {
        _snake.removeLast();
      }
    });
  }

  void _changeDirection(String newDirection) {
    if (_direction == 'up' && newDirection == 'down') return;
    if (_direction == 'down' && newDirection == 'up') return;
    if (_direction == 'left' && newDirection == 'right') return;
    if (_direction == 'right' && newDirection == 'left') return;

    setState(() {
      _direction = newDirection;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Widget _buildGrid() {
    List<Widget> rowsList = [];

    for (int y = 0; y < rows; y++) {
      List<Widget> rowChildren = [];
      for (int x = 0; x < columns; x++) {
        final point = Point(x, y);
        Color color;

        if (_snake.first == point) {
          color = Colors.green.shade900;
        } else if (_snake.contains(point)) {
          color = Colors.green;
        } else if (_food == point) {
          color = Colors.red;
        } else {
          color = Colors.grey.shade300;
        }

        rowChildren.add(Container(
          width: 16,
          height: 16,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ));
      }
      rowsList.add(Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: rowChildren,
      ));
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: rowsList,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('🐍 Snake Game'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          if (_gameOver)
            const Text(
              '💀 Game Over!',
              style: TextStyle(fontSize: 24, color: Colors.red),
            ),
          const SizedBox(height: 10),
          Expanded(child: _buildGrid()),
          if (_gameOver)
            ElevatedButton(
              onPressed: _startGame,
              child: const Text('Reiniciar'),
            ),
          const SizedBox(height: 20),
          _buildControls(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_drop_up, size: 36),
          onPressed: () => _changeDirection('up'),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_left, size: 36),
              onPressed: () => _changeDirection('left'),
            ),
            const SizedBox(width: 40),
            IconButton(
              icon: const Icon(Icons.arrow_right, size: 36),
              onPressed: () => _changeDirection('right'),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.arrow_drop_down, size: 36),
          onPressed: () => _changeDirection('down'),
        ),
      ],
    );
  }
}
