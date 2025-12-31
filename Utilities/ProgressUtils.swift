import Foundation

func progressFraction(current: Double, target: Double) -> Double {
    guard target > 0 else {
        return 0
    }

    let rawValue = current / target
    return min(max(rawValue, 0), 1)
}

func progressPercent(current: Double, target: Double) -> Double {
    progressFraction(current: current, target: target) * 100
}
