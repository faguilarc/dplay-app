import 'package:flutter/material.dart';

class NumberSelector extends StatelessWidget {
  final int maxNumber;
  final int digitCount;
  final List<String> selectedNumbers;
  final void Function(String) onNumberSelected;

  const NumberSelector({
    super.key,
    required this.maxNumber,
    required this.digitCount,
    required this.selectedNumbers,
    required this.onNumberSelected,
  });

  @override
  Widget build(BuildContext context) {
    final totalNumbers = maxNumber + 1;
    // Limitar el grid a un máximo razonable
    final displayMax = totalNumbers > 1000 ? 100 : totalNumbers;
    final crossCount = displayMax <= 100 ? 5 : 6;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossCount,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1.3,
      ),
      itemCount: displayMax,
      itemBuilder: (context, index) {
        final number = index.toString().padLeft(digitCount, '0');
        final isSelected = selectedNumbers.contains(number);

        return GestureDetector(
          onTap: () => onNumberSelected(number),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE94560)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFE94560)
                    : Colors.white.withOpacity(0.08),
              ),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: displayMax <= 100 ? 20 : 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  letterSpacing: displayMax <= 100 ? 2 : 1,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}