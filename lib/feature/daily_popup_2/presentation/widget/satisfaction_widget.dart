import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/feature/daily_popup_2/controller/mood_controller.dart';
import 'package:get/get.dart';

class SatisfactionDialog extends StatefulWidget {
  final String moodId;
  final CreateMoodController controller;
  const SatisfactionDialog({
    super.key,
    required this.moodId,
    required this.controller,
  });

  @override
  State<SatisfactionDialog> createState() => _SatisfactionDialogState();
}

class _SatisfactionDialogState extends State<SatisfactionDialog> {
  String selectedOption = "Very good";
  bool isSubmitting = false;

  final List<Map<String, dynamic>> options = [
    {"label": "Very good", "icon": Icons.signal_cellular_alt},
    {"label": "Good", "icon": Icons.signal_cellular_alt_2_bar},
    {"label": "Not so good", "icon": Icons.signal_cellular_alt_1_bar},
    {"label": "Not good at all", "icon": Icons.signal_cellular_null},
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xfff5f0ff),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Center(
        child: Text(
          "Satisfaction Level",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((item) {
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: selectedOption == item["label"]
                  ? Colors.white
                  : Colors.transparent,
            ),
            child: ListTile(
              leading: Icon(item["icon"], color: Colors.deepPurple),
              title: Text(item["label"]),
              trailing: Radio<String>(
                value: item["label"],
                groupValue: selectedOption,
                onChanged: (val) {
                  setState(() {
                    selectedOption = val!;
                  });
                },
                activeColor: Colors.deepPurple,
              ),
              onTap: () {
                setState(() {
                  selectedOption = item["label"];
                });
              },
            ),
          );
        }).toList(),
      ),
      actions: [
        Center(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: isSubmitting
                ? null
                : () async {
                    setState(() => isSubmitting = true);

                    print(widget.moodId);
                    final ok = await widget.controller.satisfactionLevel(
                      widget.moodId,
                      satisfaction: selectedOption,
                    );
                    setState(() => isSubmitting = false);
                    if (!mounted) return;
                    if (ok) {
                      Navigator.pop(context, selectedOption);
                    } else {
                      Get.snackbar(
                        'Failed',
                        'Could not submit satisfaction. Please try again.',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  },
            child: isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Text(
                    "Submit",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
          ),
        ),
      ],
    );
  }
}

// Example usage removed: SatisfactionDialog now requires moodId and controller.
