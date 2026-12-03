import CoreAudio
import Foundation

/// Read-only facts about the output device for Settings → Diagnostics. Pure; unit-tested.
struct OutputDeviceDetails: Equatable {
    var transportType: UInt32 = 0
    var supportedSampleRates: [Double] = []
    var supportedBitDepths: [Int] = []
    var bufferFrames: UInt32?
    /// Device + stream latency and safety offset, output scope (excludes the buffer).
    var latencyFrames: Int?
    var sampleRate: Double?

    var transportLabel: String {
        switch transportType {
        case kAudioDeviceTransportTypeUSB: return "USB"
        case kAudioDeviceTransportTypeBuiltIn: return "Built-in"
        case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE: return "Bluetooth"
        case kAudioDeviceTransportTypeHDMI: return "HDMI"
        case kAudioDeviceTransportTypeDisplayPort: return "DisplayPort"
        case kAudioDeviceTransportTypeThunderbolt: return "Thunderbolt"
        case kAudioDeviceTransportTypeFireWire: return "FireWire"
        case kAudioDeviceTransportTypeAirPlay: return "AirPlay"
        case kAudioDeviceTransportTypeAggregate: return "Aggregate"
        case kAudioDeviceTransportTypeVirtual: return "Virtual"
        case kAudioDeviceTransportTypePCI: return "PCI"
        case 0: return "Unknown"
        default: return "Other"
        }
    }

    var isBluetooth: Bool {
        transportType == kAudioDeviceTransportTypeBluetooth || transportType == kAudioDeviceTransportTypeBluetoothLE
    }

    /// e.g. `44.1, 48, 88.2, 96, 176.4, 192 kHz`.
    var sampleRatesLabel: String {
        guard !supportedSampleRates.isEmpty else { return "—" }
        let values = supportedSampleRates.sorted().map { hz in
            AudioFormatInfo.formatRate(hz).replacingOccurrences(of: " kHz", with: "")
        }
        return values.joined(separator: ", ") + " kHz"
    }

    /// e.g. `16, 24, 32-bit`.
    var bitDepthsLabel: String {
        guard !supportedBitDepths.isEmpty else { return "—" }
        return supportedBitDepths.sorted().map(String.init).joined(separator: ", ") + "-bit"
    }

    /// e.g. `512 frames · 11.6 ms`.
    var bufferLabel: String {
        guard let bufferFrames else { return "—" }
        return "\(bufferFrames) frames" + Self.millisecondsSuffix(frames: Int(bufferFrames), sampleRate: sampleRate)
    }

    /// Buffer plus device latency: roughly how late the output is.
    var outputLatencyLabel: String {
        guard let bufferFrames, let latencyFrames else { return "—" }
        let total = Int(bufferFrames) + latencyFrames
        return "\(total) frames" + Self.millisecondsSuffix(frames: total, sampleRate: sampleRate)
    }

    private static func millisecondsSuffix(frames: Int, sampleRate: Double?) -> String {
        guard let sampleRate, sampleRate > 0 else { return "" }
        return String(format: " · %.1f ms", Double(frames) / sampleRate * 1000)
    }
}

/// Drift compensation on the process tap, by output transport. Pure; unit-tested.
///
/// The tap carries audio bound for the output itself, so on a hardware-clocked device (USB,
/// built-in, HDMI, …) it shares that clock: compensation off keeps the path bit-exact (with it
/// on, macOS resampled the tap — null test 2026-10-31). Software-timed or composite outputs
/// (Bluetooth, AirPlay, aggregate, virtual, unknown) may run the tap on another timeline, so
/// they keep it on; they are not bit-perfect anyway.
enum TapClockPolicy {
    static func driftCompensation(transportType: UInt32) -> Bool {
        switch transportType {
        case kAudioDeviceTransportTypeUSB,
             kAudioDeviceTransportTypeBuiltIn,
             kAudioDeviceTransportTypeHDMI,
             kAudioDeviceTransportTypeDisplayPort,
             kAudioDeviceTransportTypeThunderbolt,
             kAudioDeviceTransportTypeFireWire,
             kAudioDeviceTransportTypePCI:
            return false
        default:
            return true
        }
    }
}

/// Where the tap's buffers sit in the aggregate IOProc's input list. Pure; unit-tested.
///
/// The private aggregate is DAC sub-device + tap. Core Audio lists the sub-device's own input
/// streams first and the tap's after them. A plain DAC has no inputs, so the tap is buffer 0;
/// an audio interface (Audient EVO8: 6 inputs) puts its mic / line inputs first, and copying
/// buffer 0 played those inputs (silence) instead of the music (2026-12-03). The tap's buffers
/// are taken from the end of the list, so a failed or stale count of the device's inputs
/// cannot point at them.
enum TapInputLayout {
    /// Buffers the tap delivers: one interleaved buffer, or one per channel.
    static func tapBufferCount(interleaved: Bool, channels: Int) -> Int {
        interleaved ? 1 : max(channels, 1)
    }

    /// Index of the tap's first buffer; nil when the cycle carries no full set of tap buffers.
    static func tapBufferStart(inputBufferCount: Int, tapBufferCount: Int) -> Int? {
        let tapBuffers = max(tapBufferCount, 1)
        return inputBufferCount >= tapBuffers ? inputBufferCount - tapBuffers : nil
    }
}

/// Tap level for the Diagnostics meter. Pure; unit-tested.
enum SignalLevel {
    /// Bottom of the meter scale.
    static let floorDB: Double = -60

    /// Linear RMS → dBFS, clamped to the meter floor; nil for silence.
    static func dbfs(rms: Float) -> Double? {
        guard rms > 0 else { return nil }
        let db = 20 * log10(Double(rms))
        return db < floorDB ? nil : min(db, 0)
    }

    /// 0…1 meter fill for a dBFS value.
    static func fraction(dbfs: Double?) -> Double {
        guard let dbfs else { return 0 }
        return max(0, min(1, (dbfs - floorDB) / -floorDB))
    }
}
