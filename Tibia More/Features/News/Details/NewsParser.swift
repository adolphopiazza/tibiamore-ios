//
//  NewsParser.swift
//  Tibia More
//

import Foundation

/// A piece of a news text, in the order it is read.
enum NewsBlock: Equatable {
    case paragraph(AttributedString)
    case heading(AttributedString)
    case listItem(AttributedString, marker: String, level: Int)
    /// `title` shows on the website when the mouse is over the image. `link` is what opens when the player taps the image, usually a larger one.
    case image(URL, title: String?, link: URL?)
    case video(URL)
    /// A table row with only text. Other tables are there for the layout, so their content is read as normal text.
    case row([AttributedString])
}

/// Turns the HTML of the news into text, images and links that SwiftUI can show.
/// It knows the tags that Tibia.com uses. The text inside any other tag is kept.
struct NewsParser {
    
    private struct List {
        let isOrdered: Bool
        var count = 0
    }
    
    private struct TableRow {
        /// Where the blocks of each cell start.
        var cellStarts: [Int] = []
    }
    
    private var blocks: [NewsBlock] = []
    private var text = AttributedString()
    /// Images in the middle of a text, with the length of the text before them.
    private var pendingImages: [(image: NewsBlock, position: Int)] = []
    
    private var boldLevel = 0
    private var italicLevel = 0
    private var headingLevel = 0
    private var links: [URL?] = []
    private var lists: [List] = []
    private var marker = ""
    private var rows: [TableRow] = []
    
    private init() {}
    
    static func blocks(from html: String) -> [NewsBlock] {
        var parser = NewsParser()
        parser.parse(html)
        return parser.blocks
    }
    
    // MARK: - Reading the HTML
    
    private mutating func parse(_ html: String) {
        var rest = html[...]
        
        while let start = rest.firstIndex(of: "<") {
            add(rest[..<start])
            rest = rest[start...]
            
            if rest.hasPrefix("<!--") {
                rest = rest.range(of: "-->").map { rest[$0.upperBound...] } ?? ""
                continue
            }
            
            guard let next = rest.dropFirst().first, next.isLetter || next == "/" || next == "!" else {
                add("<") // Not a tag, such as in "level < 100"
                rest = rest.dropFirst()
                continue
            }
            
            guard let end = endOfTag(in: rest) else {
                rest = "" // An unfinished tag
                break
            }
            
            let tag = rest[rest.index(after: start)..<end]
            rest = rest[rest.index(after: end)...]
            
            let isClosing = tag.hasPrefix("/")
            let name = tag.drop(while: { $0 == "/" }).prefix(while: { $0.isLetter || $0.isNumber }).lowercased()
            
            if isClosing {
                close(name)
            } else {
                open(name, attributes: attributes(of: tag))
            }
        }
        
        add(rest)
        finishText()
    }
    
    /// The `>` that ends the tag, which isn't one inside quotes.
    private func endOfTag(in html: Substring) -> Substring.Index? {
        var quote: Character?
        
        return html.indices.first { index in
            let character = html[index]
            
            if let openQuote = quote {
                if character == openQuote { quote = nil }
                return false
            }
            
            if character == "\"" || character == "'" {
                quote = character
            }
            
            return character == ">"
        }
    }
    
    private func attributes(of tag: Substring) -> [String: String] {
        return tag.matches(of: #/([\w-]+)\s*=\s*"([^"]*)"/#).reduce(into: [:]) { result, match in
            result[match.1.lowercased()] = decode(String(match.2))
        }
    }
    
