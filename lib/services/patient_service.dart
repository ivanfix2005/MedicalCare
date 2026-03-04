import 'dart:convert';
import 'package:medical_care_app/models/patient.dart';
import 'package:medical_care_app/services/api_service.dart';

class PatientService {
  static final PatientService _instance = PatientService._internal();
  factory PatientService() => _instance;
  PatientService._internal();

  final ApiService _apiService = ApiService();

  Future<List<Patient>> getPatients() async {
    try {
      final response = await _apiService.get('/patients');
      final List<dynamic> data = response.data;
      return data.map((json) => Patient.fromJson(json)).toList();
    } catch (e) {
      print('Error getting patients: $e');
      rethrow;
    }
  }

  Future<Patient> getPatientById(String id) async {
    try {
      final response = await _apiService.get('/patients/$id');
      return Patient.fromJson(response.data);
    } catch (e) {
      print('Error getting patient: $e');
      rethrow;
    }
  }

  Future<Patient> createPatient(Map<String, dynamic> patientData) async {
    try {
      final response = await _apiService.post('/patients', data: patientData);
      return Patient.fromJson(response.data);
    } catch (e) {
      print('Error creating patient: $e');
      rethrow;
    }
  }

  Future<Patient> updatePatient(String id, Map<String, dynamic> patientData) async {
    try {
      final response = await _apiService.put('/patients/$id', data: patientData);
      return Patient.fromJson(response.data);
    } catch (e) {
      print('Error updating patient: $e');
      rethrow;
    }
  }

  Future<void> deletePatient(String id) async {
    try {
      await _apiService.delete('/patients/$id');
    } catch (e) {
      print('Error deleting patient: $e');
      rethrow;
    }
  }

  Future<int> getPatientsCount() async {
    try {
      final response = await _apiService.get('/patients/count');
      return response.data['count'];
    } catch (e) {
      print('Error getting patients count: $e');
      rethrow;
    }
  }
}