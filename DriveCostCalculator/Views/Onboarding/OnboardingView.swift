import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var currentStep = 0

    // 車両設定
    @State private var vehicleClass: VehicleClass = .standard
    @State private var fuelEfficiency: String = "15.0"
    @State private var fuelType: FuelType = .regular
    @State private var gasPrice: String = "170"
    @State private var hasETC: Bool = true

    private let totalSteps = 3

    var body: some View {
        VStack(spacing: 0) {
            // Progress indicator
            ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                .tint(.blue)
                .padding(.horizontal)
                .padding(.top)

            Text("ステップ \(currentStep + 1) / \(totalSteps)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            TabView(selection: $currentStep) {
                step1VehicleType.tag(0)
                step2Fuel.tag(1)
                step3ETC.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentStep)

            // Navigation buttons
            HStack {
                if currentStep > 0 {
                    Button("戻る") {
                        currentStep -= 1
                    }
                    .foregroundStyle(.secondary)
                }

                Spacer()

                if currentStep < totalSteps - 1 {
                    Button("次へ") {
                        currentStep += 1
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("完了") {
                        completeOnboarding()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
    }

    // MARK: - Step 1: Vehicle Type

    private var step1VehicleType: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "car.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)

            Text("車種を選択")
                .font(.title)
                .fontWeight(.bold)

            Text("高速道路料金の計算に使用します")
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                ForEach(VehicleClass.allCases, id: \.self) { vc in
                    Button(action: { vehicleClass = vc }) {
                        HStack {
                            Text(vc.rawValue)
                                .foregroundStyle(.primary)
                            Spacer()
                            if vehicleClass == vc {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding()
                        .background(vehicleClass == vc ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding()
    }

    // MARK: - Step 2: Fuel

    private var step2Fuel: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "fuelpump.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            Text("燃料情報を入力")
                .font(.title)
                .fontWeight(.bold)

            Text("ガソリン代の計算に使用します")
                .foregroundStyle(.secondary)

            VStack(spacing: 16) {
                // 燃料タイプ
                VStack(alignment: .leading, spacing: 8) {
                    Text("燃料タイプ")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Picker("燃料タイプ", selection: $fuelType) {
                        ForEach(FuelType.allCases, id: \.self) { ft in
                            Text(ft.rawValue).tag(ft)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // 燃費
                VStack(alignment: .leading, spacing: 8) {
                    Text("燃費")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack {
                        TextField("15.0", text: $fuelEfficiency)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 100)
                        Text("km/L")
                            .foregroundStyle(.secondary)
                    }
                }

                // ガソリン単価
                VStack(alignment: .leading, spacing: 8) {
                    Text("ガソリン単価")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack {
                        TextField("170", text: $gasPrice)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 100)
                        Text("円/L")
                            .foregroundStyle(.secondary)
                    }

                    Text("参考：全国平均 レギュラー ¥170")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding()
    }

    // MARK: - Step 3: ETC

    private var step3ETC: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "wave.3.right")
                .font(.system(size: 60))
                .foregroundStyle(.green)

            Text("ETCを利用しますか？")
                .font(.title)
                .fontWeight(.bold)

            Text("ETCを利用する場合、割引料金が自動適用されます")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 8) {
                Button(action: { hasETC = true }) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("ETC利用あり")
                                .foregroundStyle(.primary)
                                .fontWeight(.medium)
                            Text("深夜・休日・平日朝夕割引が自動適用")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if hasETC {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding()
                    .background(hasETC ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button(action: { hasETC = false }) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("ETC利用なし")
                                .foregroundStyle(.primary)
                                .fontWeight(.medium)
                            Text("通常料金で計算します")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if !hasETC {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding()
                    .background(!hasETC ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(.horizontal)

            Spacer()

            VStack(spacing: 8) {
                Image(systemName: "hand.tap.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
                Text("セットアップ完了後は\n「記録開始」をタップするだけ！")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Complete

    private func completeOnboarding() {
        let vehicle = VehicleProfile(
            vehicleClass: vehicleClass,
            fuelEfficiency: Double(fuelEfficiency) ?? 15.0,
            fuelType: fuelType,
            gasPricePerLiter: Double(gasPrice) ?? 170.0,
            hasETC: hasETC,
            isDefault: true
        )
        modelContext.insert(vehicle)
        try? modelContext.save()

        // 通知権限のリクエスト
        NotificationManager().requestPermission()

        hasCompletedOnboarding = true
    }
}
