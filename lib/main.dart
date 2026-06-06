import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Autor: Yahiris Encarnación Encarnación
// Matrícula: 24-1045
// Carrera: Ingeniería en TIC, UNIBE

void main() {
  runApp(const EcommerceDiscountApp());
}

class EcommerceDiscountApp extends StatelessWidget {
  const EcommerceDiscountApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de porcentaje',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09120C), // Very dark rich green
        textTheme: GoogleFonts.outfitTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      home: const DiscountScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==========================================
// 1. LÓGICA DE NEGOCIO Y MANEJO DE EXCEPCIONES
// ==========================================

class DiscountException implements Exception {
  final String message;
  DiscountException(this.message);
  @override
  String toString() => message;
}

class DiscountLogic {
  double calculateFinalPrice(String priceText, String discountText) {
    if (priceText.isEmpty || discountText.isEmpty) {
      throw DiscountException('Por favor, completa ambos campos.');
    }
    final double? price = double.tryParse(priceText);
    final double? discount = double.tryParse(discountText);
    if (price == null || discount == null) {
      throw DiscountException('Los valores ingresados no son válidos.');
    }
    if (price <= 0) {
      throw DiscountException('El precio original debe ser mayor a 0.');
    }
    if (discount < 0 || discount > 100) {
      throw DiscountException('El descuento debe estar entre 0% y 100%.');
    }
    return price - (price * (discount / 100));
  }
}

// ==========================================
// 2. INTERFAZ DE USUARIO PREMIUM
// ==========================================

class DiscountScreen extends StatefulWidget {
  const DiscountScreen({Key? key}) : super(key: key);

  @override
  State<DiscountScreen> createState() => _DiscountScreenState();
}

class _DiscountScreenState extends State<DiscountScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final DiscountLogic _logic = DiscountLogic();
  
  String? _resultMessage;
  bool _isError = false;
  late AnimationController _appearController;
  late Animation<double> _appearAnimation;

  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _appearAnimation = CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeOutExpo,
    );
    _appearController.forward();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    setState(() {
      try {
        double finalPrice = _logic.calculateFinalPrice(
          _priceController.text, 
          _discountController.text,
        );
        _resultMessage = '\$${finalPrice.toStringAsFixed(2)}';
        _isError = false;
      } on DiscountException catch (e) {
        _resultMessage = e.toString();
        _isError = true;
      } catch (e) {
        _resultMessage = 'Ha ocurrido un error inesperado.';
        _isError = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The background mesh effect
      body: Stack(
        children: [
          // Background ambient lights
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2E4F36).withOpacity(0.6),
                boxShadow: const [
                  BoxShadow(color: Color(0xFF2E4F36), blurRadius: 100, spreadRadius: 100)
                ]
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD4AF37).withOpacity(0.15),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFD4AF37).withOpacity(0.3), blurRadius: 150, spreadRadius: 150)
                ]
              ),
            ),
          ),
          
          // Glassmorphism Blur Layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Main Content
          Center(
            child: SingleChildScrollView(
              child: ScaleTransition(
                scale: _appearAnimation,
                child: FadeTransition(
                  opacity: _appearAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 450),
                      padding: const EdgeInsets.all(40.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Elegant Icon
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFD4AF37).withOpacity(0.2),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: const Color(0xFFD4AF37).withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.diamond_outlined, 
                              size: 40, 
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                          const SizedBox(height: 32),
                          
                          // Elegant Title
                          Text(
                            'Calculadora de porcentaje',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Calcule el precio final con elegancia',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.6),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 48),
                          
                          // Inputs
                          _buildPremiumInput(
                            controller: _priceController,
                            label: 'Precio Original',
                            icon: Icons.attach_money_rounded,
                          ),
                          const SizedBox(height: 24),
                          
                          _buildPremiumInput(
                            controller: _discountController,
                            label: 'Descuento (%)',
                            icon: Icons.percent_rounded,
                          ),
                          const SizedBox(height: 48),
                          
                          // Glowing Button
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFD4AF37).withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _calculate,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ).copyWith(
                                elevation: ButtonStyleButton.allOrNull(0),
                              ),
                              child: Ink(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD700), Color(0xFFD4AF37), Color(0xFFAA8222)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Container(
                                  alignment: Alignment.center,
                                  constraints: const BoxConstraints(minHeight: 60),
                                  child: Text(
                                    'CALCULAR',
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF09120C), // Dark green text on gold
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          
                          // Animated Result Area
                          AnimatedSize(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.fastOutSlowIn,
                            child: Container(
                              margin: EdgeInsets.only(top: _resultMessage != null ? 32 : 0),
                              padding: _resultMessage != null ? const EdgeInsets.all(24) : EdgeInsets.zero,
                              decoration: BoxDecoration(
                                color: _resultMessage == null 
                                    ? Colors.transparent 
                                    : (_isError ? Colors.redAccent.withOpacity(0.1) : Colors.white.withOpacity(0.05)),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _resultMessage == null 
                                      ? Colors.transparent 
                                      : (_isError ? Colors.redAccent.withOpacity(0.3) : const Color(0xFFD4AF37).withOpacity(0.3)),
                                  width: 1,
                                ),
                              ),
                              child: _resultMessage == null
                                  ? const SizedBox.shrink()
                                  : Column(
                                      children: [
                                        Text(
                                          _isError ? 'Error' : 'Precio Final',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: _isError ? Colors.redAccent : Colors.white.withOpacity(0.5),
                                            letterSpacing: 1.5,
                                            fontWeight: FontWeight.w600,
                                            // textBaseline: TextBaseline.alphabetic,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _resultMessage!,
                                          textAlign: TextAlign.center,
                                          style: _isError 
                                            ? TextStyle(fontSize: 16, color: Colors.red[200]) 
                                            : GoogleFonts.playfairDisplay(
                                              fontSize: 36,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFFD4AF37),
                                            ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white, fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 15),
        floatingLabelStyle: const TextStyle(color: Color(0xFFD4AF37)),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.5)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.02),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFD4AF37), width: 2),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _appearController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    super.dispose();
  }
}
