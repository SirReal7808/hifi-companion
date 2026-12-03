import Foundation

/// Pure logic for 10-band peaking cascade headroom (testable without Core Audio).
enum PEQHeadroom {
    /// Margin under the true peak when Auto / “Set safe” picks an output gain. Zero, so the
    /// value matches the usual preamp convention (−peak) of AutoEQ / graph tools (2026-11-15).
    static let headroomDB: Double = 0

    /// Practical output-gain clamp (stacking can push well below −14).
    static let minOutputGainDB: Double = -48
    static let maxOutputGainDB: Double = 12

    /// Max gain in dB (≥ 0) of the enabled cascade (PK / LS / HS) over 20 Hz…Nyquist.
    /// A coarse log grid finds the local maxima; each is then refined on log-frequency, so a
    /// narrow (high-Q) peak between grid points is not under-read (the bare 256-point grid missed
    /// up to ~0.6 dB at Q 10, and Auto then left the output that much too high).
    static func peakBoostDB(
        bands: [EQBand],
        sampleRate: Double,
        sampleCount: Int = 256
    ) -> Double {
        // Scan up to Nyquist, not 20 kHz: a high shelf keeps rising above 20 kHz (a 19 kHz
        // +6 dB shelf read only ~4.9 dB in 20 Hz…20 kHz at 44.1 k), and hi-res content and the
        // sweep reach there. Below 20 Hz shelves add < 0.02 dB.
        let lo = 20.0
        let hi = max(sampleRate * 0.5 - 1, 40)
        guard hi > lo, sampleCount > 2 else { return 0 }

        // Read what the DSP runs at this rate (bands matched to the 44.1 kHz curve).
        let live = bands.filter { !$0.isAudiblyFlat }
        let active = ReferenceRateDesign.coefficients(live, sampleRate: sampleRate)
        guard !active.isEmpty else { return 0 }
        // A peaking cut never counts as boost (shelves are left alone: a cut shelf above Q ≈ 0.7
        // really overshoots 0 dB before its corner, at every rate). Above 44.1 kHz the rate-matched fit leaves a cut's skirt a
        // little above 0 dB: ≤ 0.02 dB in 20 Hz…20 kHz, up to ≈ 0.7 dB right below Nyquist for a
        // deep cut near the top. Summed over Mert's nine-cut curve that read +0.11 dB, so Auto Gain
        // set −0.1 dB and 0 dB warned "Clipping risk" with no band boosting (2026-12-03).
        let isCut = live.map { $0.filterType == .peaking && $0.gainDB <= 0 }

        let logLo = log(lo)
        let logHi = log(hi)
        func gain(atLog x: Double) -> Double {
            let hz = exp(x)
            var sum = 0.0
            for i in active.indices {
                let db = active[i].magnitudeDB(atHz: hz, sampleRate: sampleRate)
                sum += isCut[i] ? min(0, db) : db
            }
            return sum
        }
        let step = (logHi - logLo) / Double(sampleCount - 1)
        let grid = (0..<sampleCount).map { gain(atLog: logLo + Double($0) * step) }

        var peak = grid.max() ?? 0
        for i in 0..<sampleCount {
            let left = i > 0 ? grid[i - 1] : -Double.greatestFiniteMagnitude
            let right = i < sampleCount - 1 ? grid[i + 1] : -Double.greatestFiniteMagnitude
            guard grid[i] >= left, grid[i] >= right else { continue }
            let a = logLo + Double(max(i - 1, 0)) * step
            let b = logLo + Double(min(i + 1, sampleCount - 1)) * step
            peak = max(peak, goldenSectionMax(a: a, b: b, f: gain))
        }
        return max(0, peak)
    }

    /// Max of a unimodal `f` on [a, b] (golden-section search, ~1e-7 of the interval).
    private static func goldenSectionMax(a: Double, b: Double, f: (Double) -> Double) -> Double {
        let invPhi = (sqrt(5.0) - 1) / 2
        var a = a, b = b
        var c = b - invPhi * (b - a)
        var d = a + invPhi * (b - a)
        var fc = f(c), fd = f(d)
        for _ in 0..<40 {
            if fc > fd {
                b = d; d = c; fd = fc
                c = b - invPhi * (b - a); fc = f(c)
            } else {
                a = c; c = d; fc = fd
                d = a + invPhi * (b - a); fd = f(d)
            }
        }
        return max(fc, fd, f(a), f(b))
    }

