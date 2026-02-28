//
//  FocusDeskUITests.swift
//  FocusDeskUITests
//
//  Created by Viego Zhang on 2025/12/13.
//

import XCTest

final class FocusDeskUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    /*
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }
     */
    
    /*
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
     */
    
    // 注意 ui 测试会影响到真实数据，所以每次启动都要进行数据清理
    
    func testCreateTask() {
        
        let app = XCUIApplication()
        app.launchArguments += ["-uiTesting"]
        app.launch()
        
        // 点击添加 task 按钮
        app.buttons["add_task_button"].firstMatch.tap()
        
        XCTAssertTrue(app.staticTexts["Untitled Task1"].exists)
        
        // 点击 add 后 textField 才出现，需要等待
        // 注意：所有新出现的 UI 元素都要 waitForExistence
        
        let TEXT = app.staticTexts["Untitled Task1"]
        TEXT.tap()
        TEXT.tap()
        
        let textfield = app.textFields["task_input_field"]
        XCTAssertTrue(textfield.waitForExistence(timeout: 2))
        
        textfield.typeText("This is for UI test\n")
        XCTAssertTrue(app.staticTexts["This is for UI test"].exists)
        
        // 验证 toggle 功能
        let firstToggle = app.buttons["task_toggle_button"].firstMatch
        firstToggle.tap()
        
        XCTAssertTrue(firstToggle.isSelected)
        
        // 验证 delete 功能
        let text = app.staticTexts["This is for UI test"]
        text.rightClick()
        
        let delete = app.menuItems["delete_button"]
        XCTAssertTrue(delete.waitForExistence(timeout: 2))
        delete.tap()
        
        XCTAssertFalse(app.staticTexts["This is for UI test"].exists)
        
        
    }
    
    
    
}
