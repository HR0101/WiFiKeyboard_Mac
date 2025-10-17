//
//  WiFiKeyboard_MacApp.swift
//  WiFiKeyboard_Mac
//
//  Created by 原　颯登 on 2025/07/13.
//

// WiFiKeyboard_MacApp.swift
import SwiftUI

@main
struct WiFiKeyboard_MacApp: App {
    @StateObject private var networkManager = NetworkManager()

    var body: some Scene {
        MenuBarExtra {
            // VStackがメニューバーに表示される「View」
            VStack {
                Text(networkManager.statusMessage)
                if networkManager.isReady, let address = networkManager.serverAddress {
                    Text("IP: \(address)")
                }
                Divider()
                Button("終了") {
                    NSApplication.shared.terminate(nil)
                }
            }
            // .onAppearをVStackに移動する
            .onAppear {
                networkManager.startServer()
            }
        } label: {
            Image(systemName: "keyboard.fill")
        }
    }
}
