import SwiftUI
import UniformTypeIdentifiers

/// Inline pill label rendered before the first tab in a group.
struct TabGroupHeaderView: View {
    let group: TabGroup
    let tabCount: Int
    let appearance: BonsplitConfiguration.Appearance
    let onToggleCollapse: (UUID) -> Void
    let onRename: (UUID) -> Void
    let onDelete: (UUID) -> Void
    let onChangeColor: (UUID, String) -> Void
    /// Called when a tab is dropped on this group pill. Returns true if handled.
    let onTabDrop: (UUID) -> Bool

    @State private var isDropTargeted = false

    private var groupColor: Color {
        guard let nsColor = NSColor(tabGroupHex: group.colorHex) else {
            return Color.accentColor
        }
        return Color(nsColor: nsColor)
    }

    private static let colorPalette: [(nameKey: String, defaultName: String, hex: String)] = [
        ("group.color.indigo", "Indigo", "4F46E5"),
        ("group.color.red", "Red", "DC2626"),
        ("group.color.green", "Green", "059669"),
        ("group.color.amber", "Amber", "D97706"),
        ("group.color.purple", "Purple", "7C3AED"),
        ("group.color.pink", "Pink", "DB2777"),
        ("group.color.cyan", "Cyan", "0891B2"),
        ("group.color.slate", "Slate", "475569"),
    ]

    private static func loc(_ key: String, default value: String) -> String {
        Bundle.module.localizedString(forKey: key, value: value, table: nil)
    }

    static func colorSwatchImage(hex: String, isSelected: Bool) -> NSImage {
        let size = NSSize(width: 14, height: 14)
        let image = NSImage(size: size, flipped: false) { rect in
            let color = NSColor(tabGroupHex: hex) ?? .gray
            color.setFill()
            NSBezierPath(ovalIn: rect.insetBy(dx: 1, dy: 1)).fill()
            if isSelected {
                NSColor.white.setStroke()
                let checkRect = rect.insetBy(dx: 3, dy: 3)
                let check = NSBezierPath()
                check.move(to: NSPoint(x: checkRect.minX + 1, y: checkRect.midY))
                check.line(to: NSPoint(x: checkRect.midX - 1, y: checkRect.minY + 1))
                check.line(to: NSPoint(x: checkRect.maxX - 1, y: checkRect.maxY - 1))
                check.lineWidth = 1.5
                check.stroke()
            }
            return true
        }
        image.isTemplate = false
        return image
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: group.isCollapsed ? "chevron.right" : "chevron.down")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(TabBarColors.inactiveText(for: appearance).opacity(0.6))
                .frame(width: 8)

            Circle()
                .fill(groupColor)
                .frame(width: 8, height: 8)

            Text(group.name)
                .font(.system(size: TabBarMetrics.titleFontSize, weight: .medium))
                .lineLimit(1)
                .foregroundStyle(TabBarColors.inactiveText(for: appearance))

            if group.isCollapsed {
                Text("(\(tabCount))")
                    .font(.system(size: TabBarMetrics.titleFontSize - 1))
                    .foregroundStyle(TabBarColors.inactiveText(for: appearance).opacity(0.6))
            }
        }
        .padding(.horizontal, 8)
        .frame(height: TabBarMetrics.tabHeight)
        .fixedSize(horizontal: true, vertical: false)
        .contentShape(Rectangle())
        .onTapGesture {
            onToggleCollapse(group.id)
        }
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(isDropTargeted ? groupColor.opacity(0.3) : .clear)
        )
        .onDrop(of: [.tabTransfer], isTargeted: $isDropTargeted) { providers in
            // Decode the dropped tab ID from the pasteboard
            guard let item = providers.first else { return false }
            let type = NSPasteboard.PasteboardType(UTType.tabTransfer.identifier)
            if let data = NSPasteboard(name: .drag).data(forType: type),
               let transfer = try? JSONDecoder().decode(TabTransferData.self, from: data) {
                return onTabDrop(transfer.tab.id)
            }
            return false
        }
        // Subtle separator on the right so it reads as a distinct element
        .background(alignment: .trailing) {
            Rectangle()
                .fill(TabBarColors.separator(for: appearance))
                .frame(width: 1)
        }
        .contextMenu {
            Button(Self.loc("group.pill.rename", default: "Rename Group…")) {
                onRename(group.id)
            }

            Menu(Self.loc("group.pill.groupColor", default: "Group Color")) {
                ForEach(Self.colorPalette, id: \.hex) { entry in
                    Button {
                        onChangeColor(group.id, entry.hex)
                    } label: {
                        Label {
                            Text(Self.loc(entry.nameKey, default: entry.defaultName))
                        } icon: {
                            Image(nsImage: TabGroupHeaderView.colorSwatchImage(
                                hex: entry.hex,
                                isSelected: group.colorHex == entry.hex
                            ))
                        }
                    }
                }
            }

            Divider()

            Button(group.isCollapsed
                ? Self.loc("group.pill.expand", default: "Expand Group")
                : Self.loc("group.pill.collapse", default: "Collapse Group")
            ) {
                onToggleCollapse(group.id)
            }

            Button(Self.loc("group.pill.delete", default: "Delete Group")) {
                onDelete(group.id)
            }
        }
    }
}

extension NSColor {
    convenience init?(tabGroupHex value: String) {
        var hex = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let rgba = UInt64(hex, radix: 16) else { return nil }
        let r = CGFloat((rgba & 0xFF0000) >> 16) / 255
        let g = CGFloat((rgba & 0x00FF00) >> 8) / 255
        let b = CGFloat(rgba & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}
