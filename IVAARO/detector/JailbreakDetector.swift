//
//  JailbreakDetector.swift
//  IVAARO
//
//  Created by Evgeniy on 28.04.2026.
//

import Foundation
import UIKit

struct JailbreakDetector {
    
    static func isJailbroken() -> Bool {
        
        
        let jailbreakPaths = [
            "/Applications/Cydia.app",
            "/Applications/Sileo.app",
            "/Applications/Zebra.app",
            "/usr/sbin/sshd",
            "/bin/bash",
            "/bin/sh",
            "/etc/apt",
            "/private/var/lib/apt",
            "/private/var/stash",
            "/private/var/tmp/cydia.log"
        ]
        
        for path in jailbreakPaths {
            if FileManager.default.fileExists(atPath: path) {
                return true
            }
        }
        
        // МОЖНо-ЛИ запись в системную папку
        let testPath = "/private/jailbreak_test_\(UUID().uuidString)"
        do {
            try "test".write(toFile: testPath, atomically: true, encoding: .utf8)
            try FileManager.default.removeItem(atPath: testPath)
            return true // получилось записать  ? = джейлбрейк
        } catch {}
        
        //  URL-схемы магазинов
        let jailbreakSchemes = ["cydia://", "sileo://", "zbra://", "filza://"]
        for scheme in jailbreakSchemes {
            if UIApplication.shared.canOpenURL(URL(string: scheme)!) {
                return true
            }
        }
        
        //  наличие fork()
        typealias ForkFunc = @convention(c) () -> Int32
        if let forkPtr = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "fork") {
            let fork = unsafeBitCast(forkPtr, to: ForkFunc.self)
            let pid = fork()
            if pid >= 0 {
                if pid == 0 {
                    exit(0) // дочерний процесс
                } else {
                    var status: Int32 = 0
                    waitpid(pid, &status, 0)
                    return true // fork() сработал — джейлбрейк
                    
                }
            }
        }
        
        return false
    }
}
