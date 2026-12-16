// File purpose: Loads dashboard totals and claim lists, including loading and error states.

import 'package:flutter/foundation.dart';

import '../models/claim.dart';
import '../services/api_client.dart';
import '../services/claim_service.dart';

// Defines the claims provider used in this part of the app.
class ClaimsProvider extends ChangeNotifier {
  ClaimsProvider(ApiClient client) : service = ClaimService(client);
  final ClaimService service;

  DashboardData? dashboard;
  List<ClaimSummary> claims = const [];
  bool busy = false;
  String? error;

  // Fetch dashboard counts and recent claims, including loading and error states.
  Future<void> loadDashboard() async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      dashboard = await service.dashboard();
    } catch (exception) {
      error = readableApiError(exception);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  // Fetch the visible claims using the selected search and status filters.
  Future<void> loadClaims({String? search, String? status}) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      claims = await service.list(search: search, status: status);
    } catch (exception) {
      error = readableApiError(exception);
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