    /// Sum of band magnitudes at one frequency (for the response graph).
    static func cascadeMagnitudeDB(bands: [EQBand], atHz: Double, sampleRate: Double) -> Double {
        var sum = 0.0
        for band in bands where !band.isAudiblyFlat {
            sum += bandMagnitudeDB(band: band, atHz: atHz, sampleRate: sampleRate)
        }
        return sum
    }

    /// Sum of section magnitudes at one frequency (what the DSP runs).
    static func cascadeMagnitudeDB(sections: [BiquadCoefficients], atHz: Double, sampleRate: Double) -> Double {
        sections.reduce(0) { $0 + $1.magnitudeDB(atHz: atHz, sampleRate: sampleRate) }
    }

    static func bandMagnitudeDB(band: EQBand, atHz: Double, sampleRate: Double) -> Double {
        PeakingBiquad.magnitudeDB(
            filterType: band.filterType,
            centerHz: band.frequencyHz,
            gainDB: band.gainDB,
            q: band.q,
            atHz: atHz,
            sampleRate: sampleRate
        )
    }

    /// Log-spaced samples of the cascade for plotting (includes flat → zeros).
    static func responseCurveDB(
        bands: [EQBand],
        sampleRate: Double,
        sampleCount: Int = 128
    ) -> [(hz: Double, db: Double)] {
        let nyquist = max(sampleRate * 0.5 - 1, 40)
        let lo = EQBand.minFrequencyHz
        let hi = min(EQBand.maxFrequencyHz, nyquist)
        guard hi > lo, sampleCount > 1 else { return [] }
        let sections = ReferenceRateDesign.coefficients(bands.filter { !$0.isAudiblyFlat }, sampleRate: sampleRate)
        let logLo = log(lo)
        let logHi = log(hi)
        var points: [(hz: Double, db: Double)] = []
        points.reserveCapacity(sampleCount)
        for i in 0..<sampleCount {
            let t = Double(i) / Double(sampleCount - 1)
            let hz = exp(logLo + t * (logHi - logLo))
            points.append((hz, cascadeMagnitudeDB(sections: sections, atHz: hz, sampleRate: sampleRate)))
        }
        return points
    }

    /// Rates Auto Gain, Set safe and the clipping warning read the curve at, besides the live one.
    /// RBJ curves read differently per rate near the top octave (a 9 kHz peak: 4.55 dB at 44.1 kHz,
    /// 4.33 at 48, 3.36 at 96; overlapping bands can go the other way), so reading at the live
    /// rate made Auto Gain move with every track's rate (Mert, 2026-11-23).
    static let headroomReferenceSampleRates: [Double] = [44_100, 48_000, 88_200, 96_000, 176_400, 192_000]

    /// Peak boost for headroom decisions: the highest reading over the common rates and the live
    /// one. The same curve gives the same value whatever rate the track plays at, and it is never
    /// below the live-rate reading (except a peaking cut's fit skirt, see `peakBoostDB`: ≤ 0.02 dB
    /// in the audible range), so Auto Gain stays clip-safe.
    static func headroomPeakBoostDB(bands: [EQBand], liveSampleRate: Double) -> Double {
        guard bands.contains(where: { !$0.isAudiblyFlat }) else { return 0 }
        var rates = headroomReferenceSampleRates
        if !rates.contains(where: { abs($0 - liveSampleRate) < 0.5 }) { rates.append(liveSampleRate) }
        return rates.map { peakBoostDB(bands: bands, sampleRate: $0) }.max() ?? 0
    }

    /// Auto / “Set safe” ceiling. Flat curve → 0 (0 dB out is fine). With boost → −peak − margin.
    static func safeCeilingOutputGainDB(peakBoostDB: Double) -> Double {
        let boost = max(0, peakBoostDB)
        if boost < 1e-9 { return 0 }
        return -boost - headroomDB
    }

    /// Real clipping risk only: `output + peakBoost > 0`. Flat + 0 dB out is never a warning.
    static func isClippingRisk(outputGainDB: Double, peakBoostDB: Double) -> Bool {
        outputGainDB + max(0, peakBoostDB) > 1e-9
    }

