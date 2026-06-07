import 'package:bonds/data/models/company_detail_model.dart';
import 'package:bonds/data/models/company_model.dart';

abstract class CompanyRepository {
  Future<List<CompanyBond>> getCompanies();
  Future<CompanyDetailModel> getCompanyDetails();
}
