//
//  SharedModels.swift
//  WiFiKeyboard_Mac
//
//  Created by 原　颯登 on 2025/07/13.
//

// SharedModels.swift
import Foundation

// アプリで扱う全てのコマンドを定義する
enum AppCommand: Codable {
    case keyboard(KeyboardCommand)
    case mouse(MouseCommand)
}

// マウス操作のコマンド
enum MouseCommand: Codable {
    case move(deltaX: Double, deltaY: Double)
    case click(button: MouseButton, event: ClickEvent)
}

enum MouseButton: String, Codable {
    case left
    case right
}

enum ClickEvent: String, Codable {
    case down
    case up
}


// --- 既存のキーボードコマンド ---
struct KeyboardCommand: Codable {
    let key: KeyboardKey
    let event: KeyEvent
}

enum KeyboardKey: String, Codable {
    case h, j, k, l
    case semicolon
    case space
    case option
    case upArrow, downArrow, leftArrow, rightArrow
    // ★【追加】G, R, ' キーを追加
    case g, r, apostrophe
}

enum KeyEvent: String, Codable {
    case keyDown
    case keyUp
}

