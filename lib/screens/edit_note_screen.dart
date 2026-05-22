import 'package:flutter/material.dart';
import 'package:notes_manager/constants/app_themes.dart';
import 'package:notes_manager/database/db_helper.dart';

class EditNoteScreen extends StatefulWidget {
  final Map<String, dynamic> note;

  const EditNoteScreen({required this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  late TextEditingController titleController;
  late TextEditingController bodyController;

  String selectedCategory = "";
  String selectedIcon = "sticky_note_2_outlined";

  List<Map<String, dynamic>> categories = [];

  final List<Map<String, dynamic>> iconOptions = [
    {'name': 'sticky_note_2_outlined', 'icon': Icons.sticky_note_2_outlined},
    {'name': 'note_outlined', 'icon': Icons.note_outlined},
    {'name': 'description_outlined', 'icon': Icons.description_outlined},
    {'name': 'article_outlined', 'icon': Icons.article_outlined},
    {'name': 'folder_outlined', 'icon': Icons.folder_outlined},
    {'name': 'bookmark_outline', 'icon': Icons.bookmark_outline},
    {'name': 'lightbulb_outline', 'icon': Icons.lightbulb_outline},
  ];

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note['title']);
    bodyController = TextEditingController(text: widget.note['body']);
    selectedCategory = widget.note['category'] ?? "";
    selectedIcon = widget.note['icon'] ?? "sticky_note_2_outlined";
    loadCategories();
  }

  void loadCategories() async {
    categories = await DBHelper.getCategories();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.appbar,
        title: Text(
          "Edit Note",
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
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleField(controller: titleController),
              BodyField(controller: bodyController),
              SizedBox(height: 14),
              Text(
                "Category",
                style: TextStyle(color: AppColors.text, fontSize: 16),
              ),
              SizedBox(height: 8),
              CategoryScroller(
                categories: categories,
                selectedCategory: selectedCategory,
                onChanged: (value) {
                  setState(() => selectedCategory = value);
                },
              ),
              SizedBox(height: 20),
              Text(
                "Select Icon",
                style: TextStyle(color: AppColors.text, fontSize: 16),
              ),
              SizedBox(height: 8),
              IconSelectorWidget(
                selectedIcon: selectedIcon,
                iconOptions: iconOptions,
                onChanged: (value) {
                  setState(() => selectedIcon = value);
                },
              ),
              SizedBox(height: 100),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: updateNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.background,
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text("Update Note",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void updateNote() async {
    // if (titleController.text.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text("Please enter a title"),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return;
    // }

    if (selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select a category"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Map<String, dynamic> updatedNote = {
      "title": titleController.text,
      "body": bodyController.text,
      "category": selectedCategory,
      "icon": selectedIcon,
    };

    await DBHelper.updateNote(widget.note['id'], updatedNote);

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }
}

class TitleField extends StatelessWidget {
  final TextEditingController controller;

  const TitleField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: TextStyle(
        color: AppColors.text,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      decoration: InputDecoration(
        hintText: "Title",
        hintStyle: TextStyle(color: AppColors.grey),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.background),
          borderRadius: BorderRadius.circular(6),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

class BodyField extends StatelessWidget {
  final TextEditingController controller;

  const BodyField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 10,
      maxLines: 100,
      style: TextStyle(
        color: AppColors.text,
      ),
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.background),
          borderRadius: BorderRadius.circular(6),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent),
        ),
        hintText: "Notes....",
        hintStyle: TextStyle(color: AppColors.grey),
      ),
    );
  }
}

class CategoryScroller extends StatelessWidget {
  final List<Map<String, dynamic>> categories;
  final String selectedCategory;
  final Function(String value) onChanged;

  const CategoryScroller({
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var cat in categories)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onChanged(cat['name']),
                  child: Chip(
                    backgroundColor: selectedCategory == cat['name']
                        ? AppColors.accent
                        : AppColors.background,
                    label: Text(
                      cat['name'],
                      style: TextStyle(
                        color: selectedCategory == cat['name']
                            ? AppColors.background
                            : AppColors.accent,
                      ),
                    ),
                    shape: StadiumBorder(
                      side: BorderSide(color: AppColors.accent),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class IconSelectorWidget extends StatelessWidget {
  final String selectedIcon;
  final List<Map<String, dynamic>> iconOptions;
  final Function(String value) onChanged;

  const IconSelectorWidget({
    required this.selectedIcon,
    required this.iconOptions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: iconOptions.length,
        separatorBuilder: (_, __) => SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = iconOptions[index];
          final isSelected = item['name'] == selectedIcon;

          return GestureDetector(
            onTap: () => onChanged(item['name']),
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent : AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accent, width: 2),
              ),
              child: Icon(
                item['icon'],
                size: 28,
                color: isSelected ? AppColors.background : AppColors.accent,
              ),
            ),
          );
        },
      ),
    );
  }
}