/// Moves the selection along the single tile row, like the Switch home screen.

public enum Direction { case left, right }

/// New selected index after moving one step; stays put at either end (no wrap, like the Switch).
public func move(_ index: Int, _ direction: Direction, count: Int) -> Int {
    guard count > 0 else { return 0 }
    switch direction {
    case .left: return max(0, index - 1)
    case .right: return min(count - 1, index + 1)
    }
}
