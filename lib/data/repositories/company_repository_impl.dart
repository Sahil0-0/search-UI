import 'package:bonds/data/datasources/company_remote_datasource.dart';
import 'package:bonds/data/models/company_detail_model.dart';
import 'package:bonds/data/models/company_model.dart';
import 'package:bonds/domain/repositories/company_repository.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  final CompanyRemoteDatasource _datasource;

  CompanyRepositoryImpl(this._datasource);

  @override
  Future<List<CompanyBond>> getCompanies() => _datasource.getCompanies();

  @override
  Future<CompanyDetailModel> getCompanyDetails() =>
      _datasource.getCompanyDetails();
}
