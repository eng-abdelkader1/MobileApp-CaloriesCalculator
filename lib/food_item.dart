import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FoodItem extends StatefulWidget {
  final Map<String, dynamic> food;
  final Function onChanged;

  const FoodItem({super.key, required this.food, required this.onChanged});

  @override
  _FoodItemState createState() => _FoodItemState();
}

class _FoodItemState extends State<FoodItem> {
  late final TextEditingController _controller;

  String getItemCaloriesDisplay() {
    final cal = widget.food["cal"];
    return "$cal cal per 100 g";
  }

  String _gramsText() =>
      widget.food["grams"] == 0 ? '' : widget.food["grams"].toString();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _gramsText());
  }

  // Keeps the box in sync when Reset sets the grams back to 0
  @override
  void didUpdateWidget(FoodItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final typed = int.tryParse(_controller.text) ?? 0;
    if (typed != widget.food["grams"]) {
      _controller.text = _gramsText();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              widget.food["image"],
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
          ),
          title: Text(
            widget.food["name"],
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          subtitle: Text(getItemCaloriesDisplay()),
          trailing: SizedBox(
            width: 100,
            child: TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0',
                suffixText: 'g',
                isDense: true,
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.deepOrange, width: 2),
                ),
              ),
              onChanged: (value) {
                widget.food["grams"] = int.tryParse(value) ?? 0;
                widget.onChanged();
              },
            ),
          ),
        ),
      ),
    );
  }
}