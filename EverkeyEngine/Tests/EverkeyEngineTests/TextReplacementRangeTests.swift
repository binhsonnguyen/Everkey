import XCTest
@testable import EverkeyEngine

final class TextReplacementRangeTests: XCTestCase {

    func testCoversCharactersBeforeCaret() {
        let range = textReplacementRange(backspaceCount: 1, caret: 4, selectionLength: 0)
        XCTAssertEqual(range, NSRange(location: 3, length: 1))
    }

    func testAlsoCoversSelectedAutocompleteSuggestion() {
        let range = textReplacementRange(backspaceCount: 2, caret: 4, selectionLength: 10)
        XCTAssertEqual(range, NSRange(location: 2, length: 12))
    }

    func testRejectsReplacingMoreCharactersThanExistBeforeCaret() {
        XCTAssertNil(textReplacementRange(backspaceCount: 3, caret: 2, selectionLength: 0))
    }

    func testRejectsUnknownCaret() {
        XCTAssertNil(textReplacementRange(backspaceCount: 1, caret: -1, selectionLength: 0))
    }
}
