import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// The user's daily goal. Stored here so it is remembered between visits.
int dailyGoal = 2000;

// One food category: name, calories per 100 g, and grams eaten.
class SummaryItem {
  final String name;
  final int caloriesPer100g;
  final int grams;

  const SummaryItem(this.name, this.caloriesPer100g, this.grams);

  double get total => caloriesPer100g * grams / 100;
}

class NutritionSummaryPage extends StatefulWidget {
  final List<SummaryItem> items;

  const NutritionSummaryPage({super.key, required this.items});

  @override
  State<NutritionSummaryPage> createState() => _NutritionSummaryPageState();
}

class _NutritionSummaryPageState extends State<NutritionSummaryPage> {
  late final TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    _goalController = TextEditingController(text: dailyGoal.toString());
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final consumed = items.fold<double>(0, (sum, item) => sum + item.total);
    final remaining = dailyGoal - consumed;
    final progress =
    (consumed / dailyGoal).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition Summary'),
        backgroundColor: Colors.deepOrange,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Goal input card
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _goalController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Your daily calorie goal',
                  suffixText: 'cal',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                    BorderSide(color: Colors.deepOrange, width: 2),
                  ),
                ),
                onChanged: (value) {
                  final goal = int.tryParse(value);
                  if (goal != null && goal > 0) {
                    setState(() => dailyGoal = goal);
                  }
                },
              ),
            ),
          ),

          // Totals card
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _infoRow('Total consumed', '${consumed.round()} cal',
                      Colors.deepOrange),
                  _infoRow('Daily goal', '$dailyGoal cal', Colors.black87),
                  _infoRow(
                    remaining >= 0 ? 'Remaining' : 'Over goal by',
                    '${remaining.abs().round()} cal',
                    remaining >= 0 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    color: Colors.deepOrange,
                    backgroundColor: Colors.deepOrange.shade50,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          const Text(
            'Breakdown by category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          // One card per food category
          ...items.map((item) {
            final share = consumed == 0 ? 0.0 : item.total / consumed;
            return Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.name,
                            style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${item.total.round()} cal'),
                      ],
                    ),
                    Text(
                      '${item.grams} g x ${item.caloriesPer100g} cal per 100 g  '
                          '(${(share * 100).round()}%)',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: share,
                      color: Colors.deepOrange,
                      backgroundColor: Colors.deepOrange.shade50,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}