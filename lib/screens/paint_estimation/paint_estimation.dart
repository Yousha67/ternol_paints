import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class PaintEstimatorScreen extends StatefulWidget {
  @override
  _PaintEstimatorScreenState createState() => _PaintEstimatorScreenState();
}

class _PaintEstimatorScreenState extends State<PaintEstimatorScreen> {
  final TextEditingController roomsController = TextEditingController();
  Map<int, TextEditingController> roomHeightControllers = {};
  Map<int, TextEditingController> roomWidthControllers = {};
  Map<int, String?> selectedPaintsByRoom = {};
  int coats = 2;

  List<Map<String, String>> paintTypes = [];
  Map<String, List<Map<String, dynamic>>> paintPrices = {};

  @override
  void initState() {
    super.initState();
    fetchPaintData();
  }

  void fetchPaintData() async {
    QuerySnapshot paintSnapshot = await FirebaseFirestore.instance.collection(
        'products').get();
    setState(() {
      paintTypes.clear();
      paintPrices.clear();

      for (var doc in paintSnapshot.docs) {
        if (doc['type'] == 'Paint') {
          String title = doc['title'] as String;
          String brand = doc['brand'] as String;
          String fullTitle = "$brand | $title";

          if (!paintTypes.any((paint) => paint['fullTitle'] == fullTitle)) {
            paintTypes.add(
                {'fullTitle': fullTitle, 'title': title, 'brand': brand});
          }

          List<dynamic> sizes = doc['sizes'];
          paintPrices[fullTitle] = sizes.map((s) =>
          {
            'size': s['size'],
            'price': s['price'],
            'numericSize': _parseSize(s['size'])
          }).where((s) => s['numericSize'] > 0).toList();
        }
      }
    });
  }

