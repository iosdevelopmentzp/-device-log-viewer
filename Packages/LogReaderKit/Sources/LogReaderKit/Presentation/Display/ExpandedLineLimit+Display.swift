import Foundation

public extension ExpandedLineLimit {

    var displayName: String {
        guard self != .unlimited else { return "No limit" }
        return "\(GroupedNumberText.text(maxLines)) lines"
    }
}
