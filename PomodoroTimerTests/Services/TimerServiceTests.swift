import XCTest
import Combine
@testable import PomodoroTimer

class TimerServiceTests: XCTestCase {
    
    var timerService: TimerService!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        timerService = TimerService()
        cancellables = []
    }
    
    override func tearDown() {
        timerService = nil
        cancellables = nil
        super.tearDown()
    }
    
    func testStartTimer() {
        let expectation = XCTestExpectation(description: "Timer starts and updates")
        let duration: TimeInterval = 5
        
        timerService.startTimer(duration: duration)
        
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.timerState, .running)
        
        // Wait for a bit to ensure time updates
        timerService.currentTimePublisher
            .sink { time in
                if time < duration {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
            
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testPauseAndResume() {
        let duration: TimeInterval = 10
        timerService.startTimer(duration: duration)
        
        // Pause
        timerService.pauseTimer()
        XCTAssertFalse(timerService.isRunning)
        XCTAssertEqual(timerService.timerState, .paused)
        
        let pausedTime = timerService.currentTime
        XCTAssertLessThanOrEqual(pausedTime, duration)
        
        // Resume
        timerService.resumeTimer()
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.timerState, .running)
        
        // Verify time continues
        let expectation = XCTestExpectation(description: "Timer continues after resume")
        timerService.currentTimePublisher
            .sink { time in
                if time < pausedTime {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
            
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testStopTimer() {
        timerService.startTimer(duration: 10)
        timerService.stopTimer()
        
        XCTAssertFalse(timerService.isRunning)
        XCTAssertEqual(timerService.timerState, .idle)
        XCTAssertEqual(timerService.currentTime, 0)
    }
    
    func testTimerCompletion() {
        let expectation = XCTestExpectation(description: "Timer completes")
        let duration: TimeInterval = 1 // Short duration for testing
        
        timerService.startTimer(duration: duration)
        
        timerService.timerStatePublisher
            .sink { state in
                if state == .completed {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
            
        wait(for: [expectation], timeout: 2.0)
        
        XCTAssertFalse(timerService.isRunning)
        XCTAssertEqual(timerService.currentTime, 0)
    }
}
