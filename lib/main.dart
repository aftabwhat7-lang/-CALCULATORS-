import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stylish_calculator/calculator_provider.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show ImageFilter;

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CalculatorProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mycalculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> 
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();
    
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calculator = Provider.of<CalculatorProvider>(context);

    return Scaffold(
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF9A9E),
                  const Color(0xFFFAD0C4),
                  const Color(0xFFA18CD1),
                  const Color(0xFFFBC2EB),
                  const Color(0xFFFF9A9E),
                ],
                stops: [
                  0.0,
                  0.25,
                  0.5,
                  0.75,
                  1.0
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                transform: GradientRotation(_animation.value * 2 * 3.14159),
              ),
            ),
            child: child,
          );
        },
        child: Stack(
          children: [
            // Floating bubbles
            ...List.generate(15, (index) => _buildFloatingBubble(index)),
            
            // Main calculator UI
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: GlassContainer(
                  borderRadius: BorderRadius.circular(30),
                  blur: 10,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Theme toggle button
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: GestureDetector(
                            onTap: () => calculator.toggleTheme(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Icon(
                                  calculator.isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Display
                      CalculatorDisplay(
                        currentOperand: calculator.currentOperand,
                        previousOperand: calculator.previousOperand,
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Buttons
                      Expanded(
                        child: CalculatorButtons(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingBubble(int index) {
    final random = math.Random(index);
    final size = 20 + random.nextDouble() * 60;
    final duration = 15 + random.nextInt(15);
    final delay = random.nextInt(5);
    
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final progress = (_animationController.value + delay / 10.0) % 1.0;
        final top = -size + MediaQuery.of(context).size.height * (1 - progress);
        final left = random.nextDouble() * MediaQuery.of(context).size.width;
        
        return Positioned(
          top: top,
          left: left,
          child: Opacity(
            opacity: progress < 0.1 || progress > 0.9 ? 0 : 0.1 + 0.2 * math.sin(progress * 3.14159),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}

// Glass container for glassmorphism effect
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final BorderRadius? borderRadius;

  const GlassContainer({
    Key? key,
    required this.child,
    this.blur = 10,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: borderRadius ?? BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// Calculator display
class CalculatorDisplay extends StatelessWidget {
  final String currentOperand;
  final String previousOperand;

  const CalculatorDisplay({
    Key? key,
    required this.currentOperand,
    required this.previousOperand,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            inset: true,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            previousOperand,
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.normal,
              height: 1.2,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          Text(
            currentOperand,
            style: const TextStyle(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

// Calculator buttons grid
class CalculatorButtons extends StatelessWidget {
  const CalculatorButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final calculator = Provider.of<CalculatorProvider>(context);
    
    return GridView.count(
      crossAxisCount: 4,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      padding: const EdgeInsets.all(12),
      children: [
        // Row 1
        _buildButton('AC', () => calculator.clear(), isOperation: true, color: const Color(0xFFF44336)),
        _buildButton('DEL', () => calculator.delete(), isOperation: true, color: const Color(0xFFF44336)),
        _buildButton('%', () => calculator.selectOperation('%'), isOperation: true, color: const Color(0xFFFF9800)),
        _buildButton('÷', () => calculator.selectOperation('/'), isOperation: true, color: const Color(0xFFFF9800)),
        
        // Row 2
        _buildButton('7', () => calculator.appendNumber('7')),
        _buildButton('8', () => calculator.appendNumber('8')),
        _buildButton('9', () => calculator.appendNumber('9')),
        _buildButton('×', () => calculator.selectOperation('*'), isOperation: true, color: const Color(0xFFFF9800)),
        
        // Row 3
        _buildButton('4', () => calculator.appendNumber('4')),
        _buildButton('5', () => calculator.appendNumber('5')),
        _buildButton('6', () => calculator.appendNumber('6')),
        _buildButton('−', () => calculator.selectOperation('-'), isOperation: true, color: const Color(0xFFFF9800)),
        
        // Row 4
        _buildButton('1', () => calculator.appendNumber('1')),
        _buildButton('2', () => calculator.appendNumber('2')),
        _buildButton('3', () => calculator.appendNumber('3')),
        _buildButton('+', () => calculator.selectOperation('+'), isOperation: true, color: const Color(0xFFFF9800)),
        
        // Row 5
        _buildButton('0', () => calculator.appendNumber('0'), flex: 2),
        _buildButton('.', () => calculator.appendDecimal()),
        _buildButton('=', () => calculator.calculate(), isOperation: true, color: const Color(0xFF4CAF50), flex: 2),
      ],
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed, {bool isOperation = false, Color? color, int flex = 1}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          color: color?.withOpacity(0.3) ?? Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// Import required packages at the top
