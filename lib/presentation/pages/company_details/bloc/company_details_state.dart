import 'package:bonds/data/models/company_detail_model.dart';
import 'package:equatable/equatable.dart';

abstract class CompanyDetailsState extends Equatable {
  const CompanyDetailsState();

  @override
  List<Object?> get props => [];
}

class CompanyDetailsInitial extends CompanyDetailsState {
  const CompanyDetailsInitial();
}

class CompanyDetailsLoading extends CompanyDetailsState {
  const CompanyDetailsLoading();
}

class CompanyDetailsLoaded extends CompanyDetailsState {
  final CompanyDetailModel company;
  final int selectedTabIndex;
  final String selectedChart;
  final bool isAnimated;

  const CompanyDetailsLoaded({
    required this.company,
    this.selectedTabIndex = 0,
    this.selectedChart = 'EBITDA',
    this.isAnimated = false,
  });

  CompanyDetailsLoaded copyWith({
    CompanyDetailModel? company,
    int? selectedTabIndex,
    String? selectedChart,
    bool? isAnimated,
  }) {
    return CompanyDetailsLoaded(
      company: company ?? this.company,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      selectedChart: selectedChart ?? this.selectedChart,
      isAnimated: isAnimated ?? this.isAnimated,
    );
  }

  @override
  List<Object?> get props => [company, selectedTabIndex, selectedChart, isAnimated];
}

class CompanyDetailsError extends CompanyDetailsState {
  final String message;

  const CompanyDetailsError(this.message);

  @override
  List<Object> get props => [message];
}