    private func decode(_ text: String) -> String {
        guard text.contains("&") else { return text }
        let names = ["amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " "]
        
        return text.replacing(#/&(#x?)?(\w+);/#) { match -> String in
            let value = String(match.2)
            
            guard let prefix = match.1 else {
                return names[value] ?? String(match.0)
            }
            
            let code = prefix == "#" ? UInt32(value) : UInt32(value, radix: 16)
            return code.flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? String(match.0)
        }
    }
    
    // MARK: - Tags
    
    private mutating func open(_ name: String, attributes: [String: String]) {
        switch name {
        case "b", "strong":
            boldLevel += 1
        case "i", "em":
            italicLevel += 1
        case "a":
            links.append(attributes["href"].flatMap(url(from:)))
        case "br":
            addLineBreak()
        case "img":
            addImage(attributes)
        case "iframe":
            addVideo(attributes)
        case "h1", "h2", "h3", "h4", "h5", "h6":
            finishText()
            headingLevel += 1
        case "ul", "ol":
            finishText()
            lists.append(List(isOrdered: name == "ol"))
        case "li":
            finishText()
            startListItem()
        case "tr":
            finishText()
            rows.append(TableRow())
        case "td", "th":
            finishText()
            guard !rows.isEmpty else { return }
            rows[rows.count - 1].cellStarts.append(blocks.count)
        default:
            finishTextIfBlock(name)
        }
    }
    
    private mutating func close(_ name: String) {
        switch name {
        case "b", "strong":
            boldLevel = max(boldLevel - 1, 0)
        case "i", "em":
            italicLevel = max(italicLevel - 1, 0)
        case "a":
            _ = links.popLast()
        case "h1", "h2", "h3", "h4", "h5", "h6":
            finishText()
            headingLevel = max(headingLevel - 1, 0)
        case "ul", "ol":
            finishText()
            _ = lists.popLast()
        case "li", "td", "th":
            finishText()
            marker = ""
        case "tr":
            finishText()
            finishRow()
        default:
            finishTextIfBlock(name)
        }
    }
    
    private mutating func finishTextIfBlock(_ name: String) {
        if ["p", "div", "center", "table", "caption", "figure", "figcaption", "blockquote", "hr"].contains(name) {
            finishText()
        }
    }
    
    private mutating func startListItem() {
        guard !lists.isEmpty else { return }
        lists[lists.count - 1].count += 1
        
        let list = lists[lists.count - 1]
        marker = list.isOrdered ? "\(list.count)." : "•"
    }
    
    /// Rows with several texts stay together, so that a price stays next to its product.
    private mutating func finishRow() {
        guard let row = rows.popLast(), row.cellStarts.count > 1 else { return }
        let ends = row.cellStarts.dropFirst() + [blocks.count]
        var cells: [AttributedString] = []
        
        for (start, end) in zip(row.cellStarts, ends) {
            guard end - start <= 1 else { return }
            
            switch start < end ? blocks[start] : nil {
            case nil:
                cells.append(AttributedString())
            case .paragraph(let text), .heading(let text):
                cells.append(text)
            default:
                return
            }
        }
        
        blocks.removeSubrange(row.cellStarts[0]...)
        
        if cells.contains(where: { !$0.characters.isEmpty }) {
            blocks.append(.row(cells))
        }
    }
    
    // MARK: - Content
    
    private mutating func add(_ html: Substring) {
        var result = ""
        var endsWithSpace = text.characters.last?.isWhitespace ?? true
        
        // Like in a browser, any number of spaces and lines is one space
        for character in html {
            if !character.isWhitespace {
                result.append(character)
            } else if !endsWithSpace {
                result.append(" ")
            }
            
            endsWithSpace = character.isWhitespace
        }
        
        guard !result.isEmpty else { return }
        var addition = AttributedString(decode(result))
        var intent: InlinePresentationIntent = []
        
        if boldLevel > 0 { intent.insert(.stronglyEmphasized) }
        if italicLevel > 0 { intent.insert(.emphasized) }
        
        addition.inlinePresentationIntent = intent.isEmpty ? nil : intent
        addition.link = links.last ?? nil
        text += addition
    }
    
    /// Two line breaks start a new paragraph.
    private mutating func addLineBreak() {
        trimText()
        guard let last = text.characters.last else { return }
        
        if last == "\n" {
            finishText()
        } else {
            text += AttributedString("\n")
        }
    }
    
    private mutating func addImage(_ attributes: [String: String]) {
        guard let url = attributes["src"].flatMap(url(from:)) else { return }
        let larger = attributes["onclick"]?.firstMatch(of: #/https?://[^'"]+/#).map { String($0.0) }
        let image = NewsBlock.image(url, title: attributes["title"], link: (links.last ?? nil) ?? larger.flatMap(self.url(from:)))
        
        if text.characters.isEmpty || text.characters.last == "\n" {
            finishText()
            blocks.append(image)
        } else {
            pendingImages.append((image, text.characters.count))
        }
    }
    
    private mutating func addVideo(_ attributes: [String: String]) {
        guard let url = attributes["src"].flatMap(url(from:)) else { return }
        finishText()
        
        if url.host()?.contains("youtube") == true, let watch = URL(string: "https://www.youtube.com/watch?v=\(url.lastPathComponent)") {
            blocks.append(.video(watch))
        } else {
            blocks.append(.video(url))
        }
    }
    
    private mutating func finishText() {
        while text.characters.last?.isWhitespace == true {
            text.characters.removeLast()
        }
        
        // The website puts some images beside a text, in the middle of a sentence. Here they go above it.
        let length = text.characters.count
        blocks += pendingImages.filter { $0.position < length }.map(\.image)
        
        if length > 0 {
            if headingLevel > 0 {
                blocks.append(.heading(text))
            } else if !lists.isEmpty {
                blocks.append(.listItem(text, marker: marker, level: lists.count))
                marker = "" // The next paragraph of the same item doesn't have one
            } else {
                blocks.append(.paragraph(text))
            }
        }
        
        blocks += pendingImages.filter { $0.position >= length }.map(\.image)
        pendingImages = []
        text = AttributedString()
    }
    
    /// Removes the space before a line break.
    private mutating func trimText() {
        if text.characters.last == " " {
            text.characters.removeLast()
        }
    }
    
    /// Only web addresses. The ones without a site are from Tibia.com.
    private func url(from text: String) -> URL? {
        guard let url = URL(string: text, relativeTo: .tibiaURL)?.absoluteURL,
              url.scheme == "https" || url.scheme == "http" else { return nil }
        return url
    }
    
}
