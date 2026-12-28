import Foundation

public struct WeChatHistoryEnd {
    public enum Prefix { case separator, older, unavailable }
    public static func isCandidate(firstRowShown: Bool, prefix: [Prefix]) -> Bool {
        firstRowShown && prefix.allSatisfy { $0 == .separator }
    }
    public static let probeDelays = [0.45, 0.9, 1.65]
    private var matches = 0
    public init() {}
    public mutating func observe(samePage: Bool, atTop: Bool) -> Bool {
        matches = (samePage && atTop) ? matches + 1 : 0
        return matches >= Self.probeDelays.count
    }
    public static func finishedAfterBatch(firstOrdinal: Int, next: Int) -> Bool {
        next > 0 && firstOrdinal == next - 1
    }
    public static func tailSize(firstOrdinal: Int, requested: Int) -> Int? {
        guard (1...100).contains(requested), firstOrdinal >= 0, firstOrdinal < requested else { return nil }
        return firstOrdinal + 1
    }
}
