import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MrtDataUploader {
  static Future<void> uploadMrtStations() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      // 1. Load the JSON file from assets
      final String response = await rootBundle.loadString('assets/mrtStations.json');
      final List<dynamic> data = json.decode(response);

      print('Starting upload of ${data.length} stations...');

      // 2. Use a WriteBatch for better performance and atomicity
      // Note: Firestore batches have a limit of 500 operations. 
      // If your list is larger than 500, we'll need to split it.
      WriteBatch batch = firestore.batch();
      int count = 0;

      for (var station in data) {
        // Use stn_code as the Document ID to prevent duplicates
        String docId = station['stn_code'].toString().trim();
        
        DocumentReference docRef = firestore.collection('mrtStations').doc(docId);
        
        // We add the data to the batch
        batch.set(docRef, {
          'stn_code': station['stn_code'],
          'mrt_station_english': station['mrt_station_english'],
          'mrt_station_chinese': station['mrt_station_chinese'],
          'mrt_line_english': station['mrt_line_english'],
          'mrt_line_chines': station['mrt_line_chinese'],
          'location': GeoPoint(
            (station['latitude'] as num).toDouble(),
            (station['longitude'] as num).toDouble(),
          ),
        });

        count++;
        
        // Firestore batch limit is 500. Commit every 400 to be safe.
        if (count % 400 == 0) {
          await batch.commit();
          batch = firestore.batch();
          print('Uploaded $count stations...');
        }
      }

      // Commit the remaining items
      await batch.commit();
      print('✅ Success: $count MRT stations uploaded to Firestore!');
      
    } catch (e) {
      print('❌ Error uploading data: $e');
    }
  }
}