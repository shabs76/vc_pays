import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:vcsl_pay/src/constants/screen_routes.dart';
import 'package:vcsl_pay/src/theme/light_theme.dart';

class StarterScreen extends ConsumerStatefulWidget {
  const StarterScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _StarterScreenState();
}

class _StarterScreenState extends ConsumerState<StarterScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.maxFinite,
        height: double.maxFinite,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0D1F0F),
              Color(0xFF1A3A1C),
              Color(0xFF0A2B0C),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Decorative background circles
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: WallsLightColors.wallsGreen.withAlpha(20),
                ),
              ),
            ),
            Positioned(
              bottom: 180,
              left: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: WallsLightColors.wallsOrage.withAlpha(15),
                ),
              ),
            ),
            // Main content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),
                    // Logo mark
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: WallsLightColors.wallsGreen.withAlpha(30),
                        border: Border.all(
                          color: WallsLightColors.wallsGreen.withAlpha(120),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Symbols.wallet_rounded,
                        size: 64,
                        color: WallsLightColors.wallsGreen,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // App name
                    const Text(
                      "VCSL Pay",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Fast. Secure. Reliable.",
                      style: TextStyle(
                        color: Colors.white.withAlpha(160),
                        fontSize: 15,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(flex: 3),
                    // Feature highlights
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _FeaturePill(
                          icon: Symbols.shield_rounded,
                          label: "Secure",
                        ),
                        _FeaturePill(
                          icon: Symbols.bolt_rounded,
                          label: "Instant",
                        ),
                        _FeaturePill(
                          icon: Symbols.receipt_long_rounded,
                          label: "Tracked",
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    // Get Started button
                    SizedBox(
                      width: size.width - 48,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).pushNamed(WallsScreenRoutes.login);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: WallsLightColors.wallsGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                          elevation: 0,
                        ),
                        child: const Text("Get Started"),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Powered by
                    Text(
                      "Powered by Ismila Technologies",
                      style: TextStyle(
                        color: Colors.white.withAlpha(80),
                        fontSize: 11,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 6,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(15),
          ),
          child: Icon(icon, size: 22, color: WallsLightColors.wallsGreen),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withAlpha(180),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
