import Foundation

/// A named, colored group that tabs can be assigned to.
public struct TabGroup: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    /// Six-character hex color string (no leading #), e.g. "8B5CF6"
    public var colorHex: String
    public var isCollapsed: Bool

    public init(id: UUID = UUID(), name: String, colorHex: String, isCollapsed: Bool = false) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.isCollapsed = isCollapsed
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, colorHex, isCollapsed
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        colorHex = try c.decode(String.self, forKey: .colorHex)
        isCollapsed = try c.decodeIfPresent(Bool.self, forKey: .isCollapsed) ?? false
    }
}
