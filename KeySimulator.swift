//
//  KeySimulator.swift
//  WiFiKeyboard_Mac
//
//  Created by 原　颯登 on 2025/07/13.
//

// KeySimulator.swift
import Foundation
import CoreGraphics

class KeySimulator {
    static let shared = KeySimulator()

    private func keyCode(for key: KeyboardKey) -> CGKeyCode {
        switch key {
        case .h: return 4
        case .j: return 38
        case .k: return 40
        case .l: return 37
        case .semicolon: return 41
        case .space: return 49
        case .option: return 58 // 左のOptionキー
        case .upArrow: return 126
        case .downArrow: return 125
        case .leftArrow: return 123
        case .rightArrow: return 124
        // ★【追加】G, R, ' のキーコード
        case .g: return 5
        case .r: return 15
        case .apostrophe: return 39
        }
    }

    func perform(command: KeyboardCommand) {
        let code = keyCode(for: command.key)
        let isDown = command.event == .keyDown
        
        let event = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: isDown)
        
        // Optionキーのような修飾キーの場合、フラグを設定
        if command.key == .option {
            event?.flags = isDown ? .maskAlternate : []
        }
        
        event?.post(tap: .cghidEventTap)
    }
}
