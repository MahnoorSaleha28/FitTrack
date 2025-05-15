import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Future<void> saveNotificationSchedule(TimeOfDay time) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final timeString =
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  await FirebaseFirestore.instance.collection('notifications').doc(user.uid).set({
    'time': timeString,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

Future<TimeOfDay?> getSavedNotificationTime() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return null;

  final doc = await FirebaseFirestore.instance
      .collection('notifications')
      .doc(user.uid)
      .get();

  if (!doc.exists || doc['time'] == null) return null;

  final parts = doc['time'].split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}
