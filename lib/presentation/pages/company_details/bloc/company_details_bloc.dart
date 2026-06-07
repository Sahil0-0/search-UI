import 'package:bloc/bloc.dart';
import 'package:bonds/domain/usecases/get_company_details_usecase.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_event.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_state.dart';

class CompanyDetailsBloc
    extends Bloc<CompanyDetailsEvent, CompanyDetailsState> {
  final GetCompanyDetailsUseCase _getCompanyDetailsUseCase;

  CompanyDetailsBloc(this._getCompanyDetailsUseCase)
      : super(const CompanyDetailsInitial()) {
    on<FetchCompanyDetailsEvent>(_onFetch);
    on<SelectTabEvent>(_onSelectTab);
    on<SelectChartEvent>(_onSelectChart);
  }

  Future<void> _onFetch(
    FetchCompanyDetailsEvent event,
    Emitter<CompanyDetailsState> emit,
  ) async {
    emit(const CompanyDetailsLoading());
    try {
      final company = await _getCompanyDetailsUseCase();
      emit(CompanyDetailsLoaded(company: company));
      await Future.delayed(const Duration(milliseconds: 1300));
      if (state is CompanyDetailsLoaded) {
        emit((state as CompanyDetailsLoaded).copyWith(isAnimated: true));
      }
    } catch (e) {
      emit(CompanyDetailsError('Error: $e'));
    }
  }

  void _onSelectTab(
    SelectTabEvent event,
    Emitter<CompanyDetailsState> emit,
  ) {
    final current = state;
    if (current is! CompanyDetailsLoaded) return;
    emit(current.copyWith(selectedTabIndex: event.index));
  }

  void _onSelectChart(
    SelectChartEvent event,
    Emitter<CompanyDetailsState> emit,
  ) {
    final current = state;
    if (current is! CompanyDetailsLoaded) return;
    emit(current.copyWith(selectedChart: event.chart));
  }
}
