//
//  NewsParserTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

final class NewsParserTests: XCTestCase {

    private func paragraph(_ text: String) -> NewsBlock {
        return .paragraph(AttributedString(text))
    }

    func testParagraphsAndLineBreaks() {
        let blocks = NewsParser.blocks(from: "<p>\n  Dear   Tibians,</p><p></p><p>One <br/>two<br/><br/>three</p>")
        XCTAssertEqual(blocks, [paragraph("Dear Tibians,"), paragraph("One\ntwo"), paragraph("three")])
    }

    func testEntities() {
        XCTAssertEqual(NewsParser.blocks(from: "Kruzak&#39;s &amp; &#34;ale&#34; &lt;b&gt; &#x41;&unknown;"), [paragraph("Kruzak's & \"ale\" <b> A&unknown;")])
    }

    func testBoldItalicAndLinks() throws {
        let blocks = NewsParser.blocks(from: "A <b>big <i>day</i></b> on <a href=\"https://www.tibia.com/news/?subtopic=newsarchive&amp;id=9030\">Tibia</a>")
        guard case .paragraph(let text) = try XCTUnwrap(blocks.first) else { return XCTFail("Not a paragraph") }

        XCTAssertEqual(String(text.characters), "A big day on Tibia")
        XCTAssertEqual(text.runs.map(\.inlinePresentationIntent), [nil, .stronglyEmphasized, [.stronglyEmphasized, .emphasized], nil, nil])
        XCTAssertEqual(text.runs.compactMap(\.link), [URL(string: "https://www.tibia.com/news/?subtopic=newsarchive&id=9030")])
    }

    func testLists() {
        let blocks = NewsParser.blocks(from: "<ul><li>One<ul><li>Inside</li></ul></li><li><p>Two</p><p>More</p></li></ul><ol><li>A</li><li>B</li></ol>End")
        XCTAssertEqual(blocks, [
            .listItem("One", marker: "•", level: 1),
            .listItem("Inside", marker: "•", level: 2),
            .listItem("Two", marker: "•", level: 1),
            .listItem("More", marker: "", level: 1),
            .listItem("A", marker: "1.", level: 1),
            .listItem("B", marker: "2.", level: 1),
            paragraph("End")
        ])
    }

    func testImageInsideASentenceGoesAboveIt() throws {
        let small = try XCTUnwrap(URL(string: "https://static.tibia.com/small.png"))
        let large = try XCTUnwrap(URL(string: "https://static.tibia.com/large.jpg"))
        let html = "<p>With today's <img src=\"\(small)\" onclick=\"window.open(&#39;\(large)&#39;, &#39;fixes&#39;)\"/>server save</p>"

        XCTAssertEqual(NewsParser.blocks(from: html), [.image(small, title: nil, link: large), paragraph("With today's server save")])
        XCTAssertEqual(NewsParser.blocks(from: "Look:<br/><img src=\"\(small)\"/>"), [paragraph("Look:"), .image(small, title: nil, link: nil)])
        XCTAssertEqual(NewsParser.blocks(from: "<img src=\"\(small)\" title=\"Knight: Sabatons\"/>"), [.image(small, title: "Knight: Sabatons", link: nil)])
        XCTAssertEqual(NewsParser.blocks(from: "Look: <img src=\"\(small)\"/>"), [paragraph("Look:"), .image(small, title: nil, link: nil)])
    }

    func testVideo() throws {
        let blocks = NewsParser.blocks(from: "<center><iframe src=\"https://www.youtube-nocookie.com/embed/6fw4\"></iframe></center>")
        XCTAssertEqual(blocks, [.video(try XCTUnwrap(URL(string: "https://www.youtube.com/watch?v=6fw4")))])
    }

    func testTables() {
        let prices = "<table><tr><th>Coins</th><th>Price</th></tr><tr><td>250</td><td></td></tr></table>"
        XCTAssertEqual(NewsParser.blocks(from: prices), [.row(["Coins", "Price"]), .row(["250", ""])])

        let layout = "<table><tr><td colspan=\"3\"><h1>Title</h1><p>Text</p></td></tr><tr><td><p>A</p><p>B</p></td><td>C</td></tr></table>"
        XCTAssertEqual(NewsParser.blocks(from: layout), [.heading("Title"), paragraph("Text"), paragraph("A"), paragraph("B"), paragraph("C")])
    }

    func testBrokenHTML() {
        XCTAssertEqual(NewsParser.blocks(from: "</b></li></tr><!-- note --><p>Fine<unknown> text"), [paragraph("Fine text")])
        XCTAssertEqual(NewsParser.blocks(from: "<p>Level < 100 only</p>"), [paragraph("Level < 100 only")])
        XCTAssertEqual(NewsParser.blocks(from: "<tr>Note<td>A</td><td>B</td></tr>"), [paragraph("Note"), .row(["A", "B"])])
        XCTAssertEqual(NewsParser.blocks(from: "Before <img src="), [paragraph("Before")])
        XCTAssertEqual(NewsParser.blocks(from: "<a href=\"javascript:alert(1)\">Text</a>"), [paragraph("Text")])
        XCTAssertEqual(NewsParser.blocks(from: ""), [])
    }

    func testLinksToOtherNewsOpenInTheApp() throws {
        let news = try XCTUnwrap(URL(string: "https://www.tibia.com/news/?subtopic=newsarchive&id=8912"))
        let other = try XCTUnwrap(URL(string: "https://www.tibiaqa.com"))

        XCTAssertEqual(NavigationRoutes.News(url: news), .details(of: 8912))
        let fake = try XCTUnwrap(URL(string: "https://eviltibia.com/?subtopic=newsarchive&id=8912"))
        XCTAssertEqual(NavigationRoutes.News(url: fake), .browser(with: fake.absoluteString, title: "eviltibia.com"))
        XCTAssertEqual(NavigationRoutes.News(url: other), .browser(with: "https://www.tibiaqa.com", title: "www.tibiaqa.com"))
    }

}
