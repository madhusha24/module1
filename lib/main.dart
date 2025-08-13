import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

void main() => runApp(DragDropDemo());

class DragDropDemo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI for Kids - Smart Sort',
      debugShowCheckedModeBanner: false,
      home: DragDropPage(),
    );
  }
}

class DragDropPage extends StatefulWidget {
  @override
  _DragDropPageState createState() => _DragDropPageState();
}

class _DragDropPageState extends State<DragDropPage> with SingleTickerProviderStateMixin {
  final List<String> smartItems = ['alexa.png', 'bulb.png', 'tab.png', 'fridge.png'];
  final List<String> allItems = ['alexa.png', 'bulb.png', 'tab.png', 'fridge.png', 'broom.png', 'clock.png'];

  List<String> smartBasketItems = [];
  List<String> nonSmartBasketItems = [];

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  void checkAllSortedCorrectly() {
    int wrongCount = 0;
    bool allSorted = (smartBasketItems.length + nonSmartBasketItems.length) == allItems.length;
    bool smartCorrect = smartBasketItems.every((item) => smartItems.contains(item));
    bool nonSmartCorrect = nonSmartBasketItems.every((item) => !smartItems.contains(item));

    if (allSorted && smartCorrect && nonSmartCorrect) {
      _confettiController.play();
      Future.delayed(Duration(seconds: 2), () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SuccessPage(),
          ),
        );
      });
    } else {
      wrongCount += smartBasketItems.where((item) => !smartItems.contains(item)).length;
      wrongCount += nonSmartBasketItems.where((item) => smartItems.contains(item)).length;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Oops!"),
          content: Text("$wrongCount items are placed incorrectly."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  smartBasketItems.clear();
                  nonSmartBasketItems.clear();
                });
              },
              child: Text("Try Again"),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool allPlaced = (smartBasketItems.length + nonSmartBasketItems.length) == allItems.length;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset('assets/room_bg.png', fit: BoxFit.cover),
          ),

          // Items
          if (!smartBasketItems.contains('fridge.png') && !nonSmartBasketItems.contains('fridge.png'))
            Positioned(
              left: -100,
              top: 80,
              child: draggableImage('fridge.png', 500),
            ),
          if (!smartBasketItems.contains('bulb.png') && !nonSmartBasketItems.contains('bulb.png'))
            Positioned(
              left: 110,
              top: 65,
              child: draggableImage('bulb.png', 100),
            ),
          if (!smartBasketItems.contains('alexa.png') && !nonSmartBasketItems.contains('alexa.png'))
            Positioned(
              left: 170,
              top: 450,
              child: draggableImage('alexa.png', 100),
            ),
          if (!smartBasketItems.contains('tab.png') && !nonSmartBasketItems.contains('tab.png'))
            Positioned(
              left: 270,
              top: 450,
              child: draggableImage('tab.png', 150),
            ),
          if (!smartBasketItems.contains('broom.png') && !nonSmartBasketItems.contains('broom.png'))
            Positioned(
              left: 200,
              top: 100,
              child: draggableImage('broom.png', 300),
            ),
          if (!smartBasketItems.contains('clock.png') && !nonSmartBasketItems.contains('clock.png'))
            Positioned(
              left: 200,
              top: 70,
              child: draggableImage('clock.png', 150),
            ),

          // Smart Basket
          Positioned(
            bottom: 30,
            left: 30,
            child: buildDropZone(
              label: '🧠 Smart',
              acceptedList: smartBasketItems,
              onAccept: (item) {
                setState(() {
                  smartBasketItems.add(item);
                });
              },
            ),
          ),

          // Non-Smart Basket
          Positioned(
            bottom: 30,
            right: 30,
            child: buildDropZone(
              label: '❌ Not Smart',
              acceptedList: nonSmartBasketItems,
              onAccept: (item) {
                setState(() {
                  nonSmartBasketItems.add(item);
                });
              },
            ),
          ),

          // Instruction Text
          Positioned(
            top: 30,
            left: 20,
            right: 20,
            child: Center(
              child: Text(
                "Drag items to Smart or Not Smart baskets!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 3, color: Colors.black)],
                ),
              ),
            ),
          ),

          // Submit Button - only visible when all items placed
          if (allPlaced)
            Positioned(
              bottom: 10,
              left: MediaQuery.of(context).size.width / 2 - 60,
              child: ElevatedButton(
                onPressed: checkAllSortedCorrectly,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade50,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: Text("Submit", style: TextStyle(fontSize: 18)),
              ),
            ),

          // Confetti Celebration
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              emissionFrequency: 0.05,
              numberOfParticles: 30,
              shouldLoop: false,
              maxBlastForce: 10,
              minBlastForce: 5,
              gravity: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  // Drop Basket Widget with label on top of the image
  Widget buildDropZone({
    required String label,
    required List<String> acceptedList,
    required Function(String) onAccept,
  }) {
    Color labelColor = label.contains('Smart') ? Colors.orange.shade50 : Colors.redAccent;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Basket image with drop logic
        Container(
          height: 200,
          width: 150,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/basket.png'),
              fit: BoxFit.contain,
            ),
          ),
          child: DragTarget<String>(
            onAccept: onAccept,
            builder: (context, accepted, rejected) {
              return Padding(
                padding: const EdgeInsets.only(top: 60.0),
                child: ListView(
                  shrinkWrap: true,
                  children: acceptedList.map((item) => Image.asset('assets/$item', height: 40)).toList(),
                ),
              );
            },
          ),
        ),

        // Animated bubbly label text
        Positioned(
          top: 110,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1.0, end: 1.15),
            duration: Duration(seconds: 1),
            curve: Curves.easeInOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: child,
              );
            },
            onEnd: () {
              // trigger bounce effect again
              setState(() {});
            },
            child: Text(
              label,
              style: GoogleFonts.bubblegumSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: labelColor,
                shadows: [Shadow(blurRadius: 3, color: Colors.black, offset: Offset(1, 1))],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Draggable Items
  Widget draggableImage(String assetName, double height) {
    return Draggable<String>(
      data: assetName,
      feedback: Image.asset('assets/$assetName', height: height),
      childWhenDragging: SizedBox.shrink(),
      child: Image.asset('assets/$assetName', height: height),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
}

// Success Page
class SuccessPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[100],
      body: Center(
        child: Text(
          "🎉 Great job! All items sorted correctly!",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
