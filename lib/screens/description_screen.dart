import 'package:flutter/material.dart';
import 'package:notes_manager/constants/app_routes.dart';
import 'package:notes_manager/constants/app_themes.dart';
import 'package:notes_manager/database/db_helper.dart';

class DescriptionScreen extends StatefulWidget {
  final Map<String, dynamic> note;

  const DescriptionScreen({required this.note});

  @override
  State<DescriptionScreen> createState() => _DescriptionScreenState();
}

class _DescriptionScreenState extends State<DescriptionScreen> {
  late Map<String, dynamic> currentNote;

  @override
  void initState() {
    super.initState();
    currentNote = widget.note;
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

  void _showDeleteConfirmation() {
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
                await DBHelper.deleteNote(currentNote['id']);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context, true); // Return to home with true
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.appbar,
        title: Text(
          "Note Details",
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      getIconFromString(currentNote['icon']),
                      size: 25,
                      color: AppColors.background,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    currentNote['title'] != null && currentNote['title'].toString().isNotEmpty
                        ? currentNote['title']
                        : "Untitled",
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.appbar, width: 1),
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.cards,
                ),
                child: Text(
                  currentNote['body'] != null && currentNote['body'].toString().isNotEmpty
                      ? currentNote['body']
                      : "No description",
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
              SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          AppRoutes.editNote,
                          arguments: currentNote,
                        );
                        if (result == true) {
                          Navigator.pop(context, true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: AppColors.background,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.edit, size: 18),
                      label: Text(
                        "Edit",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showDeleteConfirmation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: AppColors.background,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.delete, size: 18),
                      label: Text(
                        "Delete",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}