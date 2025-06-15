import 'package:flutter/material.dart';

Future<T?> showSelectOptionBottomSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) titleToString,
  required String Function(T) subTitleToString,
}) {
  return showModalBottomSheet<T>(
    context: context,
    builder: (context) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    title: Text(
                      titleToString(item),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(subTitleToString(item)),
                    onTap: () => Navigator.of(context).pop(item),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
