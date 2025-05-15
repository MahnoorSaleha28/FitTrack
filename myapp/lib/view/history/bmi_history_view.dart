// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
//
// class BMIHistoryView extends StatelessWidget {
//   const BMIHistoryView({super.key});
//
//   String getHealthTip(String category) {
//     switch (category.toLowerCase()) {
//       case 'underweight':
//         return 'Increase calorie intake and do strength training.';
//       case 'normal':
//         return 'Great! Stay active and eat balanced meals.';
//       case 'overweight':
//         return 'Do regular cardio and eat mindfully.';
//       case 'obese':
//         return 'Consult a doctor and take small steps regularly.';
//       default:
//         return 'Maintain a healthy lifestyle.';
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<User?>(
//       stream: FirebaseAuth.instance.authStateChanges(),
//       builder: (context, authSnapshot) {
//         final user = authSnapshot.data;
//
//         if (authSnapshot.connectionState == ConnectionState.waiting) {
//           return const Scaffold(
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }
//
//         if (user == null) {
//           return const Scaffold(
//             body: Center(child: Text('Please login to view your BMI history')),
//           );
//         }
//
//         final historyRef = FirebaseFirestore.instance
//             .collection('bmi_history')
//             .where('uid', isEqualTo: user.uid)
//             .orderBy('timestamp', descending: true);
//
//         return Scaffold(
//           extendBodyBehindAppBar: true,
//           appBar: AppBar(title: const Text('BMI History')),
//           body: StreamBuilder<QuerySnapshot>(
//             stream: historyRef.snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.hasError) {
//                 return Center(child: Text('Error: ${snapshot.error}'));
//               }
//
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//
//               if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                 return const Center(child: Text('No BMI records found.'));
//               }
//
//               // Group documents by date string (yyyy-MM-dd)
//               final Map<String, List<QueryDocumentSnapshot>> groupedByDate = {};
//
//               for (var doc in snapshot.data!.docs) {
//                 final data = doc.data()! as Map<String, dynamic>;
//                 final timestamp = (data['timestamp'] as Timestamp).toDate();
//                 final dateKey = DateFormat('yyyy-MM-dd').format(timestamp);
//
//                 if (!groupedByDate.containsKey(dateKey)) {
//                   groupedByDate[dateKey] = [];
//                 }
//                 groupedByDate[dateKey]!.add(doc);
//               }
//
//               final sortedDateKeys = groupedByDate.keys.toList()
//                 ..sort((a, b) => b.compareTo(a)); // descending order
//
//               return ListView(
//                 padding: const EdgeInsets.only(top: 99, bottom: 56),
//                 children: [
//                   for (final dateKey in sortedDateKeys) ...[
//                     // Date Heading
//                     Padding(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 12, vertical: 8),
//                       child: Text(
//                         DateFormat('EEEE, MMM d, yyyy')
//                             .format(DateTime.parse(dateKey)),
//                         style: const TextStyle(
//                             fontSize: 18, fontWeight: FontWeight.bold),
//                       ),
//                     ),
//
//                     // List BMI records under this date
//                     ...groupedByDate[dateKey]!.map((doc) {
//                       try {
//                         final data = doc.data()! as Map<String, dynamic>;
//                         final docId = doc.id;
//                         final bmi = data['bmi'] ?? 0.0;
//                         final timestamp = (data['timestamp'] as Timestamp).toDate();
//                         final category = data['resultText'] ?? '';
//                         final isFavorite = data['favorite'] ?? false;
//                         final tip = getHealthTip(category);
//
//                         return Card(
//                           margin: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 6),
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(
//                                 vertical: 8, horizontal: 12),
//                             child: Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 // Left side: BMI info
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         'BMI: ${bmi.toStringAsFixed(2)}',
//                                         style: const TextStyle(
//                                             fontWeight: FontWeight.bold),
//                                       ),
//                                       Text(
//                                         'Time: ${DateFormat('hh:mm a').format(timestamp)}',
//                                       ),
//                                       Text(
//                                         'Category: $category',
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         'Tip: $tip',
//                                         style: const TextStyle(
//                                             fontSize: 12, color: Colors.grey),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//
//                                 // Right side: Favorite & Delete buttons
//                                 SizedBox(
//                                   width: 60,
//                                   child: Column(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       IconButton(
//                                         icon: Icon(
//                                           isFavorite
//                                               ? Icons.favorite
//                                               : Icons.favorite_border,
//                                           color: isFavorite
//                                               ? Colors.red
//                                               : Colors.grey,
//                                         ),
//                                         onPressed: () {
//                                           FirebaseFirestore.instance
//                                               .collection('bmi_history')
//                                               .doc(docId)
//                                               .update({'favorite': !isFavorite});
//                                         },
//                                       ),
//                                       IconButton(
//                                         icon:
//                                         const Icon(Icons.delete, size: 20),
//                                         onPressed: () {
//                                           FirebaseFirestore.instance
//                                               .collection('bmi_history')
//                                               .doc(docId)
//                                               .delete();
//                                         },
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       } catch (e) {
//                         return const ListTile(
//                           title: Text('Invalid BMI record'),
//                           subtitle: Text('Please check your data.'),
//                         );
//                       }
//                     }),
//                   ]
//                 ],
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BMIHistoryView extends StatelessWidget {
  const BMIHistoryView({super.key});

  String getHealthTip(String category) {
    switch (category.toLowerCase()) {
      case 'underweight':
        return 'Increase calorie intake and do strength training.';
      case 'normal':
        return 'Great! Stay active and eat balanced meals.';
      case 'overweight':
        return 'Do regular cardio and eat mindfully.';
      case 'obese':
        return 'Consult a doctor and take small steps regularly.';
      default:
        return 'Maintain a healthy lifestyle.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;

        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Please login to view your BMI history')),
          );
        }

        final historyRef = FirebaseFirestore.instance
            .collection('bmi_history')
            .where('uid', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true);

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(title: const Text('BMI History')),
          body: StreamBuilder<QuerySnapshot>(
            stream: historyRef.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No BMI records found.'));
              }

              // Group documents by date string (yyyy-MM-dd)
              final Map<String, List<QueryDocumentSnapshot>> groupedByDate = {};

              for (var doc in snapshot.data!.docs) {
                final data = doc.data()! as Map<String, dynamic>;
                final timestamp = (data['timestamp'] as Timestamp).toDate();
                final dateKey = DateFormat('yyyy-MM-dd').format(timestamp);

                if (!groupedByDate.containsKey(dateKey)) {
                  groupedByDate[dateKey] = [];
                }
                groupedByDate[dateKey]!.add(doc);
              }

              final sortedDateKeys = groupedByDate.keys.toList()
                ..sort((a, b) => b.compareTo(a)); // descending order

              return ListView(
                padding: const EdgeInsets.only(top: 99, bottom: 56),
                children: [
                  for (final dateKey in sortedDateKeys) ...[
                    // Date Heading
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Text(
                        DateFormat('EEEE, MMM d, yyyy')
                            .format(DateTime.parse(dateKey)),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),

                    // List BMI records under this date
                    ...groupedByDate[dateKey]!.map((doc) {
                      try {
                        final data = doc.data()! as Map<String, dynamic>;
                        final docId = doc.id;
                        final bmi = data['bmi'] ?? 0.0;
                        final timestamp =
                        (data['timestamp'] as Timestamp).toDate();
                        final category = data['resultText'] ?? '';
                        final isFavorite = data['favorite'] ?? false;
                        final tip = getHealthTip(category);

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left side: BMI info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'BMI: ${bmi.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        'Time: ${DateFormat('hh:mm a').format(timestamp)}',
                                      ),
                                      Text(
                                        'Category: $category',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Tip: $tip',
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),

                                // Right side: Favorite & Delete buttons
                                SizedBox(
                                  width: 60,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFavorite
                                              ? Colors.red
                                              : Colors.grey,
                                        ),
                                        onPressed: () {
                                          FirebaseFirestore.instance
                                              .collection('bmi_history')
                                              .doc(docId)
                                              .update({'favorite': !isFavorite});
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, size: 20),
                                        onPressed: () {
                                          FirebaseFirestore.instance
                                              .collection('bmi_history')
                                              .doc(docId)
                                              .delete();
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      } catch (e) {
                        return const ListTile(
                          title: Text('Invalid BMI record'),
                          subtitle: Text('Please check your data.'),
                        );
                      }
                    }),
                  ]
                ],
              );
            },
          ),
        );
      },
    );
  }
}
