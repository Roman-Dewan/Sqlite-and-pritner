import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:test_app/core/services/printer_service.dart';
import 'package:test_app/features/home/presentation/data/db_handler.dart';
import 'package:test_app/features/home/presentation/screen/data_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _idTEC = TextEditingController();
  final TextEditingController _nameTEC = TextEditingController();
  final TextEditingController _ageTEC = TextEditingController();
  final TextEditingController _printerIpTEC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _printerIpTEC.text = PrinterService().ipAddress;
  }

  @override
  void dispose() {
    _idTEC.dispose();
    _nameTEC.dispose();
    _ageTEC.dispose();
    _printerIpTEC.dispose();
    super.dispose();
  }

  Future<void> _togglePrinterConnection() async {
    final printerService = PrinterService();
    if (printerService.isConnected) {
      printerService.disconnect();
      return;
    }

    if (_printerIpTEC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid IP address")),
      );
      return;
    }

    final error = await printerService.connect(_printerIpTEC.text);

    if (error == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Connected to printer successfully!")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to connect: $error")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Removes the gray shadow
        statusBarIconBrightness:
            Brightness.dark, // Makes the time/battery icons dark
      ),
      child: Scaffold(
        drawer: Drawer(
          elevation: 0,
          // clipBehavior: ClipPath(clipper: ,),
          clipBehavior: Clip.antiAlias,
          width: 300,
          child: ListView(
            padding: EdgeInsets.symmetric(vertical: 60, horizontal: 30),
            children: [
              ListTile(
                leading: Icon(Icons.home, color: Colors.blue),
                title: Text("Home"),
                onTap: () {
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.notes, color: Colors.blue),
                title: Text("Details"),
                onTap: () {
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DataDetailsScreen();
                        },
                      ),
                    );
                  }
                },
              ),
              Divider(),
              AnimatedBuilder(
                animation: PrinterService(),
                builder: (context, child) {
                  final printerService = PrinterService();
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Printer Connection",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        TextField(
                          controller: _printerIpTEC,
                          decoration: InputDecoration(
                            hintText: "Enter Printer IP",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 0,
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: printerService.isConnecting ? null : _togglePrinterConnection,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: printerService.isConnected ? Colors.red : Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                          child: printerService.isConnecting
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(printerService.isConnected ? "Disconnect" : "Connect"),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            "Insert Your Data",
            style: TextStyle(color: Colors.black),
          ),
        ),
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            TextField(
                              decoration: InputDecoration(hintText: "Enter Id"),
                              controller: _idTEC,
                            ),
                            TextField(
                              decoration: InputDecoration(
                                hintText: "Enter Name",
                              ),
                              controller: _nameTEC,
                            ),
                            TextField(
                              decoration: InputDecoration(
                                hintText: "Enter Age",
                              ),
                              controller: _ageTEC,
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                if (!_formKey.currentState!.validate()) {
                                  return;
                                }

                                final data = {
                                  "id": int.tryParse(_idTEC.text),
                                  "name": _nameTEC.text,
                                  "age": int.tryParse(_ageTEC.text),
                                };
                                await DbHandler().insertData(data);
                                _idTEC.clear();
                                _nameTEC.clear();
                                _ageTEC.clear();

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Data Inserted Successfully",
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Text("Insert"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: double.maxFinite,
                height: 60,
                color: Colors.blue,
                child: TextButton(
                  onPressed: () {
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return DataDetailsScreen();
                          },
                        ),
                      );
                    }
                  },
                  child: Text("Details"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
