import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'database_helper/db_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AttendacePage extends StatefulWidget {
  const AttendacePage({super.key});

  @override
  State<AttendacePage> createState() => _AttendacePageState();
}

class _AttendacePageState extends State<AttendacePage> {
  DateTime currentDate =
      DateTime.now(); // This variable will hold the current date
  String searchText = "";
  final nameController =
      TextEditingController(); // This controller will be used to control the text field for adding a new entry
  Map<int, String> attendanceStatus = {};
  Set<int> selectedDeleteIds = {};
  String? _imagePath;

  Future<void> _pickImage(int entryId) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final db = await DBHelper.instance.database;
      await db.update(
        'entries',
        {'image_path': image.path},
        where: 'id = ?',
        whereArgs: [entryId],
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[400],
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Row(
            // This Row widget will contain the current date to the left and the app name to the right
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attendance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                // This Text widget will display the current date in the format of day/month/year
                '${currentDate.day}/${currentDate.month}/${currentDate.year}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        // This Column widget will contain the search bar and the list of entries
        children: [
          Padding(
            // This Padding widget will add some space around the search bar
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
            child: Row(
              // This Row widget will contain the search bar and the add entry button
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  // This Expanded widget will make the search bar take up all the available space except for the add entry button
                  child: TextField(
                    // This TextField widget will be the search bar where the user can type the name of the entry they want to search for
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: (value) => setState(() {
                      searchText = value.toLowerCase();
                    }),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                      hintText: 'Search here...',
                      hintStyle: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                      enabledBorder: OutlineInputBorder(
                        // This will set the border of the search bar when it is not focused
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(width: 0.5, color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        // This will set the border of the search bar when it is focused
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(width: 1),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                // This ElevatedButton widget will be the add entry button that will open a dialog to add a new entry to the database when pressed
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        // This AlertDialog widget will be the dialog that will open when the add entry button is pressed
                        title: Text('Add Entry'),
                        content: TextField(
                          controller: nameController,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: InputDecoration(
                            hintText: 'Max 10 characters',
                          ),
                        ),
                        actions: [
                          // This Row widget will contain the cancel button and the add button in the dialog
                          TextButton(
                            onPressed: () async {
                              if (nameController.text.isNotEmpty) {
                                await DBHelper.instance.addEntry(
                                  nameController.text,
                                  _imagePath,
                                );
                                nameController.clear();
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).clearSnackBars();
                                setState(
                                  () {},
                                ); // This will refresh the list of entries after adding a new entry to the database

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Entry added successfully!',
                                    ), // This will show a snackbar message when the entry is added successfully
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              }
                            },
                            child: Text('Add'),
                          ),
                          TextButton(
                            onPressed: () {
                              nameController.clear();
                              Navigator.of(context).pop();
                            },
                            child: Text('Cancel'),
                          ),
                        ],
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    fixedSize: Size(110, 50),
                    side: BorderSide(width: 0.5, color: Colors.grey),
                  ),
                  child: Text('Add New'),
                ),
              ],
            ),
          ),

          Expanded(
            // This Expanded widget will make the list of entries take up all the available space below the search bar
            child: FutureBuilder<List<Map<String, dynamic>>>(
              // This FutureBuilder widget will build the list of entries based on the data retrieved from the database using the getEntries method from the DBHelper class
              future: DBHelper.instance.getEntries(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  ); // This will show a loading indicator while the data is being retrieved from the database
                }
                final dbList = snapshot.data!;

                return ListView.builder(
                  itemCount: dbList.length,
                  itemBuilder: (context, index) {
                    final entryIndex = dbList[index];
                    final entryName = entryIndex['name'];
                    final entryId = entryIndex['id'];
                    final entryImagePath = entryIndex['image_path'];
                    String currentStatus = attendanceStatus[entryId] ?? 'none';
                    Color pColor = (currentStatus == 'present')
                        ? Colors.green[500]!
                        : Colors.green[100]!;
                    Color aColor = (currentStatus == 'absent')
                        ? Colors.red[500]!
                        : Colors.red[100]!;
                    Color lColor = (currentStatus == 'leave')
                        ? Colors.orange[500]! // Jab select ho to Orange
                        : Colors.orange[100]!; // Default/Dull Orange

                    if (entryName.toLowerCase().contains(searchText)) {
                      return GestureDetector(
                        onLongPress: () {
                          setState(() {
                            if (selectedDeleteIds.contains(entryId)) {
                              selectedDeleteIds.remove(entryId);
                            } else {
                              selectedDeleteIds.add(entryId);
                            }
                          });
                        },
                        onTap: () async {
                          if (selectedDeleteIds.contains(entryId)) {
                            setState(() {
                              selectedDeleteIds.remove(entryId);
                            });
                          }
                        },
                        child: SizedBox(
                          height:
                              150, // This will set the height of each list item to 200 pixels to make it look more spacious and easier to interact with
                          child: Card(
                            elevation: 2,
                            color: Colors.grey[300],
                            margin: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: selectedDeleteIds.contains(entryId)
                                      ? IconButton(
                                          onPressed: () async {
                                            await DBHelper.instance.deleteEntry(
                                              entryId,
                                            );
                                            setState(() {
                                              selectedDeleteIds.remove(entryId);
                                              attendanceStatus.remove(entryId);
                                            });
                                          },
                                          icon: Icon(Icons.delete),
                                          color: Colors.red,
                                          iconSize: 45,
                                        )
                                      : GestureDetector(
                                          onDoubleTap: () async {
                                            // Sirf gol photo par tap karne se gallery khulegi
                                            if (!selectedDeleteIds.contains(
                                              entryId,
                                            )) {
                                              await _pickImage(entryId);
                                            }
                                          },
                                          child: CircleAvatar(
                                            radius: 50,
                                            backgroundColor: Colors.grey,
                                            backgroundImage: _imagePath != null
                                                ? FileImage(File(_imagePath!))
                                                : (entryImagePath != null &&
                                                          entryImagePath
                                                              .isNotEmpty
                                                      ? FileImage(
                                                          File(entryImagePath),
                                                        )
                                                      : null),

                                            child:
                                                _imagePath == null &&
                                                    (entryImagePath == null ||
                                                        entryImagePath.isEmpty)
                                                ? const Icon(
                                                    Icons.person,
                                                    size: 40,
                                                    color: Colors.white,
                                                  )
                                                : null,
                                          ),
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          entryName,
                                          style: TextStyle(fontSize: 30),
                                        ),
                                      ),

                                      Padding(
                                        // This Padding widget will add some space around the present and absent buttons
                                        padding: const EdgeInsets.all(5.0),
                                        child: Row(
                                          // mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              // This InkWell widget will make the present button clickable
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                              onTap: () {
                                                setState(() {
                                                  if (currentStatus ==
                                                      'present') {
                                                    attendanceStatus[entryId] =
                                                        'none';
                                                  } else {
                                                    attendanceStatus[entryId] =
                                                        'present';
                                                  }
                                                });
                                              },
                                              child: Container(
                                                height: 60,
                                                width: 60,
                                                decoration: BoxDecoration(
                                                  color: pColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        100,
                                                      ),
                                                  border: Border.all(
                                                    color: Colors.black,
                                                    width: 0.5,
                                                  ),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    'P',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 25,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 5),
                                            InkWell(
                                              // This InkWell widget will make the absent button clickable
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                              onTap: () {
                                                setState(() {
                                                  if (currentStatus ==
                                                      'absent') {
                                                    attendanceStatus[entryId] =
                                                        'none';
                                                  } else {
                                                    attendanceStatus[entryId] =
                                                        'absent';
                                                  }
                                                });
                                              },
                                              child: Container(
                                                height: 60,
                                                width: 60,
                                                decoration: BoxDecoration(
                                                  color: aColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        100,
                                                      ),
                                                  border: Border.all(
                                                    width: 0.5,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    'A',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 25,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 5),
                                            InkWell(
                                              // This InkWell widget will make the absent button clickable
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                              onTap: () {
                                                setState(() {
                                                  if (currentStatus ==
                                                      'leave') {
                                                    attendanceStatus[entryId] =
                                                        'none';
                                                  } else {
                                                    attendanceStatus[entryId] =
                                                        'leave';
                                                  }
                                                });
                                              },
                                              child: Container(
                                                height: 60,
                                                width: 60,
                                                decoration: BoxDecoration(
                                                  color: lColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        100,
                                                      ),
                                                  border: Border.all(
                                                    width: 0.5,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    'L',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 25,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    } else {
                      return SizedBox.shrink();
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
