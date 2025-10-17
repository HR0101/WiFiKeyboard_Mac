//
//  NetworkManager.swift
//  WiFiKeyboard_Mac
//
//  Created by 原　颯登 on 2025/07/13.
//

// WiFiKeyboard_Mac/NetworkManager.swift
import Foundation
import Network

class NetworkManager: NSObject, NetServiceDelegate, ObservableObject {
    @Published var isReady = false
    @Published var serverAddress: String?
    @Published var statusMessage = "準備中..."

    private var listener: NWListener?
    private var connectedConnections: [NWConnection] = []
    private var netService: NetService?

    func startServer() {
        do {
            let parameters = NWParameters.tcp
            parameters.includePeerToPeer = true
            listener = try NWListener(using: parameters)
            listener?.service = NWListener.Service(name: "WiFiKeyboard", type: "_wifikeyboard._tcp")

            listener?.stateUpdateHandler = { [weak self] newState in
                DispatchQueue.main.async {
                    switch newState {
                    case .ready:
                        self?.isReady = true
                        self?.statusMessage = "待機中"
                        self?.publishService(port: self?.listener?.port)
                        print("サーバーがポート \(self?.listener?.port?.debugDescription ?? "N/A") で待機中")
                    case .failed(let error):
                        self?.isReady = false
                        self?.statusMessage = "エラー: \(error.localizedDescription)"
                        print("サーバーの開始に失敗: \(error.localizedDescription)")
                        self?.listener?.cancel()
                    default: break
                    }
                }
            }

            listener?.newConnectionHandler = { [weak self] newConnection in
                self?.handleConnection(newConnection)
            }
            listener?.start(queue: .main)
        } catch {
            print("サーバーのセットアップに失敗: \(error)")
        }
    }
    
    private func handleConnection(_ connection: NWConnection) {
        print("新しいクライアントが接続: \(connection.endpoint)")
        connectedConnections.append(connection)
        
        connection.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                print("クライアント接続準備完了")
                self?.receive(on: connection)
            case .failed, .cancelled:
                self?.removeConnection(connection)
            default: break
            }
        }
        connection.start(queue: .main)
    }
    
    private func receive(on connection: NWConnection) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] (data, _, isComplete, error) in
            if let data = data, !data.isEmpty {
                do {
                    // デコードする型をKeyboardCommandに戻す
                    let command = try JSONDecoder().decode(KeyboardCommand.self, from: data)
                    print("受信コマンド: \(command.key) - \(command.event)")
                    // KeySimulatorを使ってキー操作を実行
                    KeySimulator.shared.perform(command: command)
                } catch {
                    print("コマンドのデコードに失敗: \(error)")
                }
            }
            
            if isComplete || error != nil {
                self?.removeConnection(connection)
            } else {
                self?.receive(on: connection)
            }
        }
    }
    
    private func removeConnection(_ connection: NWConnection) {
        connectedConnections.removeAll { $0 === connection }
    }

    private func publishService(port: NWEndpoint.Port?) {
        guard let port = port else { return }
        let ipAddress = getIPAddress() ?? "不明なIP"
        DispatchQueue.main.async {
            self.serverAddress = "\(ipAddress):\(port.rawValue)"
        }
        netService = NetService(domain: "local.", type: "_wifikeyboard._tcp.", name: "WiFiKeyboard", port: Int32(port.rawValue))
        netService?.includesPeerToPeer = true
        netService?.delegate = self
        netService?.publish(options: .listenForConnections)
    }
    
    func netServiceDidPublish(_ sender: NetService) { print("Bonjourサービス公開成功: \(sender.name)") }
    func netService(_ sender: NetService, didNotPublish errorDict: [String : NSNumber]) { print("Bonjourサービス公開失敗: \(errorDict)") }
    
    private func getIPAddress() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        if getifaddrs(&ifaddr) == 0 {
            var ptr = ifaddr
            while ptr != nil {
                defer { ptr = ptr?.pointee.ifa_next }
                let interface = ptr?.pointee
                if interface?.ifa_addr.pointee.sa_family == UInt8(AF_INET), let namePointer = interface?.ifa_name, String(cString: namePointer) == "en0" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface?.ifa_addr, socklen_t((interface?.ifa_addr.pointee.sa_len)!), &hostname, socklen_t(hostname.count), nil, socklen_t(0), NI_NUMERICHOST)
                    address = String(cString: hostname)
                }
            }
            freeifaddrs(ifaddr)
        }
        return address
    }
}
