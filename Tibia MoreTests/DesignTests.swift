//
//  DesignTests.swift
//  Tibia MoreTests
//

import CoreText
import XCTest
@testable import Tibia_More

final class DesignTests: XCTestCase {

    /// iOS falls back to another font without an error when one is missing from the app or from `UIAppFonts`.
    func testFontsAreInTheApp() {
        for font in AppFont.allCases {
            for isBoldText in [false, true] {
                let name = font.name(isBoldText: isBoldText)
                let found = CTFontCopyPostScriptName(CTFontCreateWithName(name as CFString, font.size, nil)) as String
                
                XCTAssertEqual(found, name)
            }
        }
    }

    func testVocationFromTheAPI() {
        XCTAssertEqual(Vocation(name: "Knight"), .knight)
        XCTAssertEqual(Vocation(name: "Elite Knight"), .knight)
        XCTAssertEqual(Vocation(name: "Royal Paladin"), .paladin)
        XCTAssertEqual(Vocation(name: "Master Sorcerer"), .sorcerer)
        XCTAssertEqual(Vocation(name: "Elder Druid"), .druid)
        XCTAssertEqual(Vocation(name: "Exalted Monk"), .monk)
        XCTAssertNil(Vocation(name: "None"))
        XCTAssertNil(Vocation(name: ""))
    }

}