    /// Duration for Auto raises toward the safe ceiling (smooth, not a jump).
    static let autoRaiseDurationSeconds: Double = 2.0

    /// How Auto should move output gain relative to the safe ceiling.
    enum AutoGainAdjustment: Equatable {
        case leave
        /// Would clip — apply this gain immediately.
        case lowerImmediate(Double)
        /// Below ceiling — ramp toward this end value over `autoRaiseDurationSeconds`.
        case raiseRamp(Double)
    }

    /// Plan Auto movement. Clip-down is immediate; raises are ramped by the caller.
    static func autoGainAdjustment(
        currentOutputGainDB: Double,
        peakBoostDB: Double
    ) -> AutoGainAdjustment {
        let ceiling = safeCeilingOutputGainDB(peakBoostDB: peakBoostDB)
        if currentOutputGainDB > ceiling + 1e-9 {
            return .lowerImmediate(ceiling)
        }
        if currentOutputGainDB < ceiling - 1e-9 {
            return .raiseRamp(ceiling)
        }
        return .leave
    }

    /// Linear ramp sample; `progress` 0…1 → from…to (clamped).
    static func rampOutputGainDB(from: Double, to: Double, progress: Double) -> Double {
        let t = min(1, max(0, progress))
        return from + (to - from) * t
    }

    /// After a band edit. With auto on: immediate lower if above ceiling; raise is reported as ramp target
    /// (caller animates). `outputGainDB` in the result is the value to apply *now* (current, or lowered).
    static func applyBandChange(
        bands: [EQBand],
        outputGainDB: Double,
        sampleRate: Double,
        autoOutputGain: Bool
    ) -> (
        outputGainDB: Double,
        peakBoostDB: Double,
        clippingWarning: Bool,
        autoAdjustment: AutoGainAdjustment
    ) {
        let boost = headroomPeakBoostDB(bands: bands, liveSampleRate: sampleRate)
        guard autoOutputGain else {
            return (
                outputGainDB,
                boost,
                isClippingRisk(outputGainDB: outputGainDB, peakBoostDB: boost),
                .leave
            )
        }
        let adjustment = autoGainAdjustment(
            currentOutputGainDB: outputGainDB,
            peakBoostDB: boost
        )
        switch adjustment {
        case .leave:
            return (
                outputGainDB,
                boost,
                isClippingRisk(outputGainDB: outputGainDB, peakBoostDB: boost),
                .leave
            )
        case .lowerImmediate(let target):
            return (
                target,
                boost,
                isClippingRisk(outputGainDB: target, peakBoostDB: boost),
                .lowerImmediate(target)
            )
        case .raiseRamp(let target):
            // Keep current until the caller ramps; still report the ramp end value.
            return (
                outputGainDB,
                boost,
                isClippingRisk(outputGainDB: outputGainDB, peakBoostDB: boost),
                .raiseRamp(target)
            )
        }
    }

    /// Manual output-gain edit: keep the user’s value; warn only on real clipping risk.
    static func applyManualOutputGain(
        requested: Double,
        bands: [EQBand],
        sampleRate: Double
    ) -> (outputGainDB: Double, peakBoostDB: Double, clippingWarning: Bool) {
        let clamped = min(maxOutputGainDB, max(minOutputGainDB, requested))
        let boost = headroomPeakBoostDB(bands: bands, liveSampleRate: sampleRate)
        let warning = isClippingRisk(outputGainDB: clamped, peakBoostDB: boost)
        return (clamped, boost, warning)
    }

    /// “Set safe” without enabling Auto. Same path as Auto: lower immediate, raise via ramp.
    /// `outputGainDB` is the value to apply *now* (current on raise, ceiling on lower/leave).
    static func applySetSafe(
        bands: [EQBand],
        outputGainDB: Double,
        sampleRate: Double
    ) -> (
        outputGainDB: Double,
        peakBoostDB: Double,
        clippingWarning: Bool,
        autoAdjustment: AutoGainAdjustment
    ) {
        let boost = headroomPeakBoostDB(bands: bands, liveSampleRate: sampleRate)
        let adjustment = autoGainAdjustment(
            currentOutputGainDB: outputGainDB,
            peakBoostDB: boost
        )
        switch adjustment {
        case .leave:
            return (
                outputGainDB,
                boost,
                isClippingRisk(outputGainDB: outputGainDB, peakBoostDB: boost),
                .leave
            )
        case .lowerImmediate(let target):
            return (
                target,
                boost,
                isClippingRisk(outputGainDB: target, peakBoostDB: boost),
                .lowerImmediate(target)
            )
        case .raiseRamp(let target):
            return (
                outputGainDB,
                boost,
                isClippingRisk(outputGainDB: outputGainDB, peakBoostDB: boost),
                .raiseRamp(target)
            )
        }
    }

