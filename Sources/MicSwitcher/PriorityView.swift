import SwiftUI

struct PriorityView: View {
    @ObservedObject var switcher: Switcher

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Drag to reorder. The highest connected device is used.")
                .font(.callout)
                .foregroundStyle(.secondary)

            List {
                ForEach(Array(switcher.priority.enumerated()), id: \.element.id) { index, entry in
                    HStack(spacing: 8) {
                        Text("\(index + 1).")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(width: 22, alignment: .trailing)
                        Circle()
                            .fill(switcher.isConnected(entry) ? Color.green : Color.secondary.opacity(0.4))
                            .frame(width: 7, height: 7)
                            .help(switcher.isConnected(entry) ? "Connected" : "Not connected")
                        Text(entry.name)
                        Spacer()
                        if !switcher.isConnected(entry) {
                            Button {
                                switcher.priority.removeAll { $0.uid == entry.uid }
                            } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)
                            .help("Forget this device")
                        }
                    }
                    .padding(.vertical, 2)
                }
                .onMove { from, to in
                    switcher.priority.move(fromOffsets: from, toOffset: to)
                    switcher.apply()
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
        .padding()
        .frame(minWidth: 360, minHeight: 300)
    }
}
