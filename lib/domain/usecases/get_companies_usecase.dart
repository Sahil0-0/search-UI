import 'package:bonds/data/models/company_model.dart';
import 'package:bonds/domain/repositories/company_repository.dart';

class GetCompaniesUseCase {
  final CompanyRepository _repository;

  GetCompaniesUseCase(this._repository);

  Future<List<CompanyBond>> call() => _repository.getCompanies();
}
