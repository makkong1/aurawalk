// AuraWalk/Presentation/Views/Stats/StatsView.swift
import SwiftUI
import Charts

struct StatsView: View {
    @State var viewModel: StatsViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#1a1a2e").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // 요약 카드
                        HStack(spacing: 12) {
                            StatCard(title: "총 걸음", value: viewModel.totalSteps.formatted())
                            StatCard(title: "일평균", value: viewModel.averageSteps.formatted())
                        }
                        .padding(.horizontal, 16)

                        // 30일 차트
                        if !viewModel.records.isEmpty {
                            Chart(viewModel.records) { record in
                                BarMark(
                                    x: .value("날짜", record.date, unit: .day),
                                    y: .value("걸음", record.steps)
                                )
                                .foregroundStyle(Color(hex: "#5856d6"))
                            }
                            .frame(height: 180)
                            .padding(.horizontal, 16)
                        }

                        // 레벨업 기록
                        if !viewModel.levelUpHistory.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("레벨업 기록")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                ForEach(viewModel.levelUpHistory.prefix(10)) { history in
                                    HStack {
                                        Text("Lv.\(history.fromLevel) → Lv.\(history.toLevel)")
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text(history.occurredAt.formatted(date: .abbreviated, time: .omitted))
                                            .foregroundColor(.white.opacity(0.5))
                                            .font(.system(size: 13))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                }
                            }
                        }
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("성장 기록")
            .navigationBarTitleDisplayMode(.large)
            .task { @MainActor in
                await viewModel.onAppear()
            }
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
            Text(title).font(.system(size: 13)).foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
