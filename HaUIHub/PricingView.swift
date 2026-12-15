import SwiftUI

struct PricingView: View {
    @State private var selectedPlan: PricingPlan?
    @State private var paymentPlan: PricingPlan?
    @State private var shouldShowPayment = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private let buttonBlue = Color(studioHex: "#0610FC")

    var body: some View {
        ScrollViewReader { scroll in
            StudioPage {
                StudioHeader(title: "Plans", description: "Download a starter HTML card, a Tailwind example, or the full studio source.")

                LazyVGrid(columns: [GridItem(typeSize.isAccessibilitySize ? .flexible() : .adaptive(minimum: 245), spacing: 14, alignment: .top)], spacing: 14) {
                    ForEach(PricingPlan.allCases) { plan in
                        planCard(plan)
                    }
                }

                PaymentOptionsView(plan: paymentPlan)
                    .id("payment-options")

                NavigationLink {
                    StudioWebPage(resource: "plans", title: "Plans webpage")
                } label: {
                    Label("Open plans webpage", systemImage: "globe")
                        .font(.headline)
                        .paperCard()
                }
                .buttonStyle(.plain)
            }
            .sheet(item: $selectedPlan, onDismiss: {
                if shouldShowPayment {
                    shouldShowPayment = false
                    scroll.scrollTo("payment-options", anchor: .top)
                }
            }) { plan in
                planReview(plan)
            }
        }
        .navigationTitle("Plans")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(StudioTheme.canvas, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(StudioTheme.paper)
    }

    private func planCard(_ plan: PricingPlan) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Text(plan.name).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
            Text(plan.price).font(.largeTitle.weight(.semibold)).monospacedDigit()
            Divider()

            ForEach(plan.inclusions, id: \.self) { inclusion in
                Label(inclusion, systemImage: "checkmark")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                selectedPlan = plan
            } label: {
                Text(plan == .trial ? "Start free trial" : "Buy \(plan.name)")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 11)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(buttonBlue, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)

            if plan == .trial {
                downloadLinks(plan.downloads)
            }
        }
        .paperCard()
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(plan == .pro ? buttonBlue.opacity(0.55) : .clear, lineWidth: 2)
                .allowsHitTesting(false)
        }
        .environment(\.colorScheme, .light)
        .tint(buttonBlue)
    }

    private func planReview(_ plan: PricingPlan) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(plan.name).font(.largeTitle.bold())
                    Text(plan.price).font(.title2.monospacedDigit())
                    Text(plan == .trial ? "Choose a file to save or share." : "Demo checkout. No payment has been taken.")
                        .foregroundStyle(StudioTheme.section)
                    downloadLinks(plan.downloads)
                    if plan != .trial {
                        Button("Continue to payment options") {
                            paymentPlan = plan
                            shouldShowPayment = true
                            selectedPlan = nil
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .paperCard()
                .frame(maxWidth: 560)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
            .background(StudioTheme.paper.ignoresSafeArea())
            .navigationTitle(plan == .trial ? "Free Trial files" : "Review plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { selectedPlan = nil }
                }
            }
            .tint(buttonBlue)
            .environment(\.colorScheme, .light)
        }
    }

    @ViewBuilder private func downloadLinks(_ downloads: [PlanDownload]) -> some View {
        ForEach(downloads) { download in
            if let url = download.url {
                ShareLink(item: url) {
                    Label(download.label, systemImage: "arrow.down.to.line")
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44, alignment: .leading)
                }
            } else {
                Text("\(download.label) is unavailable.")
                    .font(.footnote)
            }
        }
    }
}
