import Foundation

/// Capability-based provider for Lara VFS/SBX layers.
/// Follows the "Real Creator" architectural guide.
protocol LaraUserSpaceProviding: Sendable {
    func capabilities() async -> LaraUserSpaceCapabilities
    func listMobile() async throws -> [String]
}

struct LaraUserSpaceCapabilities: Sendable {
    let hasMobileAccess: Bool
    let vfsActive: Bool
}

struct LaraUserSpaceProvider: LaraUserSpaceProviding {
    private let mobilePath = "/var/mobile"

    func capabilities() async -> LaraUserSpaceCapabilities {
        let accessible = FileManager.default.isReadableFile(atPath: mobilePath)
        return LaraUserSpaceCapabilities(
            hasMobileAccess: accessible,
            vfsActive: accessible
        )
    }

    func listMobile() async throws -> [String] {
        // Return empty instead of crashing on non-jailbroken hardware
        guard FileManager.default.isReadableFile(atPath: mobilePath) else {
            return []
        }
        return try FileManager.default.contentsOfDirectory(atPath: mobilePath)
    }
}
