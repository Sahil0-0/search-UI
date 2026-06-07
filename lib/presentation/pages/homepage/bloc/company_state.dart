import 'package:bonds/data/models/company_model.dart';
import 'package:equatable/equatable.dart';

abstract class CompanyState extends Equatable {
  const CompanyState();

  @override
  List<Object> get props => [];
}

class CompanyInitial extends CompanyState {
  const CompanyInitial();
}

class CompanyLoading extends CompanyState {
  const CompanyLoading();
}

class CompanyLoaded extends CompanyState {
  final List<CompanyBond> allCompanies;
  final List<CompanyBond> filteredCompanies;
  final String searchQuery;

  const CompanyLoaded({
    required this.allCompanies,
    required this.filteredCompanies,
    this.searchQuery = '',
  });

  @override
  List<Object> get props => [filteredCompanies, searchQuery];
}

class CompanyError extends CompanyState {
  final String message;

  const CompanyError(this.message);

  @override
  List<Object> get props => [message];
}
