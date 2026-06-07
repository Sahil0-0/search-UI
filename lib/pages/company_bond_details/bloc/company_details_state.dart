import 'package:bonds/models/company_detail_model.dart';
import 'package:equatable/equatable.dart';

abstract class CompanyDetailsState extends Equatable {
  const CompanyDetailsState();

  @override
  List<Object> get props => [];
}

class CompanyDetailsInitial extends CompanyDetailsState {
  const CompanyDetailsInitial();
}

class CompanyDetailsLoading extends CompanyDetailsState {
  const CompanyDetailsLoading();
}

class CompanyDetailsLoaded extends CompanyDetailsState {
  final CompanyDetailModel company;

  const CompanyDetailsLoaded(this.company);

  @override
  List<Object> get props => [company];
}

class CompanyDetailsError extends CompanyDetailsState {
  final String message;

  const CompanyDetailsError(this.message);

  @override
  List<Object> get props => [message];
}
