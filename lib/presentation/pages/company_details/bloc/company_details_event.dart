import 'package:equatable/equatable.dart';

abstract class CompanyDetailsEvent extends Equatable {
  const CompanyDetailsEvent();

  @override
  List<Object> get props => [];
}

class FetchCompanyDetailsEvent extends CompanyDetailsEvent {
  const FetchCompanyDetailsEvent();
}

class SelectTabEvent extends CompanyDetailsEvent {
  final int index;

  const SelectTabEvent(this.index);

  @override
  List<Object> get props => [index];
}

class SelectChartEvent extends CompanyDetailsEvent {
  final String chart;

  const SelectChartEvent(this.chart);

  @override
  List<Object> get props => [chart];
}
