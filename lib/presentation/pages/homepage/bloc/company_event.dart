import 'package:equatable/equatable.dart';

abstract class CompanyEvent extends Equatable {
  const CompanyEvent();

  @override
  List<Object> get props => [];
}

class FetchCompaniesEvent extends CompanyEvent {
  const FetchCompaniesEvent();
}

class SearchCompaniesEvent extends CompanyEvent {
  final String query;

  const SearchCompaniesEvent(this.query);

  @override
  List<Object> get props => [query];
}
