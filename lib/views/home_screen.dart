import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/task_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/task_model.dart';
import '../utils/theme.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _taskController = Get.put(TaskController());
  final _authController = Get.find<AuthController>();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          _addTaskBar(),
          _searchBar(),
          _filterBar(),
          SizedBox(height: 20),
          _showTasks(),
        ],
      ),
    );
  }

  _searchBar() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, top: 10),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          _taskController.searchTasks(value);
        },
        decoration: InputDecoration(
          hintText: "Search tasks...",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  _filterBar() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Obx(
              () => DropdownButton<String>(
                value: _taskController.selectedCategory.value,
                isExpanded: true,
                items: _taskController.getCategoriesForDropdown()
                    .map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    })
                    .toList(),
                onChanged: (newValue) {
                  _taskController.updateCategory(newValue!);
                },
              ),
            ),
          ),
          SizedBox(width: 10),
          IconButton(
            icon: Icon(Icons.add_circle, color: primaryClr),
            onPressed: () {
              _showAddCategoryDialog();
            },
            tooltip: 'Add Category',
          ),
          SizedBox(width: 10),
          Expanded(
            child: Obx(
              () => DropdownButton<String>(
                value: _taskController.selectedPriority.value,
                isExpanded: true,
                items: <String>['All', 'Low', 'Medium', 'High'].map((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  _taskController.updatePriority(newValue!);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog() {
    final TextEditingController categoryController = TextEditingController();
    Get.dialog(
      Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Add New Category",
                style: headingStyle,
              ),
              SizedBox(height: 20),
              TextField(
                controller: categoryController,
                decoration: InputDecoration(
                  hintText: "Category name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                autofocus: true,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text("Cancel"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (categoryController.text.trim().isNotEmpty) {
                        _taskController.addCategory(categoryController.text.trim());
                        Get.back();
                        Get.snackbar(
                          "Success",
                          "Category added successfully!",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.green.withOpacity(0.8),
                          colorText: Colors.white,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryClr,
                      foregroundColor: Colors.white,
                    ),
                    child: Text("Add"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _showTasks() {
    return Expanded(
      child: Obx(() {
        if (_taskController.taskList.isEmpty) {
          return _noTaskMsg();
        } else {
          var tasks =
              _taskController.isSearching.value ||
                  _taskController.selectedCategory.value != 'All' ||
                  _taskController.selectedPriority.value != 'All'
              ? _taskController.filteredTaskList
              : _taskController.taskList;

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (_, index) {
              Task task = tasks[index];
              return GestureDetector(
                onTap: () {
                  Get.to(() => TaskDetailScreen(task: task));
                },
                child: TaskTile(
                  task,
                  onEdit: () async {
                    await Get.to(() => AddTaskScreen(task: task));
                    _taskController.getTasks();
                  },
                  onDelete: () {
                    _deleteTask(task);
                  },
                ),
              );
            },
          );
        }
      }),
    );
  }

  _noTaskMsg() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task, size: 80, color: Colors.grey),
          Text("No tasks found!", style: subTitleStyle),
        ],
      ),
    );
  }

  _deleteTask(Task task) {
    Get.defaultDialog(
      title: "Delete Task",
      middleText: "Are you sure you want to delete this task?",
      textCancel: "Cancel",
      textConfirm: "Delete",
      confirmTextColor: Colors.white,
      onConfirm: () async {
        await _taskController.delete(task);
        Get.back(); // close dialog
      },
      onCancel: () {},
    );
  }

  _addTaskBar() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.yMMMMd().format(DateTime.now()),
                  style: subHeadingStyle,
                ),
                Text("Today", style: headingStyle),
              ],
            ),
          ),
          GestureDetector(
            onTap: () async {
              await Get.to(() => AddTaskScreen());
              _taskController.getTasks();
            },
            child: Container(
              width: 120,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: primaryClr,
              ),
              alignment: Alignment.center,
              child: Text("+ Add Task", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  _appBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      leading: GestureDetector(
        onTap: () {
          ThemeService().switchTheme();
        },
        child: Icon(
          Get.isDarkMode ? Icons.wb_sunny_outlined : Icons.nightlight_round,
          size: 20,
          color: Get.isDarkMode ? Colors.white : Colors.black,
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          icon: Obx(() => CircleAvatar(
                backgroundImage: _authController.userData['image'] != null
                    ? NetworkImage(_authController.userData['image'])
                    : null,
                child: _authController.userData['image'] == null
                    ? Icon(Icons.person)
                    : null,
                backgroundColor: Colors.grey[200],
              )),
          onSelected: (value) {
            if (value == 'logout') {
              Get.dialog(
                AlertDialog(
                  title: Text('تسجيل الخروج'),
                  content: Text('هل أنت متأكد من تسجيل الخروج؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('إلغاء'),
                    ),
                    TextButton(
                      onPressed: () {
                        _authController.logout();
                        Get.offAll(() => const LoginScreen());
                      },
                      child: Text(
                        'تسجيل الخروج',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'user',
              enabled: false,
              child: Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _authController.userData['username'] ?? 'مستخدم',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (_authController.userData['email'] != null)
                        Text(
                          _authController.userData['email'],
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                    ],
                  )),
            ),
            PopupMenuDivider(),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: Colors.red),
                  SizedBox(width: 10),
                  Text('تسجيل الخروج'),
                ],
              ),
            ),
          ],
        ),
        SizedBox(width: 10),
      ],
    );
  }
}
