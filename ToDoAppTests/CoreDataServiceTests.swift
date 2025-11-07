import XCTest
import CoreData
@testable import ToDoApp

// ВАЖНО: Этот файл должен находиться в Test Target (ToDoAppTests),
// а НЕ в основном таргете приложения!

final class CoreDataServiceTests: XCTestCase {
    
    var sut: CoreDataService!
    var mockPersistentContainer: NSPersistentContainer!
    
    override func setUp() {
        super.setUp()
        
        // Создаем in-memory persistent container для тестов
        mockPersistentContainer = {
            let container = NSPersistentContainer(name: "ToDoApp")
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
            
            container.loadPersistentStores { description, error in
                if let error = error {
                    fatalError("Failed to load store: \(error)")
                }
            }
            
            return container
        }()
        
        sut = CoreDataService()
    }
    
    override func tearDown() {
        sut = nil
        mockPersistentContainer = nil
        super.tearDown()
    }
    
    // MARK: - Create Task Tests
    
    func testCreateTask_SuccessfullyCreatesTask() {
        // Given
        let expectation = expectation(description: "Task created")
        let title = "Test Task"
        let description = "Test Description"
        
        // When
        sut.createTask(title: title, description: description) { result in
            // Then
            switch result {
            case .success(let task):
                XCTAssertEqual(task.title, title, "Title should match")
                XCTAssertEqual(task.description, description, "Description should match")
                XCTAssertFalse(task.isCompleted, "New task should not be completed")
                expectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        waitForExpectations(timeout: 5)
    }
    
    // MARK: - Fetch Tasks Tests
    
    func testFetchTasks_ReturnsEmptyArrayWhenNoTasks() {
        // Given
        let expectation = expectation(description: "Fetch tasks")
        
        // When
        sut.fetchTasks { result in
            // Then
            switch result {
            case .success(let tasks):
                XCTAssertTrue(tasks.isEmpty, "Should return empty array")
                expectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        waitForExpectations(timeout: 5)
    }
    
    func testFetchTasks_ReturnsCreatedTasks() {
        // Given
        let createExpectation = expectation(description: "Task created")
        let fetchExpectation = expectation(description: "Tasks fetched")
        
        // When - Create a task first
        sut.createTask(title: "Test Task", description: nil) { result in
            if case .success = result {
                createExpectation.fulfill()
            }
        }
        
        wait(for: [createExpectation], timeout: 5)
        
        // Then - Fetch tasks
        sut.fetchTasks { result in
            switch result {
            case .success(let tasks):
                XCTAssertEqual(tasks.count, 1, "Should return 1 task")
                XCTAssertEqual(tasks.first?.title, "Test Task", "Task title should match")
                fetchExpectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        wait(for: [fetchExpectation], timeout: 5)
    }
    
    // MARK: - Update Task Tests
    
    func testUpdateTask_SuccessfullyUpdatesTask() {
        // Given
        let createExpectation = expectation(description: "Task created")
        let updateExpectation = expectation(description: "Task updated")
        var createdTask: Task!
        
        // Create task
        sut.createTask(title: "Original Title", description: nil) { result in
            if case .success(let task) = result {
                createdTask = task
                createExpectation.fulfill()
            }
        }
        
        wait(for: [createExpectation], timeout: 5)
        
        // When - Update task
        var updatedTask = createdTask!
        updatedTask.title = "Updated Title"
        updatedTask.description = "New Description"
        
        sut.updateTask(updatedTask) { result in
            // Then
            switch result {
            case .success:
                updateExpectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        wait(for: [updateExpectation], timeout: 5)
        
        // Verify update
        let fetchExpectation = expectation(description: "Fetch updated task")
        sut.fetchTasks { result in
            if case .success(let tasks) = result {
                XCTAssertEqual(tasks.first?.title, "Updated Title", "Title should be updated")
                XCTAssertEqual(tasks.first?.description, "New Description", "Description should be updated")
                fetchExpectation.fulfill()
            }
        }
        
        wait(for: [fetchExpectation], timeout: 5)
    }
    
    // MARK: - Delete Task Tests
    
    func testDeleteTask_SuccessfullyDeletesTask() {
        // Given
        let createExpectation = expectation(description: "Task created")
        let deleteExpectation = expectation(description: "Task deleted")
        var taskId: Int64!
        
        // Create task
        sut.createTask(title: "Task to Delete", description: nil) { result in
            if case .success(let task) = result {
                taskId = task.id
                createExpectation.fulfill()
            }
        }
        
        wait(for: [createExpectation], timeout: 5)
        
        // When - Delete task
        sut.deleteTask(id: taskId) { result in
            // Then
            switch result {
            case .success:
                deleteExpectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        wait(for: [deleteExpectation], timeout: 5)
        
        // Verify deletion
        let fetchExpectation = expectation(description: "Fetch tasks after deletion")
        sut.fetchTasks { result in
            if case .success(let tasks) = result {
                XCTAssertTrue(tasks.isEmpty, "Task should be deleted")
                fetchExpectation.fulfill()
            }
        }
        
        wait(for: [fetchExpectation], timeout: 5)
    }
    
    // MARK: - Toggle Completion Tests
    
    func testToggleTaskCompletion_TogglesCompletionStatus() {
        // Given
        let createExpectation = expectation(description: "Task created")
        let toggleExpectation = expectation(description: "Completion toggled")
        var taskId: Int64!
        
        // Create task
        sut.createTask(title: "Task to Toggle", description: nil) { result in
            if case .success(let task) = result {
                taskId = task.id
                createExpectation.fulfill()
            }
        }
        
        wait(for: [createExpectation], timeout: 5)
        
        // When - Toggle completion
        sut.toggleTaskCompletion(id: taskId) { result in
            // Then
            switch result {
            case .success:
                toggleExpectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        wait(for: [toggleExpectation], timeout: 5)
        
        // Verify toggle
        let fetchExpectation = expectation(description: "Fetch toggled task")
        sut.fetchTasks { result in
            if case .success(let tasks) = result {
                XCTAssertTrue(tasks.first?.isCompleted ?? false, "Task should be completed")
                fetchExpectation.fulfill()
            }
        }
        
        wait(for: [fetchExpectation], timeout: 5)
    }
    
    // MARK: - Search Tasks Tests
    
    func testSearchTasks_ReturnsMatchingTasks() {
        // Given
        let createExpectation1 = expectation(description: "Task 1 created")
        let createExpectation2 = expectation(description: "Task 2 created")
        let searchExpectation = expectation(description: "Search completed")
        
        // Create tasks
        sut.createTask(title: "Buy groceries", description: "Milk and eggs") { result in
            if case .success = result {
                createExpectation1.fulfill()
            }
        }
        
        sut.createTask(title: "Exercise", description: "Go to gym") { result in
            if case .success = result {
                createExpectation2.fulfill()
            }
        }
        
        wait(for: [createExpectation1, createExpectation2], timeout: 5)
        
        // When - Search for "groceries"
        sut.searchTasks(query: "groceries") { result in
            // Then
            switch result {
            case .success(let tasks):
                XCTAssertEqual(tasks.count, 1, "Should find 1 matching task")
                XCTAssertEqual(tasks.first?.title, "Buy groceries", "Should find correct task")
                searchExpectation.fulfill()
            case .failure(let error):
                XCTFail("Should not fail: \(error)")
            }
        }
        
        wait(for: [searchExpectation], timeout: 5)
    }
    
    // MARK: - First Launch Tests
    
    func testIsFirstLaunch_ReturnsTrueInitially() {
        // When
        let isFirstLaunch = sut.isFirstLaunch()
        
        // Then
        XCTAssertTrue(isFirstLaunch, "Should return true on first launch")
    }
    
    func testSetFirstLaunchCompleted_SetsFlag() {
        // Given
        XCTAssertTrue(sut.isFirstLaunch(), "Should be first launch initially")
        
        // When
        sut.setFirstLaunchCompleted()
        
        // Then
        XCTAssertFalse(sut.isFirstLaunch(), "Should not be first launch after setting flag")
    }
}