    /// Clear used bands and restore output gain toward 0 dB.
    /// Below 0 → raise ramp to 0; above 0 → immediate 0; already 0 → leave gain.
    static func applyResetBands(
        outputGainDB: Double,
        sampleRate: Double
    ) -> (
        bands: [EQBand],
        outputGainDB: Double,
        peakBoostDB: Double,
        clippingWarning: Bool,
        autoAdjustment: AutoGainAdjustment
    ) {
        let bands: [EQBand] = []
        let boost = headroomPeakBoostDB(bands: bands, liveSampleRate: sampleRate) // flat → 0
        let target = 0.0
        if outputGainDB > target + 1e-9 {
            return (
                bands,
                target,
                boost,
                isClippingRisk(outputGainDB: target, peakBoostDB: boost),
                .lowerImmediate(target)
            )
        }
        if outputGainDB < target - 1e-9 {
            return (
                bands,
                outputGainDB, // hold until ramp
                boost,
                isClippingRisk(outputGainDB: outputGainDB, peakBoostDB: boost),
                .raiseRamp(target)
            )
        }
        return (
            bands,
            target,
            boost,
            isClippingRisk(outputGainDB: target, peakBoostDB: boost),
            .leave
        )
    }
}

/// Realtime PEQ cascade (up to 10 bands: PK / LS / HS) + output gain for the process-tap path.
final class PEQProcessor: @unchecked Sendable {
    static let bandCount = EQBand.maxBandCount

    private let lock = NSLock()
    private var bands: [EQBand] = []
    /// `bands` redesigned for `sampleRate` (`ReferenceRateDesign`); what the sections run.
    private var designedCoefficients: [BiquadCoefficients] = []
    private var sections: [PeakingBiquad] = (0..<bandCount).map { _ in PeakingBiquad() }
    private var sampleRate: Double = 48_000
    private var outputGainDB: Double = 0
    private var outputLinear: Float = 1
    private var bypassBands = false
    /// When bypassing bands, still multiply by output gain (loudness-matched A/B).
    private var applyOutputGainWhenBypassed = true
    private var channelCount = 2

    var currentBands: [EQBand] {
        lock.lock(); defer { lock.unlock() }
        return bands
    }

    /// Coefficients the sections run at the current rate (tests).
    var runningCoefficients: [BiquadCoefficients] {
        lock.lock(); defer { lock.unlock() }
        return designedCoefficients
    }

    var currentOutputGainDB: Double {
        lock.lock(); defer { lock.unlock() }
        return outputGainDB
    }

    var isBypassed: Bool {
        lock.lock(); defer { lock.unlock() }
        return bypassBands
    }

    /// True when any enabled band has non-zero gain and bands are not bypassed.
    var isColoring: Bool {
        lock.lock(); defer { lock.unlock() }
        guard !bypassBands else { return false }
        return bands.contains { !$0.isAudiblyFlat }
    }

    func configure(sampleRate: Double, channelCount: Int) {
        let newRate = max(sampleRate, 1)
        lockWithDesign(rate: { _ in newRate })
        defer { lock.unlock() }
        let newChannels = max(channelCount, 1)
        let mustClear = abs(newRate - self.sampleRate) >= 1e-6 || newChannels != self.channelCount
        self.sampleRate = newRate
        self.channelCount = newChannels
        // Sample-rate / channel changes: clear delay history. Live F/G/Q tweaks must not.
        rebuildSectionsLocked(clearHistory: mustClear)
    }

