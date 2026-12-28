//
//  CatDictionaryTests.swift
//  CatDictionaryTests
//
//  Created by Jayden Jang on 2023/05/07.
//

import XCTest
@testable import CatDictionary

final class CatDictionaryTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testDemoExploreUsesLocalData() {
        let result = expectation(description: "Explore fixture")
        NetworkManager.shared.fetchMainCatList { cats, error in
            XCTAssertNil(error)
            XCTAssertEqual(cats?.count, 21)
            XCTAssertTrue(cats?.allSatisfy { $0.imageUrl?.hasPrefix("catdictionary-demo://") == true } == true)
            result.fulfill()
        }
        wait(for: [result], timeout: 5)
    }

    func testDemoCategories() {
        let result = expectation(description: "Category fixture")
        NetworkManager.shared.fetchCategoty { categories, error in
            XCTAssertNil(error)
            XCTAssertEqual(categories?.count, 3)
            result.fulfill()
        }
        wait(for: [result], timeout: 5)
    }

    func testDemoFavorites() {
        let result = expectation(description: "Favorites fixture")
        NetworkManager.shared.fetchStarList { favorites, error in
            XCTAssertNil(error)
            XCTAssertEqual(favorites?.first?.image?.imageId, "demo-1")
            result.fulfill()
        }
        wait(for: [result], timeout: 5)
    }

    func testDemoZeroLimitAndUnsupportedRequest() throws {
        let empty = URLRequest(url: try XCTUnwrap(URL(string: "https://api.thecatapi.com/v1/images/search?limit=0")))
        let (emptyStatus, data) = DemoURLProtocol.fixture(for: empty)
        XCTAssertEqual(emptyStatus, 200)
        XCTAssertEqual((data as? [[String: String]])?.count, 0)

        var upload = URLRequest(url: try XCTUnwrap(URL(string: "https://api.thecatapi.com/v1/images/upload")))
        upload.httpMethod = "POST"
        XCTAssertEqual(DemoURLProtocol.fixture(for: upload).0, 405)
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

}
