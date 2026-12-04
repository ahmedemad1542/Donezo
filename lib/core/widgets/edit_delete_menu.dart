import 'package:flutter/material.dart';

enum _MenuAction { edit, delete }

class EditDeleteMenu extends StatelessWidget {
  const EditDeleteMenu({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_MenuAction>(
      onSelected: (action) {
        switch (action) {
          case _MenuAction.edit:
            onEdit();
          case _MenuAction.delete:
            onDelete();
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem<_MenuAction>(
          value: _MenuAction.edit,
          child: Text('Edit'),
        ),
        PopupMenuItem<_MenuAction>(
          value: _MenuAction.delete,
          child: Text('Delete'),
        ),
      ],
    );
  }
}