    func setState(
        bands: [EQBand],
        outputGainDB: Double,
        bypass: Bool,
        applyOutputGainWhenBypassed: Bool = true
    ) {
        precondition(bands.count <= Self.bandCount)
        lockWithDesign(bands: bands, rate: { $0 })
        defer { lock.unlock() }
        self.bands = bands
        self.outputGainDB = outputGainDB
        self.outputLinear = Float(pow(10.0, outputGainDB / 20.0))
        self.bypassBands = bypass
        self.applyOutputGainWhenBypassed = applyOutputGainWhenBypassed
        // Keep biquad history across coefficient updates so graph-drag stays crackle-free.
        rebuildSectionsLocked(clearHistory: false)
    }

    /// Takes the lock with `designedCoefficients` set for `bands` (default: the current ones) at
    /// `rate(currentSampleRate)`. The redesign runs outside the lock — the IOProc takes it — and
    /// is redone (still outside) if the bands or rate changed meanwhile. Returns locked.
    private func lockWithDesign(bands newBands: [EQBand]? = nil, rate: (Double) -> Double) {
        lock.lock()
        while true {
            let source = newBands ?? bands
            let targetRate = rate(sampleRate)
            lock.unlock()
            let designed = ReferenceRateDesign.coefficients(source, sampleRate: targetRate)
            lock.lock()
            if (newBands ?? bands) == source, abs(rate(sampleRate) - targetRate) < 1e-6 {
                designedCoefficients = designed
                return
            }
        }
    }

    func resetState(channelCount: Int) {
        lock.lock()
        defer { lock.unlock() }
        self.channelCount = max(channelCount, 1)
        for section in sections {
            section.resetState(channelCount: self.channelCount)
        }
    }

    func peakBoostDB() -> Double {
        // Copy under the lock, compute outside it: the IOProc takes the same lock.
        lock.lock()
        let snapshot = bands
        let rate = sampleRate
        lock.unlock()
        return PEQHeadroom.peakBoostDB(bands: snapshot, sampleRate: rate)
    }

    /// Cascade bands (unless bypassed). Output gain applies unless bypassed with match off.
    func processInterleaved(_ samples: UnsafeMutablePointer<Float>, frames: Int, channels: Int) {
        lock.lock()
        let bypass = bypassBands
        let applyGain = !bypass || applyOutputGainWhenBypassed
        let gain = applyGain ? outputLinear : 1
        let activeSections = bypass ? [] : sections
        let bandSnapshot = bypass ? [] : bands
        lock.unlock()

        if !bypass {
            for (index, section) in activeSections.enumerated() {
                guard index < bandSnapshot.count, !bandSnapshot[index].isAudiblyFlat else { continue }
                section.processInterleaved(samples, frames: frames, channels: channels)
            }
        }

        if abs(gain - 1) < 1e-6 { return }
        let n = frames * channels
        for i in 0..<n {
            samples[i] *= gain
        }
    }

    func processChannel(_ samples: UnsafeMutablePointer<Float>, frames: Int, channel: Int) {
        lock.lock()
        let bypass = bypassBands
        let applyGain = !bypass || applyOutputGainWhenBypassed
        let gain = applyGain ? outputLinear : 1
        let activeSections = bypass ? [] : sections
        let bandSnapshot = bypass ? [] : bands
        lock.unlock()

        if !bypass {
            for (index, section) in activeSections.enumerated() {
                guard index < bandSnapshot.count, !bandSnapshot[index].isAudiblyFlat else { continue }
                section.processChannel(samples, frames: frames, channel: channel)
            }
        }

        if abs(gain - 1) < 1e-6 { return }
        for i in 0..<frames {
            samples[i] *= gain
        }
    }

    private func rebuildSectionsLocked(clearHistory: Bool) {
        while sections.count < Self.bandCount {
            sections.append(PeakingBiquad())
        }
        for i in 0..<Self.bandCount {
            let section = sections[i]
            if i < designedCoefficients.count, i < bands.count {
                let band = bands[i]
                section.configure(
                    sampleRate: sampleRate,
                    coefficients: designedCoefficients[i],
                    gainDB: band.isAudiblyFlat ? 0 : band.gainDB,
                    clearHistory: clearHistory
                )
            } else {
                section.configure(
                    sampleRate: sampleRate,
                    frequency: 1_000,
                    q: 1.41,
                    filterType: .peaking,
                    clearHistory: clearHistory
                )
                section.setGainDB(0)
            }
            if clearHistory {
                section.resetState(channelCount: channelCount)
            }
        }
    }
}
