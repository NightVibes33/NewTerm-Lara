import Foundation

/// Internal module for VFS/SBX layer access.
/// This provider handles operations within /var/mobile and the VFS layer.
struct LaraVFSProvider {
    static let shared = LaraVFSProvider()
    
    let mobilePath = "/var/mobile"
    
    func checkAccess() -> Bool {
        return FileManager.default.isReadableFile(atPath: mobilePath)
    }
    
    func listMobile() throws -> [String] {
        return try FileManager.default.contentsOfDirectory(atPath: mobilePath)
    }
}
