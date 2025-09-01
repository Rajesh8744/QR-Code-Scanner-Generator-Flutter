import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String scannerData = ' ';
  String qrData = ' ';
  bool showScanner = false;
  MobileScannerController cameraController = MobileScannerController();
  final TextEditingController qrInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _requestCameraPermission();
  }

  Future<void> _requestCameraPermission() async {
    await Permission.camera.request();
  }

  // Function to show the scanned data in a dialog
  void _showScannedDataDialog(String data) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Scanned QR Code'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                // Check if the data is a URL
                Uri.tryParse(data)?.hasAbsolutePath ?? false
                    ? GestureDetector(
                        onTap: () async {
                          final Uri url = Uri.parse(data);
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Could not launch URL'),
                              ),
                            );
                          }
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          data,
                          style: const TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      )
                    : Text(data),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  scannerData = ' ';
                });
                cameraController.start();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('QR Code Scanner & Generator'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      showScanner = true;
                      scannerData = ' ';
                    });
                    cameraController.start();
                  },
                  child: const Text("Scanner"),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      showScanner = false;
                    });
                  },
                  child: const Text("Generator"),
                ),
              ],
            ),
            const SizedBox(height: 30),
            if (showScanner)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: MobileScanner(
                        controller: cameraController,
                        onDetect: (capture) {
                          final barcode = capture.barcodes.first.rawValue;
                          if (barcode != null && scannerData != barcode) {
                            setState(() {
                              scannerData = barcode;
                            });
                            cameraController.stop();
                            _showScannedDataDialog(scannerData);
                          }
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        scannerData.trim().isNotEmpty
                            ? 'Scanned successfully!'
                            : 'Scan a QR code',
                        style: const TextStyle(fontSize: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  TextField(
                    controller: qrInputController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Enter the data',
                      labelStyle: const TextStyle(color: Colors.white),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.7)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        qrData = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  if (qrData.isNotEmpty)
                    QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    qrInputController.dispose();
    cameraController.dispose();
    super.dispose();
  }
}