  double _parseSize(String size) {
    if (size.toLowerCase() == "gallon") return 3.64;
    if (size.toLowerCase() == "quater") return 0.25;
    return double.tryParse(size.replaceAll("L", "")) ?? 0;
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text(message),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("OK")
            )
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Scaffold(

      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 10,),
                TextField(
                  controller: roomsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: "Number of Rooms"),
                  onChanged: (value) {
                    setState(() {
                      selectedPaintsByRoom.clear();
                      roomHeightControllers.clear();
                      roomWidthControllers.clear();

                      int numRooms = int.tryParse(value) ?? 0;
                      for (int i = 1; i <= numRooms; i++) {
                        selectedPaintsByRoom[i] =
                        null; // Initialize room paint selection
                        roomHeightControllers[i] = TextEditingController();
                        roomWidthControllers[i] = TextEditingController();
                      }
                    });
                  },
                ),
                SizedBox(height: 10),
                ...selectedPaintsByRoom.keys.map((room) =>
                    Column(
                      children: [
                        Text("Room $room Dimensions"),
                        SizedBox(height: 10,),
                        TextField(
                          controller: roomHeightControllers[room],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: "Height (feet)"),
                        ),
                        SizedBox(height: 10,),
                        TextField(
                          controller: roomWidthControllers[room],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: "Width (feet)"),
                        ),
                        SizedBox(height: 10,),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0), // Add padding to field
                          child: SizedBox(
                            width: double.infinity,
                            child: DropdownButtonFormField<String>(
                              value: selectedPaintsByRoom[room],
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: Colors.grey), // ✅ Consistent icon
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                              ),
                              hint: Text("Select Paint for Room $room"),
                              dropdownColor: isDarkMode?AppTheme1.grey:Colors.white,
                              items: paintTypes.map((paint) {
                                return DropdownMenuItem<String>(
                                  value: paint['fullTitle'],

                                  child: Text(paint['fullTitle']!,
                                    overflow: TextOverflow.ellipsis,),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedPaintsByRoom[room] = value;
                                });
                              },
                              menuMaxHeight: 250, // Fix overflow by limiting dropdown height
                              borderRadius: BorderRadius.circular(12), // Smooth edges on dropdown list
                            ),
                          ),
                        ),

                        SizedBox(height: 10),
                      ],
                    )),
                SizedBox(height: 20,),
                ElevatedButton(
                  onPressed: calculatePaint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue
                  ),
                  child: Text("Calculate Budget"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void calculatePaint() {
    int numRooms = int.tryParse(roomsController.text) ?? 0;
    if (numRooms <= 0) {
      _showError("Please enter a valid number of rooms.");
      return;
    }

    // ✅ Validate all paint selections first
    for (var room in selectedPaintsByRoom.keys) {
      var paintType = selectedPaintsByRoom[room];
      if (paintType == null || !paintPrices.containsKey(paintType)) {
        _showError("Please select paint for all rooms.");
        return;
      }
    }

    double totalCost = 0;
    double totalArea = 0;
    List<Map<String, dynamic>> bucketBreakdown = [];

    for (var room in selectedPaintsByRoom.keys) {
      String paintType = selectedPaintsByRoom[room]!;

      double height = double.tryParse(roomHeightControllers[room]?.text ?? "0") ?? 0;
      double width = double.tryParse(roomWidthControllers[room]?.text ?? "0") ?? 0;
      double roomArea = height * width;

      if (roomArea <= 0) {
        _showError("Please enter valid dimensions for all rooms.");
        return;
      }

      totalArea += roomArea;

      // Paint calculation
      double paintNeeded = (roomArea / 72) * 3.64 * coats;
      List<Map<String, dynamic>> availableSizes = List.from(paintPrices[paintType]!);

      availableSizes.sort((a, b) => b['numericSize'].compareTo(a['numericSize']));

      double roomCost = 0;
      Map<String, int> bucketUsage = {};

      for (var sizeData in availableSizes) {
        double bucketSize = sizeData['numericSize'];
        double price = sizeData['price'];

        if (bucketSize > 0 && paintNeeded >= bucketSize) {
          int bucketsRequired = (paintNeeded / bucketSize).floor();
          paintNeeded -= bucketsRequired * bucketSize;

          if (bucketsRequired > 0) {
            double cost = bucketsRequired * price;
            roomCost += cost;
            totalCost += cost;

            bucketUsage[sizeData['size']] = (bucketUsage[sizeData['size']] ?? 0) + bucketsRequired;
          }
        }
      }

      // Remaining paint
      if (paintNeeded > 0) {
        var smallestBucket = availableSizes.last;

        double smallestBucketSize = smallestBucket['numericSize'].toDouble();
        double smallestBucketPrice = smallestBucket['price'].toDouble();

        int extraBuckets = (paintNeeded / smallestBucketSize).ceil();
        double extraCost = extraBuckets * smallestBucketPrice;

        roomCost += extraCost;
        totalCost += extraCost;

        bucketUsage[smallestBucket['size']] = (bucketUsage[smallestBucket['size']] ?? 0) + extraBuckets;
      }

      bucketBreakdown.add({
        'room': room,
        'roomArea': roomArea,
        'paintType': paintType,
        'buckets': bucketUsage,
        'totalCost': roomCost,
      });
    }

    showBillBottomSheet(context, bucketBreakdown, totalCost, totalArea, coats);
  }

  void showBillBottomSheet(BuildContext context, List<Map<String, dynamic>> bucketBreakdown, double totalCost, double totalArea, int coats) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      //backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.8,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Center(
                  child: Text(
                    "Paint Estimate Bill",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, ),
                  ),
                ),
                Divider(thickness: 1.5),
                SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Number of Coats:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("$coats", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blueGrey)),
                  ],
                ),
                SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Area to Paint:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("${totalArea.toStringAsFixed(2)} sqft", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blueGrey)),
                  ],
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: bucketBreakdown.length,
                    itemBuilder: (context, index) {
                      var bucket = bucketBreakdown[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                        margin: EdgeInsets.symmetric(vertical: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Room ${bucket['room']}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color:isDarkMode?AppTheme1.orange: AppTheme1.darkBlue)),
                              SizedBox(height: 5),
                              Text("  - Area: ${bucket['roomArea']} sqft"),
                              Text("  - Paint Type: ${bucket['paintType']}"),
                              Text("  - Buckets Used:"),
                              ...bucket['buckets'].entries.map((e) => Text("      • ${e.value} x ${e.key}")),
                              Text("  - Room Cost: PKR ${bucket['totalCost'].toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Divider(thickness: 1.5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Estimated Cost:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("PKR ${totalCost.toStringAsFixed(2)}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                  ],
                ),
                SizedBox(height: 15),
                Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue
                    ),
                    child: Text("Close"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}