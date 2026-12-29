import Foundation

/// Capability-based provider for Lara VFS/SBX layers.
/// Follows the "Real Creator" architectural guide.
protocol LaraUserSpaceProviding: Sendable {
    func capabilities() async -> LaraUserSpaceCapabilities
    func listPath(_ path: String) async throws -> [String]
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

    func listPath(_ path: String) async throws -> [String] {
        print("[LaraVFS] Accessing system path: \(path)")
        return try FileManager.default.contentsOfDirectory(atPath: path)
    }
}
