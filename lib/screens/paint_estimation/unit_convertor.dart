import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class UnitConverterScreen extends StatefulWidget {
  @override
  _UnitConverterScreenState createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController inputController = TextEditingController();
  double convertedValue = 0.0;
  bool roundValues = false; // Toggle for floor & ceiling rounding
  List<String> conversionHistory = [];
  bool converted = false; // Tracks if conversion has been done

  final Map<String, double> conversionFactors = {
    "Square Feet": 1.0,
    "Square Meters": 10.764,
    "Square Centimeters": 0.0010764,
    "Square Inches": 0.00694444,
    "Square Yards": 9.0,
  };

  String fromUnit = "Square Feet";
  String toUnit = "Square Meters";

  void convert() {
    double inputValue = double.tryParse(inputController.text) ?? 0;
    double fromFactor = conversionFactors[fromUnit] ?? 1.0;
    double toFactor = conversionFactors[toUnit] ?? 1.0;

    if (inputValue <= 0) return; // Avoid adding empty or invalid values to history

    setState(() {
      double result = (inputValue * fromFactor) / toFactor;

      // Apply Floor or Ceiling function when toggle is ON
      if (roundValues) {
        convertedValue = (result % 2 == 0) ? result.floorToDouble() : result.ceilToDouble();
      } else {
        convertedValue = result;
      }

      // Add to history only if a valid conversion is made
      if (converted && !conversionHistory.contains("${inputValue.toStringAsFixed(2)} $fromUnit → ${convertedValue.toStringAsFixed(2)} $toUnit")) {
        if (conversionHistory.length >= 5) {
          conversionHistory.removeAt(0); // Keep only last 5 conversions
        }
        conversionHistory.add("${inputValue.toStringAsFixed(2)} $fromUnit → ${convertedValue.toStringAsFixed(2)} $toUnit");
        converted = false; // Reset flag to avoid repeated entries
      }
    });
  }

  void swapUnits() {
    setState(() {
      String temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
      convert();
    });
  }

  void clearFields() {
    setState(() {
      inputController.clear();
      convertedValue = 0.0;
    });
  }

  void copyToClipboard() {
    Clipboard.setData(ClipboardData(text: convertedValue.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Copied to clipboard!"), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Scaffold(

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10),
              // Input Field
              TextField(
                controller: inputController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Enter Value",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: IconButton(icon: Icon(Icons.clear), onPressed: clearFields),
                ),
                onTap: () {
                  converted = false; // Prevent auto-history updates
                },
              ),
              SizedBox(height: 20),

              // Dropdowns with Swap Button
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: fromUnit,
                      isExpanded: true,
                      dropdownColor: isDarkMode?AppTheme1.grey:Colors.white,
                      items: conversionFactors.keys.map((String unit) {
                        List<String> words = unit.split(" "); // Split text into words
                        String shortText = words.length > 1 ? words[1] : words[0]; // Show second word if available

                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(
                            shortText, // Display short version
                            style: TextStyle(fontSize: 16),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          fromUnit = value!;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: "From",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),

                  // Swap Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: IconButton(
                      icon: Icon(Icons.swap_horiz, size: 30, color: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue),
                      onPressed: swapUnits,
                    ),
                  ),

                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: toUnit,
                      isExpanded: true,
                      dropdownColor: isDarkMode?AppTheme1.grey:Colors.white,
                      items: conversionFactors.keys.map((String unit) {
                        List<String> words = unit.split(" "); // Split text into words
                        String shortText = words.length > 1 ? words[1] : words[0]; // Show second word if available

                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(
                            shortText, // Display short version
                            style: TextStyle(fontSize: 16),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          toUnit = value!;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: "To",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),

              // Converted Value Display
              GestureDetector(
                onLongPress: copyToClipboard, // Long press to copy
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme1.darkBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue, width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Converted Value",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color:isDarkMode?AppTheme1.white: Colors.black),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "${convertedValue.toStringAsFixed(2)} $toUnit",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color:isDarkMode?AppTheme1.orange: AppTheme1.darkBlue),
                      ),
                      SizedBox(height: 5),
                      Text("(Long press to copy)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Toggle for Rounding Values
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Round off"),
                  Switch(
                    value: roundValues,
                    activeColor: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue,
                    onChanged: (value) {
                      setState(() {
                        roundValues = value;
                        convert();
                      });
                    },
                  ),
                ],
              ),

              // Convert Button
              ElevatedButton.icon(
                onPressed: () {
                  converted = true;
                  convert();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: Icon(Icons.calculate, color: Colors.white),
                label: Text("Convert", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
              SizedBox(height: 20),

              // Conversion History
              if (conversionHistory.isNotEmpty) ...[
                Text("Conversion History", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                ...conversionHistory.reversed.map((history) {
                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      leading: Icon(Icons.history, color:isDarkMode?AppTheme1.orange: AppTheme1.darkBlue),
                      title: Text(history),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => conversionHistory.remove(history)),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
