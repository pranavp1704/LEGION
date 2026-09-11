import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const LegionApp());
}

// ============================================================
// LEGION APP
// ============================================================

class LegionApp extends StatelessWidget {
  const LegionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LEGION',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const StartInspectionPage(),
    );
  }
}

// ============================================================
// START INSPECTION PAGE
// ============================================================

class StartInspectionPage extends StatefulWidget {
  const StartInspectionPage({super.key});

  @override
  State<StartInspectionPage> createState() =>
      _StartInspectionPageState();
}

class _StartInspectionPageState
    extends State<StartInspectionPage> {
  final ImagePicker _picker = ImagePicker();

  XFile? wholeProductImage;

  final TextEditingController lotNameController =
      TextEditingController();

  String selectedCategory = 'Food / Grocery';

  bool categoryConfirmed = false;
  bool inspectionSaved = false;

  final List<String> categories = [
    'Food / Grocery',
    'Cosmetics',
    'Household Products',
    'Electronics',
    'Other',
  ];

  // ------------------------------------------------------------
  // LOAD SAVED INSPECTION
  // ------------------------------------------------------------

  Future<void> loadSavedInspection() async {
    final prefs = await SharedPreferences.getInstance();

    final saved =
        prefs.getBool('inspection_saved') ?? false;

    if (!saved) {
      return;
    }

    final savedLotName =
        prefs.getString('lot_name') ?? '';

    final savedCategory =
        prefs.getString('category') ??
            'Food / Grocery';

    final savedImagePath =
        prefs.getString(
      'whole_product_image_path',
    );

    if (!mounted) {
      return;
    }

    setState(() {
      inspectionSaved = true;

      lotNameController.text =
          savedLotName;

      selectedCategory =
          savedCategory;

      if (savedImagePath != null &&
          File(savedImagePath).existsSync()) {
        wholeProductImage =
            XFile(savedImagePath);
      }
    });
  }

  // ------------------------------------------------------------
  // INITIALIZE PAGE
  // ------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadSavedInspection();
  }

  // ------------------------------------------------------------
  // SAVE INSPECTION LOCALLY
  // ------------------------------------------------------------

  Future<void> saveInspectionLocally() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      'lot_name',
      lotNameController.text.trim(),
    );

    await prefs.setString(
      'category',
      selectedCategory,
    );

    await prefs.setBool(
      'inspection_saved',
      true,
    );

    if (mounted) {
      setState(() {
        inspectionSaved = true;
      });
    }
  }

  // ------------------------------------------------------------
  // SAVE WHOLE PRODUCT IMAGE LOCALLY
  // ------------------------------------------------------------

  Future<String> saveImageLocally(
      XFile image) async {
    final directory =
        await getApplicationDocumentsDirectory();

    final inspectionDirectory =
        Directory(
      '${directory.path}/inspections',
    );

    if (!await inspectionDirectory.exists()) {
      await inspectionDirectory.create(
        recursive: true,
      );
    }

    final fileName =
        'whole_product_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final savedPath =
        '${inspectionDirectory.path}/$fileName';

    await File(image.path).copy(
      savedPath,
    );

    return savedPath;
  }

  // ------------------------------------------------------------
  // IMAGE QUALITY / SHARPNESS CHECK
  // ------------------------------------------------------------

  bool isImageBlurry(img.Image image) {
    final small = img.copyResize(
      image,
      width: 512,
    );

    final gray =
        img.grayscale(small);

    final left =
        (gray.width * 0.10).round();

    final right =
        (gray.width * 0.90).round();

    final top =
        (gray.height * 0.10).round();

    final bottom =
        (gray.height * 0.90).round();

    double edgeStrength = 0;
    double edgeSquared = 0;
    int count = 0;

    for (
      int y = top + 1;
      y < bottom - 1;
      y++
    ) {
      for (
        int x = left + 1;
        x < right - 1;
        x++
      ) {
        final current =
            gray.getPixel(x, y)
                .r
                .toDouble();

        final rightPixel =
            gray.getPixel(
              x + 1,
              y,
            ).r.toDouble();

        final bottomPixel =
            gray.getPixel(
              x,
              y + 1,
            ).r.toDouble();

        final horizontal =
            (rightPixel - current)
                .abs();

        final vertical =
            (bottomPixel - current)
                .abs();

        final edge =
            horizontal + vertical;

        edgeStrength += edge;
        edgeSquared += edge * edge;
        count++;
      }
    }

    if (count == 0) {
      return true;
    }

    final meanEdge =
        edgeStrength / count;

    final variance =
        (edgeSquared / count) -
            (meanEdge * meanEdge);

    debugPrint(
      'QUALITY TEST: '
      'meanEdge=$meanEdge '
      'variance=$variance',
    );

    return meanEdge < 6 &&
        variance < 80;
  }

  // ------------------------------------------------------------
  // CAPTURE WHOLE PRODUCT PHOTO
  // ------------------------------------------------------------

  Future<void> captureWholeProduct() async {
    final image =
        await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    final bytes =
        await File(image.path)
            .readAsBytes();

    final decodedImage =
        img.decodeImage(bytes);

    if (decodedImage == null) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to read the photo. '
            'Please retake it.',
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // BASIC RESOLUTION CHECK
    // ----------------------------------------------------------

    if (decodedImage.width < 500 ||
        decodedImage.height < 500) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Photo quality is too low. '
            'Please retake the product photo.',
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // SHARPNESS CHECK
    // ----------------------------------------------------------

    if (isImageBlurry(decodedImage)) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Declaration area may not be clear enough. '
            'Please retake the product photo.',
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // ACCEPT PHOTO
    // ----------------------------------------------------------

    setState(() {
      wholeProductImage = image;
    });

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Photo captured. '
          'Ready for AI-assisted screening.',
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // CATEGORY CONFIRMATION
  // ------------------------------------------------------------

  void confirmCategory() {
    setState(() {
      categoryConfirmed = true;
    });
  }

  // ------------------------------------------------------------
  // DISPOSE CONTROLLER
  // ------------------------------------------------------------

  @override
  void dispose() {
    lotNameController.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LEGION',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Start Inspection',
              style: TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'AI-assisted packaged commodity inspection',
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            // --------------------------------------------------
            // SAVED INSPECTION STATUS
            // --------------------------------------------------

            if (inspectionSaved) ...[
              const SizedBox(height: 15),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 24,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Saved locally • '
                          'Waiting for sync',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 28),

            // --------------------------------------------------
            // 1. REGISTER LOT
            // --------------------------------------------------

            const Text(
              '1. Register Lot',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller:
                  lotNameController,
              decoration:
                  InputDecoration(
                labelText:
                    'Lot / Inspection Name',
                hintText:
                    'Example: Biscuit Inspection',
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // --------------------------------------------------
            // 2. WHOLE PRODUCT PHOTO
            // --------------------------------------------------

            const Text(
              '2. Whole Product Photo',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (wholeProductImage ==
                null)
              Container(
                height: 180,
                decoration:
                    BoxDecoration(
                  border:
                      Border.all(
                    color:
                        Colors.grey,
                    width: 1.5,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child:
                    const Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    children: [
                      Icon(
                        Icons
                            .photo_camera_outlined,
                        size: 50,
                      ),
                      SizedBox(
                        height: 8,
                      ),
                      Text(
                        'Mandatory first product photo',
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                height: 180,
                decoration:
                    BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                  image:
                      DecorationImage(
                    image: FileImage(
                      File(
                        wholeProductImage!
                            .path,
                      ),
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed:
                  captureWholeProduct,
              icon: const Icon(
                Icons.camera_alt,
              ),
              label: Text(
                wholeProductImage ==
                        null
                    ? 'Capture Whole Product'
                    : 'Retake Product Photo',
              ),
            ),

            const SizedBox(height: 28),

            // --------------------------------------------------
            // 3. PRODUCT CATEGORY
            // --------------------------------------------------

            const Text(
              '3. Product Category',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'AI suggestion: Food / Grocery',
              style: TextStyle(
                fontStyle:
                    FontStyle.italic,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<
                String>(
              initialValue:
                  selectedCategory,
              decoration:
                  InputDecoration(
                labelText:
                    'Confirm or override category',
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),
              items:
                  categories.map(
                (category) {
                  return DropdownMenuItem(
                    value: category,
                    child:
                        Text(category),
                  );
                },
              ).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedCategory =
                        value;
                    categoryConfirmed =
                        false;
                  });
                }
              },
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed:
                  wholeProductImage ==
                          null
                      ? null
                      : confirmCategory,
              child:
                  const Text(
                'Confirm Category',
              ),
            ),

            if (categoryConfirmed) ...[
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    16,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons
                            .check_circle,
                        size: 28,
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child: Text(
                          'Category confirmed: '
                          '$selectedCategory',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),

            // --------------------------------------------------
            // CONTINUE TO ADD SAMPLES
            // --------------------------------------------------

            ElevatedButton.icon(
              onPressed:
                  wholeProductImage ==
                          null
                      ? null
                      : () async {
                          await saveInspectionLocally();

                          if (wholeProductImage !=
                              null) {
                            final savedPath =
                                await saveImageLocally(
                              wholeProductImage!,
                            );

                            final prefs =
                                await SharedPreferences
                                    .getInstance();

                            await prefs
                                .setString(
                              'whole_product_image_path',
                              savedPath,
                            );
                          }

                          if (!context
                              .mounted) {
                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      AddSamplesPage(
                                lotName:
                                    lotNameController
                                        .text
                                        .trim(),
                                category:
                                    selectedCategory,
                              ),
                            ),
                          );
                        },
              icon: const Icon(
                Icons.arrow_forward,
              ),
              label:
                  const Text(
                'Continue to Add Samples',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ADD SAMPLES PAGE
// ============================================================

class AddSamplesPage
    extends StatefulWidget {
  const AddSamplesPage({
    super.key,
    required this.lotName,
    required this.category,
  });

  final String lotName;
  final String category;

  @override
  State<AddSamplesPage> createState() =>
      _AddSamplesPageState();
}

class _AddSamplesPageState
    extends State<AddSamplesPage> {
  final ImagePicker _picker =
      ImagePicker();

  final List<List<XFile>> samples = [
    [],
  ];

  int currentSampleIndex = 0;
  @override
  void initState() {
    super.initState();
    loadSamplesLocally();
  }
  // ------------------------------------------------------------
  // SAVE DECLARATION IMAGE LOCALLY
  // ------------------------------------------------------------

  Future<String>
      saveDeclarationImageLocally(
          XFile image) async {
    final directory =
        await getApplicationDocumentsDirectory();

    final inspectionDirectory =
        Directory(
      '${directory.path}/inspections',
    );

    if (!await inspectionDirectory
        .exists()) {
      await inspectionDirectory
          .create(
        recursive: true,
      );
    }

    final fileName =
        'sample_${currentSampleIndex + 1}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final savedPath =
        '${inspectionDirectory.path}/$fileName';

    await File(image.path).copy(
      savedPath,
    );

    return savedPath;
  }

  // ------------------------------------------------------------
  // SAVE SAMPLE PATHS LOCALLY
  // ------------------------------------------------------------

  Future<void> saveSamplesLocally()
      async {
    final prefs =
        await SharedPreferences
            .getInstance();

    final samplePaths =
        samples.map(
      (sample) {
        return sample
            .map(
              (image) =>
                  image.path,
            )
            .toList();
      },
    ).toList();

    await prefs.setString(
      'sample_image_paths',
      jsonEncode(samplePaths),
    );
  }
  Future<void> loadSamplesLocally() async {
    final prefs = await SharedPreferences.getInstance();

    final savedSamples = prefs.getString('sample_image_paths');

    if (savedSamples == null) {
      return;
    }

    final decoded = jsonDecode(savedSamples);

    if (decoded is! List) {
      return;
    }

    final restoredSamples = <List<XFile>>[];

    for (final sample in decoded) {
      if (sample is! List) {
        continue;
      }

      final images = <XFile>[];

      for (final path in sample) {
        if (path is String && File(path).existsSync()) {
          images.add(XFile(path));
        }
      }

      restoredSamples.add(images);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      samples
        ..clear()
        ..addAll(restoredSamples);

      if (samples.isEmpty) {
        samples.add([]);
      }

      if (currentSampleIndex >= samples.length) {
        currentSampleIndex = samples.length - 1;
      }
    });
  }

  // ------------------------------------------------------------
  // CAPTURE DECLARATION IMAGE
  // ------------------------------------------------------------

  Future<void>
      captureDeclarationImage()
          async {
    final image =
        await _picker.pickImage(
      source:
          ImageSource.camera,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    final savedPath =
        await saveDeclarationImageLocally(
      image,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      samples[
              currentSampleIndex]
          .add(
        XFile(savedPath),
      );
    });

    await saveSamplesLocally();
  }

  // ------------------------------------------------------------
  // ADD ANOTHER SAMPLE
  // ------------------------------------------------------------

  Future<void>
      addAnotherSample() async {
    setState(() {
      samples.add([]);

      currentSampleIndex =
          samples.length - 1;
    });

    await saveSamplesLocally();
  }

  // ------------------------------------------------------------
  // FINISH INSPECTION
  // ------------------------------------------------------------

  Future<void>
      finishInspection() async {
    await saveSamplesLocally();

    if (!mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            InspectionSummaryPage(
          samples: samples,
          lotName:
              widget.lotName,
          category:
              widget.category,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------

  @override
  Widget build(
      BuildContext context) {
    final currentImages =
        samples[
            currentSampleIndex];

    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Add Samples',
        ),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .stretch,
          children: [
            const Text(
              'Samples',
              style: TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            SizedBox(
              height: 50,
              child:
                  ListView.builder(
                scrollDirection:
                    Axis.horizontal,
                itemCount:
                    samples.length,
                itemBuilder:
                    (context, index) {
                  final isSelected =
                      index ==
                          currentSampleIndex;

                  return Padding(
                    padding:
                        const EdgeInsets.only(
                      right: 8,
                    ),
                    child:
                        ChoiceChip(
                      label: Text(
                        'Sample ${index + 1}',
                      ),
                      selected:
                          isSelected,
                      onSelected: (_) {
                        setState(() {
                          currentSampleIndex =
                              index;
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Text(
              'Sample ${currentSampleIndex + 1}',
              style:
                  const TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              'Declaration images: '
              '${currentImages.length}',
              style:
                  const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            ElevatedButton.icon(
              onPressed:
                  captureDeclarationImage,
              icon: const Icon(
                Icons.camera_alt,
              ),
              label:
                  const Text(
                'Capture Declaration Image',
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ElevatedButton.icon(
              onPressed:
                  addAnotherSample,
              icon: const Icon(
                Icons.add,
              ),
              label:
                  const Text(
                'Add Another Sample',
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ElevatedButton.icon(
              onPressed:
                  samples.any(
                (sample) =>
                    sample.isNotEmpty,
              )
                      ? finishInspection
                      : null,
              icon: const Icon(
                Icons.check,
              ),
              label:
                  const Text(
                'Finish Inspection',
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            if (currentImages
                .isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'No declaration images '
                    'captured yet.',
                  ),
                ),
              )
            else
              Expanded(
                child:
                    ListView.builder(
                  itemCount:
                      currentImages
                          .length,
                  itemBuilder:
                      (context, index) {
                    return Card(
                      margin:
                          const EdgeInsets
                              .only(
                        bottom: 12,
                      ),
                      child:
                          ListTile(
                        leading:
                            Image.file(
                          File(
                            currentImages[
                                    index]
                                .path,
                          ),
                          width: 60,
                          height: 60,
                          fit: BoxFit
                              .cover,
                        ),
                        title: Text(
                          'Declaration Image '
                          '${index + 1}',
                        ),
                        trailing:
                            const Icon(
                          Icons
                              .check_circle,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// INSPECTION SUMMARY PAGE
// ============================================================

class InspectionSummaryPage
    extends StatelessWidget {
  final List<List<XFile>> samples;

  final String lotName;

  final String category;

  const InspectionSummaryPage({
    super.key,
    required this.samples,
    required this.lotName,
    required this.category,
  });

  @override
  Widget build(
      BuildContext context) {
    final totalImages =
        samples.fold<int>(
      0,
      (total, sample) =>
          total + sample.length,
    );

    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Inspection Summary',
        ),
      ),
      body:
          SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .stretch,
          children: [
            const Icon(
              Icons
                  .check_circle_outline,
              size: 70,
            ),

            const SizedBox(
              height: 15,
            ),

            Text(
              lotName.isEmpty
                  ? 'Unnamed Inspection'
                  : lotName,
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            const Text(
              'Inspection Capture Complete',
              textAlign:
                  TextAlign.center,
              style:
                  TextStyle(
                fontSize: 26,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            const Text(
              'The captured data is ready '
              'for AI-assisted screening.',
              textAlign:
                  TextAlign.center,
            ),

            const SizedBox(
              height: 30,
            ),

            // --------------------------------------------------
            // INSPECTION INFORMATION
            // --------------------------------------------------

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  20,
                ),
                child: Column(
                  children: [
                    _summaryRow(
                      'Inspection',
                      lotName.isEmpty
                          ? 'Unnamed'
                          : lotName,
                    ),

                    const Divider(),

                    _summaryRow(
                      'Category',
                      category,
                    ),

                    const Divider(),

                    _summaryRow(
                      'Total Samples',
                      '${samples.length}',
                    ),

                    const Divider(),

                    _summaryRow(
                      'Declaration Images',
                      '$totalImages',
                    ),

                    const Divider(),

                    // ------------------------------------------------
                    // LOCAL SAVE / SYNC STATUS
                    // ------------------------------------------------

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Status',
                            style:
                                TextStyle(
                              fontWeight:
                                  FontWeight
                                      .w500,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 15,
                        ),

                        Flexible(
                          child: Row(
                            mainAxisSize:
                                MainAxisSize
                                    .min,
                            children: [
                              const Icon(
                                Icons
                                    .cloud_off,
                                size: 20,
                              ),

                              const SizedBox(
                                width: 6,
                              ),

                              Flexible(
                                child:
                                    Text(
                                  'Saved locally • '
                                  'Waiting for sync',
                                  textAlign:
                                      TextAlign
                                          .right,
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // --------------------------------------------------
            // SAMPLE DETAILS
            // --------------------------------------------------

            const Text(
              'Sample Details',
              style:
                  TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ...List.generate(
              samples.length,
              (index) {
                return Card(
                  margin:
                      const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child:
                      ListTile(
                    leading:
                        CircleAvatar(
                      child: Text(
                        '${index + 1}',
                      ),
                    ),
                    title:
                        Text(
                      'Sample ${index + 1}',
                    ),
                    subtitle:
                        Text(
                      '${samples[index].length} '
                      'declaration image(s)',
                    ),
                    trailing:
                        const Icon(
                      Icons
                          .check_circle,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(
              height: 20,
            ),

            // --------------------------------------------------
            // NEXT STAGE
            // --------------------------------------------------

            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger
                        .of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Ready for AI-assisted '
                      'screening.',
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons
                    .analytics_outlined,
              ),
              label:
                  const Text(
                'Proceed to AI Screening',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SUMMARY ROW
  // ------------------------------------------------------------

  Widget _summaryRow(
    String label,
    String value,
  ) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.w500,
            ),
          ),
        ),

        const SizedBox(
          width: 15,
        ),

        Flexible(
          child: Text(
            value,
            textAlign:
                TextAlign.right,
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}