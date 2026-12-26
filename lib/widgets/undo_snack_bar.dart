import 'package:flutter/material.dart';

const undoSnackBarDuration = Duration(seconds: 5);

/// Undo snack bars auto-dismiss; Flutter otherwise keeps action snack bars until closed.
SnackBar undoSnackBar({
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) {
  return SnackBar(
    content: Text(message),
    duration: undoSnackBarDuration,
    persist: false,
    action: SnackBarAction(label: undoLabel, onPressed: onUndo),
  );
}
