//
//  CalculatorTests.swift
//  CalculatorTests
//
//  Created by Mak Chun Hin on 28/08/2025.
//

import Testing
@testable import Calculator

struct CalculatorTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
        var cal = Calculator()
        let str = "-PI+55*.2"

        cal.input(str: str)
        do{
            try cal.parse()
        }catch {
            print("Unexpected error: \(error).")
        }
    }

}
