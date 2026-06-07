import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:bonds/models/company_model.dart';
import 'package:bonds/pages/homepage/bloc/company_event.dart';
import 'package:bonds/pages/homepage/bloc/company_state.dart';
import 'package:http/http.dart' as http;

class CompanyBloc extends Bloc<CompanyEvent, CompanyState> {
  final String _apiUrl = 'https://eol122duf9sy4de.m.pipedream.net/';

  CompanyBloc() : super(const CompanyInitial()) {
    on<FetchCompaniesEvent>(_onFetch);
    on<SearchCompaniesEvent>(_onSearch);
  }

  Future<void> _onFetch(
    FetchCompaniesEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(const CompanyLoading());
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final companies = CompanyModel.fromJson(json.decode(response.body)).data;
        emit(CompanyLoaded(
          allCompanies: companies,
          filteredCompanies: List.from(companies),
        ));
      } else {
        emit(const CompanyError('Failed to load data'));
      }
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

    final searchWords = query.toLowerCase().split(' ').where((w) => w.isNotEmpty).toList();
    final filtered = current.allCompanies.where((company) {
      return searchWords.every(
        (word) =>
            company.company_name.toLowerCase().contains(word) ||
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
