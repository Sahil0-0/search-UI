import 'package:equatable/equatable.dart';

abstract class CompanyDetailsEvent extends Equatable {
  const CompanyDetailsEvent();

  @override
  List<Object> get props => [];
}

class FetchCompanyDetailsEvent extends CompanyDetailsEvent {
  const FetchCompanyDetailsEvent();
}
