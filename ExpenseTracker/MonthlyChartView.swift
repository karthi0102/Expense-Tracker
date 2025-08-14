import SwiftUI
import SwiftData
import Charts

// An enum to define our different chart types
enum ChartType: String, CaseIterable {
    case bar = "Bar"
    case pie = "Pie"
    case trend = "Trend"
}

struct MonthlyChartView: View {
    @Query(sort: \Transaction.date) private var allTransactions: [Transaction]
    
    @State private var selectedMonth: Date = .now.startOfMonth()
    @State private var comparisonMonth: Date? = nil
    
    // State to control which chart is shown
    @State private var selectedChartType: ChartType = .bar

    // MARK: - Computed Properties
    
    private var isNextMonthButtonDisabled: Bool {
        selectedMonth >= Date.now.startOfMonth()
    }

    
    private var chartDataForSelectedMonth: [CategoryTotal] {
        let expenses = allTransactions.filter {
            $0.flow == .expense && $0.date.startOfMonth() == selectedMonth
        }
        
        let expensesWithCategory = expenses.filter { $0.category != nil }
        let groupedByCategory = Dictionary(grouping: expensesWithCategory, by: { $0.category! })
        
        return groupedByCategory.map { (category, transactions) in
            let total = transactions.reduce(0) { $0 + $1.amount }
            return CategoryTotal(category: category, total: total)
        }.sorted(by: { $0.total > $1.total })
    }
    
    private var actualComparisonMonth: Date {
        if let customMonth = comparisonMonth { return customMonth }
        return Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? Date()
    }
    
    private var comparisonData: [CategoryComparison] {
        let previousMonthDate = actualComparisonMonth
        
        let previousMonthTotals = allTransactions
            .filter { $0.flow == .expense && $0.date.startOfMonth() == previousMonthDate }
            .reduce(into: [Category: Double]()) { partialResult, transaction in
                if let category = transaction.category {
                    partialResult[category, default: 0] += transaction.amount
                }
            }

        return chartDataForSelectedMonth.map { currentMonthData in
            let currentTotal = currentMonthData.total
            let previousTotal = previousMonthTotals[currentMonthData.category] ?? 0
            var percentageChange: Double? = nil
            if previousTotal > 0 {
                percentageChange = ((currentTotal - previousTotal) / previousTotal) * 100
            }
            return CategoryComparison(
                category: currentMonthData.category,
                percentageChange: percentageChange,
                isNew: previousTotal == 0
            )
        }
    }
    
    private var trendData: [TrendDataPoint] {
        let groupedByMonth = Dictionary(grouping: allTransactions.filter { $0.flow == .expense }) {
            $0.date.startOfMonth()
        }
        return groupedByMonth.map { (month, transactions) in
            let total = transactions.reduce(0) { $0 + $1.amount }
            return TrendDataPoint(month: month, total: total)
        }.sorted(by: { $0.month < $1.month })
    }
    
    private var comparisonTitle: String {
        "Comparison to \(actualComparisonMonth.monthYearString())"
    }
    
