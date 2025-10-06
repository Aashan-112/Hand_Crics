import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HandSelector extends StatelessWidget {
  final Function(int) onSelect;
  final int? selectedNumber;
  final bool isEnabled;

  const HandSelector({
    super.key,
    required this.onSelect,
    this.selectedNumber,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    print('HandSelector: build() called - selectedNumber=$selectedNumber, isEnabled=$isEnabled');
    
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          const Text(
            'Choose Your Number (0-5)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          
          // Simple number grid (original UI)
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.0,
            children: List.generate(6, (index) {
              final isSelected = selectedNumber == index;
              print('HandSelector: Creating button for index $index, isSelected=$isSelected, isEnabled=$isEnabled');
              
              return Container(
                height: 80,
                width: 80,
                child: ElevatedButton(
                  onPressed: isEnabled ? () {
                    print('*** HandSelector: BUTTON $index TAPPED! ***');
                    print('*** HandSelector: isEnabled = $isEnabled ***');
                    print('*** HandSelector: selectedNumber = $selectedNumber ***');
                    HapticFeedback.selectionClick();
                    print('*** HandSelector: About to call onSelect($index) ***');
                    try {
                      onSelect(index);
                      print('*** HandSelector: onSelect($index) called successfully ***');
                    } catch (e) {
                      print('*** HandSelector: Error calling onSelect: $e ***');
                      print('*** HandSelector: Stack trace: ${e.toString()} ***');
                    }
                  } : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected ? Colors.green : (isEnabled ? Colors.blue : Colors.grey),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: isSelected ? 6 : 2,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
