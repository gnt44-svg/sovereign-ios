import Foundation

enum Calc {
    static func number(_ text: String) -> Double? {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let x = Double(cleaned), x.isFinite else { return nil }; return x
    }
    static func heat(_ t: Double, _ h: Double) -> Double? {
        guard t.isFinite, h.isFinite, (20...50).contains(t), (5...99).contains(h) else { return nil }
        let tw = t * atan(0.151977 * sqrt(h + 8.313659)) + atan(t + h) - atan(h - 1.67633) + 0.00391838 * pow(h, 1.5) * atan(0.023101 * h) - 4.686035
        let at = -0.2442 + 0.55399 * tw + 0.45535 * t - 0.0022 * tw * tw + 0.00278 * tw * t + 3
        return (at * 10).rounded() / 10
    }
    static func heatLevel(_ at: Double) -> String {
        if at >= 38 { return "위험" }; if at >= 35 { return "경고" }; if at >= 33 { return "주의" }; if at >= 31 { return "관심" }; return "관심 기준 미만"
    }
    static func wbgt(wet: Double, globe: Double, dry: Double?, sun: Bool) -> Double? {
        guard wet.isFinite, globe.isFinite else { return nil }
        if sun { guard let d = dry, d.isFinite else { return nil }; return 0.7 * wet + 0.2 * globe + 0.1 * d }
        return 0.7 * wet + 0.3 * globe
    }
    static func oneRM(_ kg: Double, _ reps: Int) -> Double? {
        guard kg > 0, kg.isFinite, (1...15).contains(reps) else { return nil }
        return reps == 1 ? kg : kg * (1 + Double(reps) / 30)
    }
    static func loan(principal: Double, annual: Double, months: Int) -> (monthly: Double, interest: Double)? {
        guard principal > 0, principal.isFinite, (0...100).contains(annual), (1...600).contains(months) else { return nil }
        let r = annual / 1200, n = Double(months)
        let m = r == 0 ? principal / n : principal * r / (-expm1(-n * log1p(r)))
        return (m, max(0, m * n - principal))
    }
}