    private var uniqueMonths: [Date] {
        let allMonths = Set(allTransactions.map { $0.date.startOfMonth() })
        return Array(allMonths).sorted(by: { $0 > $1 })
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            VStack {
                Picker("Chart Type", selection: $selectedChartType) {
                    ForEach(ChartType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if selectedChartType == .trend {
                    trendChartView()
                } else {
                    monthlyDetailView()
                }
            }
            .navigationTitle("Monthly Analysis")
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private func monthlyDetailView() -> some View {
        VStack {
            monthSelector()
            if chartDataForSelectedMonth.isEmpty {
                ContentUnavailableView("No Expense Data for \(selectedMonth.monthYearString())", systemImage: "chart.bar.xaxis.ascending")
            } else {
                if selectedChartType == .bar {
                    barChartView()
                } else {
                    pieChartView()
                }
                Divider().padding(.vertical)
                comparisonSection()
            }
        }
    }
    
    @ViewBuilder
    private func barChartView() -> some View {
        Text("Spending by Category")
            .font(.headline)
        Chart(chartDataForSelectedMonth) { data in
            BarMark(
                x: .value("Total", data.total),
                y: .value("Category", data.category.name)
            )
            .foregroundStyle(by: .value("Category", data.category.name))
        }
        .chartYAxis { AxisMarks(preset: .extended) }
        .frame(height: 250)
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func pieChartView() -> some View {
        Text("Spending Breakdown")
            .font(.headline)
        Chart(chartDataForSelectedMonth) { data in
            SectorMark(
                angle: .value("Total", data.total),
                innerRadius: .ratio(0.6),
                angularInset: 2
            )
            .foregroundStyle(by: .value("Category", data.category.name))
            .cornerRadius(8)
        }
        .chartLegend(position: .bottom, alignment: .center, spacing: 10)
        .frame(height: 250)
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func trendChartView() -> some View {
        VStack {
            Text("Spending Trend (Last 12 Months)")
                .font(.headline)
                .padding(.top)
            Chart(trendData.suffix(12)) { data in
                LineMark(
                    x: .value("Month", data.month, unit: .month),
                    y: .value("Total Spent", data.total)
                )
                .interpolationMethod(.catmullRom)
                
                PointMark(
                    x: .value("Month", data.month, unit: .month),
                    y: .value("Total Spent", data.total)
                )
                .foregroundStyle(.blue)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) {
                    AxisValueLabel(format: .dateTime.month(.narrow))
                }
            }
            .padding()
            Spacer()
        }
    }
    
    @ViewBuilder
    private func monthSelector() -> some View {
        HStack {
            Button { changeMonth(by: -1) } label: { Image(systemName: "chevron.left") }
            Text(selectedMonth.monthYearString())
                .font(.title2)
                .fontWeight(.semibold)
                .frame(minWidth: 150)
            Button { changeMonth(by: 1) } label: { Image(systemName: "chevron.right") }
                .disabled(isNextMonthButtonDisabled)
        }
        .buttonStyle(.borderless)
        .padding(.bottom)
    }
    
    @ViewBuilder
    private func comparisonSection() -> some View {
        VStack {
            HStack {
                Text(comparisonTitle)
                    .font(.headline)
                Spacer()
                Menu {
                    Button("Default (Previous Month)") { comparisonMonth = nil }
                    Divider()
                    ForEach(uniqueMonths.filter { $0 != selectedMonth }, id: \.self) { month in
                        Button(month.monthYearString()) {
                            comparisonMonth = month
                        }
                    }
                } label: {
                    Image(systemName: "calendar.circle")
                        .font(.title2)
                }
            }
            .padding(.horizontal)
            
            List(comparisonData) { comparison in
                HStack {
                    Image(systemName: comparison.category.iconName)
                                  .font(.callout)
                                  .frame(width: 25, alignment: .center)
                                  .foregroundStyle(.secondary)
                    
                    Text(comparison.category.name)
                        .fontWeight(.medium)
                    Spacer()
                    if comparison.isNew && (comparison.percentageChange == nil) {
                        Text("New")
                            .font(.subheadline)
                            .foregroundStyle(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .clipShape(Capsule())
                    } else if let change = comparison.percentageChange {
                        HStack(spacing: 4) {
                            Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
                            Text("\(change, specifier: "%.1f")%")
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(change >= 0 ? .red : .green)
                    }
                }
            }
            .listStyle(.plain)
        }
    }
    
    // MARK: - Helper Functions
    
    private func changeMonth(by amount: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: amount, to: selectedMonth) {
            selectedMonth = newMonth
        }
    }
}

// MARK: - Helper Structs

private struct CategoryTotal: Identifiable {
    let id = UUID()
    let category: Category
    let total: Double
}

private struct CategoryComparison: Identifiable {
    let id = UUID()
    let category: Category
    let percentageChange: Double?
    let isNew: Bool
}

private struct TrendDataPoint: Identifiable {
    let id = UUID()
    let month: Date
    let total: Double
}
