import 'package:flutter/material.dart';
import 'package:notes_manager/constants/app_routes.dart';
import 'package:notes_manager/constants/app_themes.dart';
import 'package:notes_manager/database/db_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> notes = [];
  List<Map<String, dynamic>> categories = [];
  String selectedCategory = "All Tags";

  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredNotes = [];
  List<Map<String, dynamic>> _allNotes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
    loadCategories();
  }

  void loadNotes() async {
    notes = await DBHelper.getNotes();
    setState(() {
      _allNotes = notes;
      _filteredNotes = notes;
    });
  }

  void loadCategories() async {
    categories = await DBHelper.getCategories();
    setState(() {});
  }

  IconData getIconFromString(String? iconString) {
    switch (iconString) {
      case 'sticky_note_2_outlined':
        return Icons.sticky_note_2_outlined;
      case 'note_outlined':
        return Icons.note_outlined;
      case 'description_outlined':
        return Icons.description_outlined;
      case 'article_outlined':
        return Icons.article_outlined;
      case 'folder_outlined':
        return Icons.folder_outlined;
      case 'bookmark_outline':
        return Icons.bookmark_outline;
      case 'lightbulb_outline':
        return Icons.lightbulb_outline;
      default:
        return Icons.sticky_note_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.appbar,
        title: Text(
          "Notes Manager",
          style: TextStyle(
            color: AppColors.text,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(Icons.settings_outlined, color: AppColors.text),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onPressed: () async {
          final added = await Navigator.pushNamed(context, AppRoutes.addNote);
          if (added == true) loadNotes();
        },
        icon: Icon(Icons.add, color: AppColors.background, size: 22),
        label: Text(
          "Add Note",
          style: TextStyle(
            color: AppColors.background,
            fontSize: 16,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      
      body: SingleChildScrollView(
        child: Column(
          children: [
            _searchBarWidget(),
            _tagWidget(),
            SizedBox(height: 5),
            ...notes
                .where((note) {
              final matchesCategory = selectedCategory == "All Tags" ||
                  note['category'] == selectedCategory;

              final matchesSearch = (note['title'] ?? "")
                  .toString()
                  .toLowerCase()
                  .contains(_searchController.text.toLowerCase());

              return matchesCategory && matchesSearch;
            })
                .map((note) => _notesCardWidget(context, note))
                .toList(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _searchBarWidget() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accent),
                borderRadius: BorderRadius.circular(6),
              ),
              child: TextFormField(
                controller: _searchController,
                onChanged: (value) {
                  _runFilter(value);
                },
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: AppColors.text),
                  hintText: "Search",
                  hintStyle: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.accent,
            ),
            child: Icon(
              Icons.sort_sharp,
              color: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }

  void _runFilter(String keyword) {
    List<Map<String, dynamic>> results = [];
    if (keyword.isEmpty) {
      results = _allNotes;
    } else {
      results = _allNotes.where((note) => (note['title'] ?? "")
          .toString().toLowerCase()
          .contains(keyword.toLowerCase())).toList();
    }
    setState(() {
      _filteredNotes = results;
    });
  }
  
  Widget _tagWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _showAddCategoryDialog();
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.cards,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.add,
                    size: 22,
                    color: AppColors.accent,
                  ),
                  SizedBox(width: 2),
                  Text(
                    "Add tags",
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() => selectedCategory = "All Tags");
                    },
                    child: Chip(
                      backgroundColor: selectedCategory == "All Tags"
                          ? AppColors.accent
                          : AppColors.background,
                      label: Text(
                        "All Tags",
                        style: TextStyle(
                          color: selectedCategory == "All Tags"
                              ? AppColors.background
                              : AppColors.accent,
                        ),
                      ),
                      padding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  ...categories.map((category) {
                    String categoryName = category['name'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => selectedCategory = categoryName);
                        },
                        child: Chip(
                          backgroundColor: selectedCategory == categoryName
                              ? AppColors.accent
                              : AppColors.background,
                          label: Text(
                            categoryName,
                            style: TextStyle(
                              color: selectedCategory == categoryName
                                  ? AppColors.background
                                  : AppColors.accent,
                            ),
                          ),
                          padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog() {
    TextEditingController categoryController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(
          "Add New Tag",
          style: TextStyle(color: AppColors.text),
        ),
        content: TextField(
          controller: categoryController,
          style: TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            hintText: "Enter tag name",
            hintStyle: TextStyle(color: AppColors.grey),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.accent),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.accent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: AppColors.accent),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (categoryController.text.isNotEmpty) {
                bool exists =
                await DBHelper.categoryExists(categoryController.text);
                if (!exists) {
                  await DBHelper.insertCategory(categoryController.text);
                  loadCategories();
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Tag already exists"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(
              "Add",
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notesCardWidget(BuildContext context, Map<String, dynamic> note) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          AppRoutes.description,
          arguments: note,
        );
        if (result == true) {
          loadNotes();
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.accent),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          contentPadding: EdgeInsets.only(left: 16, right: 0),
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.accent,
            child: Icon(
              getIconFromString(note['icon']),
              color: AppColors.background,
              size: 28,
            ),
          ),
          title: Text(
            note['title'] != null && note['title'].toString().isNotEmpty
                ? note['title']
                : "Untitled",
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            "${note['date']} • ${note['time']}",
            style: TextStyle(
              color: AppColors.grey,
            ),
          ),
          trailing: PopupMenuButton<String>(
            color: AppColors.background,
            icon: Icon(Icons.more_vert, color: AppColors.text),
            onSelected: (String value) async {
              if (value == 'Edit') {
                final result = await Navigator.pushNamed(
                  context,
                  AppRoutes.editNote,
                  arguments: note,
                );
                if (result == true) {
                  loadNotes();
                }
              } else if (value == 'Delete') {
                _showDeleteConfirmation(note['id']);
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem(
                value: 'Edit',
                child: Container(
                  padding: EdgeInsets.only(left: 10),
                  child: Text('Edit'),
                ),
              ),
              PopupMenuItem(
                value: 'Delete',
                child: Container(
                  padding: EdgeInsets.only(left: 10),
                  child: Text('Delete'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(int noteId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: Text(
            "Delete Note",
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Are you sure you want to delete this note?",
            style: TextStyle(color: AppColors.text),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: AppColors.accent),
              ),
            ),
            TextButton(
              onPressed: () async {
                await DBHelper.deleteNote(noteId);
                Navigator.pop(context);
                loadNotes();
              },
              child: Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}