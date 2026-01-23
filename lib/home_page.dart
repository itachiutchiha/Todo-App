import 'dart:convert'; // Bach t-khdem jsonEncode w jsonDecode
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class Task {
  String name;
  bool isDone;
  Task({required this.name, this.isDone = false});

  // 1. Kat-rdd l-Task l-Map (JSON)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'isDone': isDone,
    };
  }

  // 2. Kat-rdd l-Map (JSON) l-Object Task
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      name: map['name'],
      isDone: map['isDone'],
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({required this.changeMode});

  final VoidCallback changeMode;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool isLight = true;
  List<Task> myTasks = [];

  // ------------

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    // Kan-rddo l-list kamla Map, w mn be3d String (JSON)
    String encodedData = jsonEncode(
      myTasks.map((task) => task.toMap()).toList(),
    );
    await prefs.setString('my_tasks_key', encodedData);
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedData = prefs.getString('my_tasks_key');

    if (savedData != null) {
      // Kan-rj3o String l-List d l-Maps
      Iterable decodedData = jsonDecode(savedData);
      setState(() {
        // Kan-rddo kol Map l-Object Task nichan
        myTasks = decodedData.map((task) => Task.fromMap(task)).toList();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadTasks(); // Kat-jbed d-data f l-bedya
  }
  //--------------

  final _taskController = TextEditingController();

  void _toggleTask(int index) {
    setState(() {
      myTasks[index].isDone = !myTasks[index].isDone;
      saveTasks();
    });
  }

  void _removeTask(int index) {
    setState(() {
      myTasks.removeAt(index);
      saveTasks();
    });
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Task Deleted")),
    );
  }

  // Helper Widget l-koll Card
  Widget _buildTaskItem(int index) {
    return Card(
      elevation: 0.5,
      // F v2.5 Card kakhod cardColor dyal Theme automatic
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: Checkbox(
          activeColor: Theme.of(context).primaryColor,
          value: myTasks[index].isDone,
          onChanged: (val) => _toggleTask(index),
        ),
        title: Text(
          myTasks[index].name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            // f v2.5.3: bodyText1 hia l-standard
            color: Theme.of(context).textTheme.bodyText1?.color,
            decoration:
                myTasks[index].isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red, size: 20),
          onPressed: () => _showDeleteDialog(index),
        ),
        onTap: () => _toggleTask(index),
      ),
    );
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Delete Task?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: Colors
                  .red, // f v2.5 kanketbou primary f blast backgroundColor
            ),
            onPressed: () => _removeTask(index),
            child: const Text("Yes", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todo App"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (val) {
              val == 'all'
                  ? setState(() {
                      myTasks.clear();
                      saveTasks();
                    })
                  : null;
              if (val == 'change Mode') {
                widget.changeMode();
                isLight = !isLight;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_sweep,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text("Delete All"),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'change Mode',
                child: Row(
                  children: [
                    isLight
                        ? Icon(
                            Icons.light_mode,
                            size: 20,
                            color: Colors.black,
                          )
                        : Icon(
                            Icons.dark_mode,
                            size: 20,
                            color: Colors.white,
                          ),
                    const SizedBox(
                      width: 8,
                    ),
                    Text('change Mode'),
                  ],
                ),
              )
            ],
          )
        ],
      ),
      // Background kakhod scaffoldBackgroundColor dyal Theme automatic
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: myTasks.isEmpty
          ? const Center(child: Text("TODO LIST IS EMPTY"))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 15),
              itemCount: myTasks.length,
              itemBuilder: (context, index) => _buildTaskItem(index),
            ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Task"),
        content: Container(
          padding: EdgeInsets.only(
            left: 15,
          ),
          decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).textTheme.bodyText1!.color!,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8)),
          child: TextField(
            controller: _taskController,
            autofocus: true,
            decoration: InputDecoration(
                border: InputBorder.none, hintText: 'Enter New Task'),
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                primary: Theme.of(context).primaryColor),
            onPressed: () {
              if (_taskController.text.trim().isNotEmpty) {
                setState(() {
                  myTasks.add(Task(name: _taskController.text.trim()));
                  saveTasks();
                });
                _taskController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }
}
// class _MyHomePageState extends State<MyHomePage> {
//   int _counter = 0;
//   int currentIndex = 0;

//   List<Color?> colors = [
//     Colors.blue[900],
//     Colors.red[500],
//     Colors.green[500],
//     Colors.yellow[500]
//   ];

//   void _incrementCounter() {
//     setState(() {
//       _counter++;
//     });
//   }

//   void _incrementCounterLongPress() {
//     setState(() {
//       _counter += 10;
//     });
//   }

//   void changeItem(int index) {
//     setState(() {
//       currentIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: colors[currentIndex],
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               '$_counter',
//               style:
//                   const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             Container(
//               child: GestureDetector(
//                 onTap: _incrementCounter,
//                 onLongPress: _incrementCounterLongPress,
//                 child: Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
//                   decoration: BoxDecoration(
//                     color: Colors.blue, // Add a color here
//                     borderRadius: BorderRadius.circular(
//                         10), // Apply uniform rounded corners
//                   ),
//                   child: const Text("press"),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         onTap: changeItem,
//         items: [
//           BottomNavigationBarItem(
//             icon: Icon(
//               Icons.home,
//               color: (0 == currentIndex) ? Colors.green : Colors.black,
//             ),
//             label: '',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(
//               Icons.search,
//               color: (1 == currentIndex) ? Colors.green : Colors.black,
//             ),
//             label: '',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(
//               Icons.add,
//               color: (2 == currentIndex) ? Colors.green : Colors.black,
//             ),
//             label: '',
//           ),
//           BottomNavigationBarItem(
//               icon: Icon(
//                 Icons.video_call,
//                 color: (3 == currentIndex) ? Colors.green : Colors.black,
//               ),
//               label: ''),
//         ],
//       ),
//     );
//   }
// }
