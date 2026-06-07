import 'package:bloc/bloc.dart';
import 'package:bonds/domain/usecases/get_companies_usecase.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_event.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_state.dart';

class CompanyBloc extends Bloc<CompanyEvent, CompanyState> {
  final GetCompaniesUseCase _getCompaniesUseCase;

  CompanyBloc(this._getCompaniesUseCase) : super(const CompanyInitial()) {
    on<FetchCompaniesEvent>(_onFetch);
    on<SearchCompaniesEvent>(_onSearch);
  }

  Future<void> _onFetch(
    FetchCompaniesEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(const CompanyLoading());
    try {
      final companies = await _getCompaniesUseCase();
      emit(CompanyLoaded(
        allCompanies: companies,
        filteredCompanies: List.from(companies),
      ));
    } catch (e) {
      emit(CompanyError('Error: $e'));
    }
  }

  void _onSearch(
    SearchCompaniesEvent event,
    Emitter<CompanyState> emit,
  ) {
    final current = state;
    if (current is! CompanyLoaded) return;

    final query = event.query;
    if (query.isEmpty) {
      emit(CompanyLoaded(
        allCompanies: current.allCompanies,
        filteredCompanies: List.from(current.allCompanies),
        searchQuery: '',
      ));
      return;
    }

    final searchWords =
        query.toLowerCase().split(' ').where((w) => w.isNotEmpty).toList();
    final filtered = current.allCompanies.where((company) {
      return searchWords.every(
        (word) =>
            company.companyName.toLowerCase().contains(word) ||
            company.isin.toLowerCase().contains(word) ||
            company.rating.toLowerCase().contains(word),
      );
    }).toList();

    emit(CompanyLoaded(
      allCompanies: current.allCompanies,
      filteredCompanies: filtered,
      searchQuery: query,
    ));
  }
}
