import 'package:bonds/data/models/company_detail_model.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_bloc.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_event.dart';
import 'package:bonds/presentation/pages/company_details/bloc/company_details_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class CompanyDetailsPage extends StatelessWidget {
  const CompanyDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: _appBar(context),
      body: BlocBuilder<CompanyDetailsBloc, CompanyDetailsState>(
        builder: (context, state) {
          if (state is CompanyDetailsLoading || state is CompanyDetailsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is CompanyDetailsError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is CompanyDetailsLoaded) {
            return _buildBody(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, CompanyDetailsLoaded state) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                          color: const Color(0xffE5E7EB), width: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.network(state.company.logo!),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.company.companyName ?? '',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.company.description ?? 'No Description',
                    style: const TextStyle(
                        color: Color(0xff6A7282), fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _infoBadge('ISIN: ${state.company.isin ?? ''}',
                          const Color(0xff2563EB)),
                      const SizedBox(width: 8),
                      _infoBadge(state.company.status ?? 'N/A',
                          const Color(0xff059669)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                border: Border(
                    bottom:
                        BorderSide(color: Color(0xffE5E7EB), width: 1)),
              ),
              child: Row(
                children: [
                  _buildTab(context, "ISIN Analysis", 0,
                      state.selectedTabIndex),
                  const SizedBox(width: 24),
                  _buildTab(context, "Pros & Cons", 1,
                      state.selectedTabIndex),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildTabContent(context, state),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _infoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildTabContent(
      BuildContext context, CompanyDetailsLoaded state) {
    if (state.selectedTabIndex == 0) {
      return Column(
        children: [
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "COMPANY FINANCIALS",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xffA3A3A3),
                          letterSpacing: 1.2,
                        ),
                      ),
                      _chartToggle(context, state.selectedChart),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: _buildBarChart(
                    state.selectedChart == 'EBITDA',
                    state.isAnimated,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _card(child: _issuerDetails(state.company)),
        ],
      );
    }

    return _card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                "Pros and Cons",
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xff020617)),
              ),
            ),
            const Text(
              'Pros',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff15803D)),
            ),
            const SizedBox(height: 16),
            if (state.company.prosAndCons?.pros != null)
              ...state.company.prosAndCons!.pros.map(
                (pro) => _prosConsItem(
                    'assets/icons/TickIcon.svg', pro, const Color(0xff364153)),
              ),
            const SizedBox(height: 20),
            const Text(
              'Cons',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xffB45309)),
            ),
            const SizedBox(height: 16),
            if (state.company.prosAndCons?.cons != null)
              ...state.company.prosAndCons!.cons.map(
                (con) => _prosConsItem('assets/icons/ExclaimIcon.svg', con,
                    const Color(0xff64748B)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Colors.grey.withValues(alpha: 0.5), width: 0.5),
      ),
      child: child,
    );
  }

  Widget _prosConsItem(String iconPath, String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(iconPath),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartToggle(BuildContext context, String selectedChart) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xffF5F5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _chartToggleOption(
            context,
            "EBITDA",
            selectedChart,
            const BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            ),
          ),
          _chartToggleOption(
            context,
            "Revenue",
            selectedChart,
            const BorderRadius.only(
              topRight: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartToggleOption(BuildContext context, String label,
      String selectedChart, BorderRadius radius) {
    final isSelected = selectedChart == label;
    return GestureDetector(
      onTap: () =>
          context.read<CompanyDetailsBloc>().add(SelectChartEvent(label)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: radius,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? const Color(0xff171717)
                : const Color(0xff737373),
          ),
        ),
      ),
    );
  }

  Widget _issuerDetails(CompanyDetailModel company) {
    final details = company.issuerDetails!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            border: Border(
              bottom: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.5), width: 0.5),
            ),
          ),
          child: const Text(
            'Issuer Details',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xff020617)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _issuerRow('Issue Name', details.issuerName),
              const SizedBox(height: 30),
              _issuerRow('Type of Issuer', details.typeOfIssuer),
              const SizedBox(height: 30),
              _issuerRow('Sector', details.sector),
              const SizedBox(height: 30),
              _issuerRow('Issuer Nature', details.issuerNature),
              const SizedBox(height: 30),
              _issuerRow(
                  'Corporate Identity Number (CIN)', details.cin),
              const SizedBox(height: 30),
              _issuerRow(
                  'Name of the Lead Manager', details.leadManager),
              const SizedBox(height: 30),
              _issuerRow('Registrar', details.registrar),
              const SizedBox(height: 30),
              _issuerRow(
                  'Name of Debenture Trustee', details.debentureTrustee),
            ],
          ),
        ),
      ],
    );
  }

  Widget _issuerRow(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xff1D4ED8)),
        ),
        const SizedBox(height: 6),
        Text(
          value ?? '',
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xff111827)),
        ),
      ],
    );
  }

  Widget _buildBarChart(bool isEbitda, bool isAnimated) {
    return SizedBox(
      height: 170,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            minY: 0,
            maxY: 3.5,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              drawHorizontalLine: true,
              horizontalInterval: 0.5,
              getDrawingHorizontalLine: (value) {
                if (value == 1 || value == 2 || value == 3) {
                  return const FlLine(
                      color: Color(0xffE5E5E5),
                      strokeWidth: 1,
                      dashArray: null);
                }
                return const FlLine(
                    color: Color(0xffE5E5E5), strokeWidth: 0.5);
              },
            ),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom:
                    BorderSide(color: Color(0xffE5E5E5), width: 1),
                top: BorderSide(color: Color(0xffE5E5E5), width: 0.5),
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 20,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    if (value == 1 || value == 2 || value == 3) {
                      return Text(
                        '₹${value.toInt()}L',
                        style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: Color(0xffA3A3A3)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    const months = [
                      'J', 'F', 'M', 'A', 'M', 'J',
                      'J', 'A', 'S', 'O', 'N', 'D'
                    ];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        months[value.toInt()],
                        style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: Color(0xffA3A3A3)),
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            barGroups: List.generate(12, (index) {
              return BarChartGroupData(
                x: index,
                groupVertically: true,
                barRods: isEbitda
                    ? [
                        BarChartRodData(
                          fromY: 0,
                          toY: isAnimated ? 1 : 0,
                          color: const Color(0xff101828),
                          width: 10,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(2),
                            bottomRight: Radius.circular(2),
                          ),
                        ),
                        BarChartRodData(
                          fromY: 0,
                          toY: isAnimated ? 1.75 : 0,
                          color: const Color(0xff155DFC)
                              .withValues(alpha: 0.2),
                          width: 10,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(2),
                            topRight: Radius.circular(2),
                          ),
                        ),
                      ]
                    : [
                        BarChartRodData(
                          fromY: 0,
                          toY: isAnimated ? 1.75 : 0,
                          color: const Color(0xff155DFC),
                          width: 10,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(2),
                            topRight: Radius.circular(2),
                          ),
                        ),
                      ],
              );
            }),
            extraLinesData: isEbitda
                ? ExtraLinesData(
                    verticalLines: [
                      VerticalLine(
                          x: 4.5,
                          color: Colors.grey,
                          dashArray: [5, 5],
                          strokeWidth: 1),
                    ],
                  )
                : null,
            barTouchData: BarTouchData(enabled: false),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(
      BuildContext context, String title, int index, int selectedTabIndex) {
    final isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () =>
          context.read<CompanyDetailsBloc>().add(SelectTabEvent(index)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? const Color(0xff2563EB)
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? const Color(0xff2563EB)
                : const Color(0xff4A5565),
          ),
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xffF9FAFB),
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border:
                  Border.all(color: const Color(0xffE5E7EB), width: 0.5),
              boxShadow: [
                BoxShadow(
                  color:
                      const Color(0x5258660F).withValues(alpha: 0.06),
                  blurRadius: 5,
                  spreadRadius: 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SvgPicture.asset('assets/icons/ArrowLeft.svg'),
          ),
        ),
      ),
    );
  }
}
