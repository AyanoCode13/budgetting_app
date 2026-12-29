import SwiftUI
import WidgetKit

private let widgetGroupId = "group.com.budgeting.budgetPlanner"

struct LeftToSpendProvider: TimelineProvider {
  func placeholder(in context: Context) -> LeftToSpendEntry {
    LeftToSpendEntry(
      date: Date(),
      label: "Left to spend",
      amount: "—",
      month: ""
    )
  }

  func getSnapshot(in context: Context, completion: @escaping (LeftToSpendEntry) -> Void) {
    completion(currentEntry(isPreview: context.isPreview))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<LeftToSpendEntry>) -> Void) {
    let entry = currentEntry(isPreview: false)
    completion(Timeline(entries: [entry], policy: .atEnd))
  }

  private func currentEntry(isPreview: Bool) -> LeftToSpendEntry {
    let data = UserDefaults(suiteName: widgetGroupId)
    let label = data?.string(forKey: "left_to_spend_label") ?? ""
    let amount = data?.string(forKey: "left_to_spend_amount") ?? ""
    let month = data?.string(forKey: "left_to_spend_month") ?? ""

    return LeftToSpendEntry(
      date: Date(),
      label: label.isEmpty ? "Left to spend" : label,
      amount: amount.isEmpty ? (isPreview ? "€0.00" : "—") : amount,
      month: month
    )
  }
}

struct LeftToSpendEntry: TimelineEntry {
  let date: Date
  let label: String
  let amount: String
  let month: String
}

struct LeftToSpendWidgetView: View {
  var entry: LeftToSpendEntry

  private let brand = Color(red: 31 / 255, green: 111 / 255, blue: 95 / 255)

  var body: some View {
    Group {
      if #available(iOSApplicationExtension 17.0, *) {
        content
          .containerBackground(for: .widget) { brand }
      } else {
        content
          .background(brand)
      }
    }
    .widgetURL(URL(string: "budgetingapp://home"))
  }

  private var content: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(entry.label)
        .font(.caption)
        .foregroundColor(Color.white.opacity(0.7))
      Text(entry.amount)
        .font(.title2)
        .bold()
        .foregroundColor(.white)
        .minimumScaleFactor(0.6)
        .lineLimit(1)
      if !entry.month.isEmpty {
        Text(entry.month)
          .font(.caption2)
          .foregroundColor(Color.white.opacity(0.6))
      }
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .padding()
  }
}

@main
struct LeftToSpendWidget: Widget {
  let kind: String = "LeftToSpendWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: LeftToSpendProvider()) { entry in
      LeftToSpendWidgetView(entry: entry)
    }
    .configurationDisplayName("Left to spend")
    .description("Shows how much is left to spend this month.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}

struct LeftToSpendWidget_Previews: PreviewProvider {
  static var previews: some View {
    LeftToSpendWidgetView(
      entry: LeftToSpendEntry(
        date: Date(),
        label: "Left to spend",
        amount: "€1,240.00",
        month: "March 2026"
      )
    )
    .previewContext(WidgetPreviewContext(family: .systemSmall))
  }
}
