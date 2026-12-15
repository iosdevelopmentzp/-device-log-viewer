import Foundation

public struct ExpandedMessageItem: Sendable, Equatable {
    public let text: StyledText
    public let lineRanges: [NSRange]
    public let hasMoreLinesNote: Bool

    public init(text: StyledText, lineRanges: [NSRange], hasMoreLinesNote: Bool) {
        self.text = text
        self.lineRanges = lineRanges
        self.hasMoreLinesNote = hasMoreLinesNote
    }
}
