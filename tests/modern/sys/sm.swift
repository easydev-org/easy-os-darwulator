// P3.5 packaging gate: SMAppService (mainApp / agent / daemon / loginItem)
// status + register/unregister lifecycle backed by a persistent status file
// under $HOME/Library/Application Support/darwulator-servicemanagement.
import Foundation
import ServiceManagement

@main
struct SMProbe {
    static func main() {
        let main = SMAppService.mainApp
        let agent = SMAppService.agent(plistName: "com.example.dw.agent.plist")
        let daemon = SMAppService.daemon(plistName: "com.example.dw.daemon.plist")
        let login = SMAppService.loginItem(identifier: "com.example.dw.login")
        print("sm=initial=main:\(main.status.rawValue) agent:\(agent.status.rawValue) daemon:\(daemon.status.rawValue) login:\(login.status.rawValue)")
        var err: NSError? = nil
        let ok = agent.registerAndReturnError(&err)
        print("sm=register=\(ok) err=\(err == nil) status=\(agent.status.rawValue)")
        let again = agent.registerAndReturnError(&err)
        print("sm=again=\(again) status=\(agent.status.rawValue)")
        let un = agent.unregisterAndReturnError(&err)
        print("sm=unregister=\(un) status=\(agent.status.rawValue)")
        let missing = daemon.unregisterAndReturnError(&err)
        print("sm=unregMissing=\(missing) errCode=\(err?.code ?? -1) status=\(daemon.status.rawValue)")
        let lok = login.registerAndReturnError(&err)
        print("sm=login=\(lok) status=\(login.status.rawValue)")
        let lun = login.unregisterAndReturnError(&err)
        print("sm=loginUnreg=\(lun) status=\(login.status.rawValue)")
        // completion-handler variant
        var cbErr = true
        login.registerAndReturnError(&err)
        login.unregister { e in cbErr = (e == nil) }
        print("sm=callback=\(cbErr) status=\(login.status.rawValue)")
        // daemon registers and stays enabled across the probe (persisted)
        let dok = daemon.registerAndReturnError(&err)
        print("sm=daemon=\(dok) status=\(daemon.status.rawValue)")
        print("sm=legacy=\(SMAppService.statusForLegacyPlist(at: URL(fileURLWithPath: "/tmp/x.plist")).rawValue)")
        print("SM_PROBE_DONE")
    }
}
