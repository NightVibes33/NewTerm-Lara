import Foundation

/// Internal module for VFS/SBX layer access.
/// This provider handles operations within /var/mobile and the VFS layer.
struct LaraVFSProvider {
    static let shared = LaraVFSProvider()
    
    let mobilePath = "/var/mobile"
    
    @discardableResult
    func checkAndInitialize() -> Bool {
        print("[LaraVFS] Checking access to \(mobilePath)...")
        let canAccess = FileManager.default.isReadableFile(atPath: mobilePath)
        
        if canAccess {
            print("[LaraVFS] Access verified. Initializing VFS layer hooks...")
            // Implementation-specific initialization logic here
            // e.g., triggering sandbox extensions or mapping virtual paths
        } else {
            print("[LaraVFS] Warning: Restricted access to \(mobilePath). Attempting fallback...")
        }
        
        return canAccess
    }
    
    func listMobile() throws -> [String] {
        do {
            return try FileManager.default.contentsOfDirectory(atPath: mobilePath)
        } catch {
            print("[LaraVFS] Error listing \(mobilePath): \(error.localizedDescription)")
            // Return empty array instead of crashing if permission is denied
            return []
        }
    }
}
