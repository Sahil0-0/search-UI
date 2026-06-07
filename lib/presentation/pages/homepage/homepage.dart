import 'package:bonds/domain/repositories/company_repository.dart';
import 'package:bonds/domain/usecases/get_company_details_usecase.dart';
import 'package:bonds/presentation/pages/company_details/company_details_page.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_bloc.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_event.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_bloc.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_event.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  void _navigateToDetails(BuildContext context) {
    final repository = context.read<CompanyRepository>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => CompanyDetailsBloc(
            GetCompanyDetailsUseCase(repository),
          )..add(const FetchCompanyDetailsEvent()),
          child: const CompanyDetailsPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xffF3F4F6),
        scrolledUnderElevation: 0,
        title: const Text(
          'Home',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final listMaxHeight =
              (constraints.maxHeight - 122).clamp(0.0, double.infinity);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _searchBar(context),
                const SizedBox(height: 20),
                const Text(
                  'SUGGESTED RESULTS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF99A1AF),
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: listMaxHeight),
                  child: GestureDetector(
                    onTap: () => _navigateToDetails(context),
                    child: _companyList(listMaxHeight),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
    );
    return TextField(
      onChanged: (query) =>
          context.read<CompanyBloc>().add(SearchCompaniesEvent(query)),
      cursorColor: Colors.black,
      cursorHeight: 12,
      cursorWidth: 1,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SvgPicture.asset('assets/icons/MagnifyingGlass.svg'),
        ),
        hintText: 'Search by Issuer Name or ISIN',
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }

  Widget _companyList(double maxHeight) {
    return BlocBuilder<CompanyBloc, CompanyState>(
      builder: (context, state) {
        if (state is CompanyLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CompanyError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        if (state is CompanyLoaded) {
          if (state.filteredCompanies.isEmpty) {
            return const Center(child: Text('No results found.'));
          }
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.only(top: 4),
            height:
                (state.filteredCompanies.length * 70.0).clamp(0, maxHeight),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
            ),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: state.filteredCompanies.length,
              itemBuilder: (context, index) {
                final company = state.filteredCompanies[index];
                final isNotLast = index < state.filteredCompanies.length - 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      border: isNotLast && state.searchQuery.isNotEmpty
                          ? const Border(
                              bottom: BorderSide(
                                  color: Color(0xFFE5E7EB), width: 0.5),
                            )
                          : null,
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      minLeadingWidth: 0,
                      minTileHeight: 0,
                      minVerticalPadding: 0,
                      visualDensity: VisualDensity.compact,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFE5E7EB), width: 0.4),
                        ),
                        child: ClipOval(
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child:
                                Image.network(company.logo, fit: BoxFit.fill),
                          ),
                        ),
                      ),
                      title: RichText(
                        text: TextSpan(
                          children: _highlightText(
                              company.isin, state.searchQuery,
                              isTitle: true),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          children: [
                            RichText(
                              text: TextSpan(
                                children: _highlightText(
                                    company.rating, state.searchQuery,
                                    isTitle: false),
                              ),
                            ),
                            const Text(
                              ' • ',
                              style: TextStyle(
                                  color: Color(0xFF99A1AF), fontSize: 10),
                            ),
                            Expanded(
                              child: RichText(
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: _highlightText(
                                      company.companyName, state.searchQuery,
                                      isTitle: false),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Color(0xff1447E6),
                        size: 10,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  TextStyle _spanStyle({bool isTitle = false}) {
    return TextStyle(
      color: isTitle ? const Color(0xFF1E2939) : const Color(0xFF99A1AF),
      fontSize: isTitle ? 12.0 : 10.0,
      fontWeight: isTitle ? FontWeight.w500 : FontWeight.w400,
    );
  }

  List<InlineSpan> _highlightText(String text, String query,
      {bool isTitle = false}) {
    if (query.isEmpty) {
      return [TextSpan(text: text, style: _spanStyle(isTitle: isTitle))];
    }

    final searchWords = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    final allMatches = <RegExpMatch>[];
    for (final word in searchWords) {
      allMatches.addAll(
          RegExp(RegExp.escape(word), caseSensitive: false).allMatches(text));
    }
    allMatches.sort((a, b) => a.start.compareTo(b.start));

    final spans = <InlineSpan>[];
    int start = 0;

    for (final match in allMatches) {
      if (match.start < start) continue;
      if (match.start > start) {
        spans.add(TextSpan(
            text: text.substring(start, match.start),
            style: _spanStyle(isTitle: isTitle)));
      }
      spans.add(_highlightSpan(text.substring(match.start, match.end),
          isTitle: isTitle));
      start = match.end;
    }

    if (start < text.length) {
      spans.add(TextSpan(
          text: text.substring(start), style: _spanStyle(isTitle: isTitle)));
    }

    return spans;
  }

  InlineSpan _highlightSpan(String text, {bool isTitle = false}) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text, style: _spanStyle(isTitle: isTitle)),
      ),
    );
  }
}
