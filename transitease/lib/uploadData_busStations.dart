import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BusDataUploader {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Main function to trigger the merged data upload
  static Future<void> uploadAllBusData() async {
    await uploadBusServices();
  }

  /// Uploads the merged busServices.json to the 'busStop' collection
  static Future<void> uploadBusServices() async {
    try {
      print('Reading busServices.json...');
      // Load the merged file you just created
      final String response = await rootBundle.loadString('assets/busServices.json');
      final data = json.decode(response);
      final List<dynamic> stops = data['value'];

      print('Uploading ${stops.length} merged bus stops with services...');
      WriteBatch batch = _db.batch();
      int count = 0;

      for (var stop in stops) {
        // Use BusStopCode as the unique Document ID to keep it clean
        var docRef = _db.collection('busService').doc(stop['BusStopCode']);
        
        batch.set(docRef, {
          'bus_stop_code': stop['BusStopCode'],
          'road_name': stop['RoadName'],
          'description': stop['Description'],
          'location': GeoPoint(stop['Latitude'], stop['Longitude']),
          'search_key': stop['Description'].toString().toLowerCase(),
          // This adds the list of bus numbers to the same document
          'services': List<String>.from(stop['services']), 
        });

        count++;
        // Firestore batch limit is 500; 400 is a safe threshold
        if (count % 400 == 0) {
          await batch.commit();
          batch = _db.batch();
          print('Progress: $count stops uploaded...');
        }
      }
      
      await batch.commit();
      print('✅ Success: All merged bus data uploaded to "busStop" collection.');
    } catch (e) {
      print('❌ Error uploading merged data: $e');
    }
  }
}