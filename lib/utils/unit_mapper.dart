import 'package:cloud_firestore/cloud_firestore.dart';

Map<String, dynamic> roomFromUnitDoc(
    QueryDocumentSnapshot doc,
    ) {
  return {
    "docId": doc.id, // 🔑 Firestore document ID
    ...doc.data() as Map<String, dynamic>,
  };
}
