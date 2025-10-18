// lib/providers/company_profile_provider.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CompanyProfileProvider extends ChangeNotifier {
  final SupabaseClient _sb = Supabase.instance.client;

  bool _isLoading = false;
  String? _error;
  String? _createdId;
  String? _createdOwnerId;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get createdId => _createdId;
  String? get createdOwnerId => _createdOwnerId;

  void _begin() {
    _isLoading = true;
    _error = null;
    _createdId = null;
    _createdOwnerId = null;
    notifyListeners();
  }

  void _end({String? id, String? ownerId, String? error}) {
    _isLoading = false;
    _createdId = id;
    _createdOwnerId = ownerId;
    _error = error;
    notifyListeners();
  }

  /// Create a company profile row, then (optionally) set its password via RPC.
  /// Works even if no user is signed in (RLS allows anon insert per your schema).
  Future<bool> createCompanyProfile({
    required String companyName,
    required String ownerName,
    required String contact,
    required String email,
    String?  password,               // <- nullable: if null/empty, no password is set
    required String type,            // Distributor/Wholesaler/Retailer/Manufacturer
    required String subscription,    // Monthly/Quarterly/Yearly
    required num price,
    required num annualPrice,
    required DateTime subscriptionDate,
    required DateTime expiryDate,
  }) async {
    _begin();
    try {
      final user = _sb.auth.currentUser; // may be null

      // DATE columns -> send 'YYYY-MM-DD'
      String d(DateTime dt) => dt.toIso8601String().substring(0, 10);

      final payload = <String, dynamic>{
        'company_name'      : companyName,
        'owner_name'        : ownerName,
        'contact'           : contact,
        'email'             : email,                  // keep original case; DB has email_lower
        'company_kind'      : type.toLowerCase(),
        'subscription'      : subscription.toLowerCase(),
        'price'             : price,
        'annual_price'      : annualPrice,
        'subscription_date' : d(subscriptionDate),
        'expiry_date'       : d(expiryDate),
      };

      // If an admin is logged in, record who created it
      if (user != null) {
        payload['admin_user_id'] = user.id;
      }

      // Insert and fetch the ids back
      final row = await _sb
          .from('company_profiles')
          .insert(payload)
          .select('id, owner_id')
          .single();

      final String? newId = row['id'] as String?;
      final String? newOwnerId = row['owner_id'] as String?;

      // If a password is supplied, set it via RPC (bcrypt inside DB)
      if (password != null && password.isNotEmpty) {
        await _sb.rpc('set_company_password', params: {
          'p_email'   : email,       // RPC uses lower() internally
          'p_password': password,
        });
      }

      _end(id: newId, ownerId: newOwnerId);
      return true;
    } on PostgrestException catch (e) {
      _end(error: e.message);
      return false;
    } catch (e) {
      _end(error: e.toString());
      return false;
    }
  }
}
