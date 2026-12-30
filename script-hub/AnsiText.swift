//
//  AnsiText.swift
//  script-hub
//
//  Created by Janice Wong on 1/2/26.
//

import SwiftUI

struct AnsiText: View {
    let text: String
    let fontSize: Double
    
    var body: some View {
        Text(Self.parseAnsi(text, fontSize: fontSize))
            .textSelection(.enabled)
    }
    
    static func parseAnsi(_ input: String, fontSize: Double) -> AttributedString {
        var finalString = AttributedString("")
        
        let standardFont = Font.system(size: fontSize, weight: .regular, design: .monospaced)
        let boldFont = Font.system(size: fontSize, weight: .bold, design: .monospaced)
        
        var currentContainer = AttributeContainer()
        currentContainer.font = standardFont
        currentContainer.foregroundColor = .primary
        
        let segments = input.components(separatedBy: "\u{001B}[")
        
        for (index, segment) in segments.enumerated() {
            if index == 0 {
                var firstChunk = AttributedString(segment)
                firstChunk.mergeAttributes(currentContainer)
                finalString.append(firstChunk)
                continue
            }
            
            guard let finalIndex = segment.firstIndex(where: { char in
                guard let ascii = char.asciiValue else { return false }
                return (0x40...0x7E).contains(ascii)
            }) else {
                var rawChunk = AttributedString(segment)
                rawChunk.mergeAttributes(currentContainer)
                finalString.append(rawChunk)
                continue
            }
            
            let finalChar = segment[finalIndex]
            let codeString = String(segment[..<finalIndex])
            let content = String(segment[segment.index(after: finalIndex)...])
            
            if finalChar == "m" {
                let codes = codeString.isEmpty ? ["0"] : codeString.components(separatedBy: ";")
                for code in codes {
                    switch code {
                    case "0", "":
                        currentContainer = AttributeContainer()
                        currentContainer.foregroundColor = .primary
                        currentContainer.font = standardFont
                    case "1":
                        currentContainer.font = boldFont
                    case "2":
                        currentContainer.foregroundColor = .secondary
                    case "4":
                        currentContainer.underlineStyle = .single
                    case "22":
                        currentContainer.font = standardFont
                    case "24":
                        currentContainer.underlineStyle = nil
                    case "30", "90":
                        currentContainer.foregroundColor = .gray
                    case "31", "91":
                        currentContainer.foregroundColor = .red
                    case "32", "92":
                        currentContainer.foregroundColor = .green
                    case "33", "93":
                        currentContainer.foregroundColor = .yellow
                    case "34", "94":
                        currentContainer.foregroundColor = .blue
                    case "35", "95":
                        currentContainer.foregroundColor = .purple
                    case "36", "96":
                        currentContainer.foregroundColor = .cyan
                    case "37", "97", "39":
                        currentContainer.foregroundColor = .primary
                    default:
                        break
                    }
                }
            }
            
            var styledSub = AttributedString(content)
            styledSub.mergeAttributes(currentContainer)
            finalString.append(styledSub)
        }
        
        return finalString
    }
}
