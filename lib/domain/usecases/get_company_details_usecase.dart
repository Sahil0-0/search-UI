import 'package:bonds/data/models/company_detail_model.dart';
import 'package:bonds/domain/repositories/company_repository.dart';

class GetCompanyDetailsUseCase {
  final CompanyRepository _repository;

  GetCompanyDetailsUseCase(this._repository);

  Future<CompanyDetailModel> call() => _repository.getCompanyDetails();
}
