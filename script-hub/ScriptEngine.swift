//
//  ScriptEngine.swift
//  script-hub
//
//  Created by Janice Wong on 1/2/26.
//

import Foundation
import Combine
import SwiftUI

class ScriptEngine: ObservableObject {
    @Published var outputLog: [LogMessage] = []
    @Published var isRunning = false
    @Published var configError: String?
    
    private var process: Process?
    private var inputPipe: Pipe?
    private var outputPipe: Pipe?
    
    private var outputBuffer: String = ""
    private var timer: Timer?
    
    struct LogMessage: Identifiable, Equatable {
        let id = UUID()
        var text: String
        let isUser: Bool
    }
    
    func startScript(pythonPath: String, scriptPath: String) {
        self.outputLog = []
        self.outputBuffer = ""
        self.configError = nil
        cleanupResources()
        
        guard !pythonPath.isEmpty, !scriptPath.isEmpty else {
            self.configError = "Paths are missing."
            return
        }
        
        self.timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.flushBuffer()
        }
        
        self.process = Process()
        self.process?.executableURL = URL(fileURLWithPath: pythonPath)
        self.process?.arguments = ["-u", scriptPath] // -u is CRITICAL
        
        // Set working directory
        let scriptUrl = URL(fileURLWithPath: scriptPath)
        self.process?.currentDirectoryURL = scriptUrl.deletingLastPathComponent()
        
        var env = ProcessInfo.processInfo.environment
        let currentPath = env["PATH"] ?? ""
        let homebrewPaths = "/opt/homebrew/bin:/usr/local/bin"
        if !currentPath.contains("/opt/homebrew/bin") {
            env["PATH"] = homebrewPaths + ":" + currentPath
        }
        self.process?.environment = env
        
        let outputPipe = Pipe()
        self.outputPipe = outputPipe
        self.inputPipe = Pipe()
        
        self.process?.standardOutput = outputPipe
        self.process?.standardError = outputPipe
        self.process?.standardInput = self.inputPipe
        
        outputPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if let string = String(data: data, encoding: .utf8), !string.isEmpty {
                DispatchQueue.main.async {
                    self?.outputBuffer += string
                }
            }
        }
        
        self.process?.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async {
                self?.flushBuffer()
                self?.cleanupResources()
                self?.isRunning = false
                self?.outputLog.append(LogMessage(text: "\n[Process Finished]", isUser: false))
            }
        }
        
        do {
            try self.process?.run()
            self.isRunning = true
        } catch {
            self.cleanupResources()
            self.configError = "Failed to run: \(error.localizedDescription)"
        }
    }
    
    private func cleanupResources() {
        timer?.invalidate()
        timer = nil
        outputPipe?.fileHandleForReading.readabilityHandler = nil
        try? inputPipe?.fileHandleForWriting.close()
        inputPipe = nil
        outputPipe = nil
    }
    
    private func flushBuffer() {
        guard !outputBuffer.isEmpty else { return }
        
        self.appendOutput(outputBuffer)
        outputBuffer = ""
    }
    
    func sendInput(_ input: String) {
        let stringToSend = input + "\n"
        guard let inputPipe = self.inputPipe,
              let data = stringToSend.data(using: .utf8) else { return }
        try? inputPipe.fileHandleForWriting.write(contentsOf: data)
        
        let visualLog = input.isEmpty ? "⏎" : input
        
        DispatchQueue.main.async {
            self.outputLog.append(LogMessage(text: visualLog, isUser: true))
        }
    }
    
    func sendInterrupt() {
        process?.interrupt()
    }
    
    func stop() {
        process?.terminate()
    }
    
    private let MAX_HISTORY = 200

    func appendOutput(_ text: String) {
        if var last = outputLog.last, !last.isUser {
            outputLog.removeLast()
            
            // If the single message block is getting too huge (>10k chars),
            // stop merging and start a new block to prevent UI lag.
            if last.text.count > 10_000 {
                outputLog.append(last)
                let newMessage = LogMessage(text: text, isUser: false) // Start fresh
                outputLog.append(newMessage)
            } else {
                last.text += text
                outputLog.append(last)
            }
        } else {
            let message = LogMessage(text: text, isUser: false)
            outputLog.append(message)
        }
        
        // If we have too many messages, remove the oldest ones
        if outputLog.count > MAX_HISTORY {
            outputLog.removeFirst(outputLog.count - MAX_HISTORY)
        }
    }
}
