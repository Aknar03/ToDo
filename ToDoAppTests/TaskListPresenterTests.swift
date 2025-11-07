import XCTest
@testable import ToDoApp

// ВАЖНО: Этот файл должен находиться в Test Target (ToDoAppTests),
// а НЕ в основном таргете приложения!

// MARK: - Mock View

final class MockTaskListView: TaskListViewProtocol {
    var presenter: TaskListPresenterProtocol?
    
    var showTasksCalled = false
    var showLoadingCalled = false
    var hideLoadingCalled = false
    var showErrorCalled = false
    var lastTasks: [Task] = []
    var lastError: String?
    
    func showTasks(_ tasks: [Task]) {
        showTasksCalled = true
        lastTasks = tasks
    }
    
    func showLoading() {
        showLoadingCalled = true
    }
    
    func hideLoading() {
        hideLoadingCalled = true
    }
    
    func showError(_ message: String) {
        showErrorCalled = true
        lastError = message
    }
    
    func updateTask(at index: Int) {}
    func deleteTask(at index: Int) {}
}

// MARK: - Mock Interactor

final class MockTaskListInteractor: TaskListInteractorInputProtocol {
    var presenter: TaskListInteractorOutputProtocol?
    
    var loadTasksCalled = false
    var searchTasksCalled = false
    var toggleCompletionCalled = false
    var deleteTaskCalled = false
    
    func loadTasks() {
        loadTasksCalled = true
    }
    
    func searchTasks(query: String) {
        searchTasksCalled = true
    }
    
    func toggleTaskCompletion(taskId: Int64) {
        toggleCompletionCalled = true
    }
    
    func deleteTask(taskId: Int64) {
        deleteTaskCalled = true
    }
}

// MARK: - Mock Router

final class MockTaskListRouter: TaskListRouterProtocol {
    var navigateToTaskDetailCalled = false
    var lastTask: Task?
    
    static func createModule() -> UIViewController {
        return UIViewController()
    }
    
    func navigateToTaskDetail(with task: Task?, from view: TaskListViewProtocol) {
        navigateToTaskDetailCalled = true
        lastTask = task
    }
}

// MARK: - Tests

final class TaskListPresenterTests: XCTestCase {
    
    var sut: TaskListPresenter!
    var mockView: MockTaskListView!
    var mockInteractor: MockTaskListInteractor!
    var mockRouter: MockTaskListRouter!
    
    override func setUp() {
        super.setUp()
        
        sut = TaskListPresenter()
        mockView = MockTaskListView()
        mockInteractor = MockTaskListInteractor()
        mockRouter = MockTaskListRouter()
        
        sut.view = mockView
        sut.interactor = mockInteractor
        sut.router = mockRouter
        mockInteractor.presenter = sut
    }
    
    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        mockRouter = nil
        super.tearDown()
    }
    
    // MARK: - View Did Load Tests
    
    func testViewDidLoad_CallsShowLoadingAndLoadTasks() {
        // When
        sut.viewDidLoad()
        
        // Then
        XCTAssertTrue(mockView.showLoadingCalled, "Should call showLoading on view")
        XCTAssertTrue(mockInteractor.loadTasksCalled, "Should call loadTasks on interactor")
    }
    
    // MARK: - Load Tasks Tests
    
    func testDidLoadTasks_UpdatesViewWithTasks() {
        // Given
        let tasks = [
            Task(id: 1, title: "Task 1", description: nil, createdAt: Date(), isCompleted: false, userId: 1),
            Task(id: 2, title: "Task 2", description: nil, createdAt: Date(), isCompleted: true, userId: 1)
        ]
        
        // When
        sut.didLoadTasks(tasks)
        
        // Then
        XCTAssertTrue(mockView.hideLoadingCalled, "Should hide loading")
        XCTAssertTrue(mockView.showTasksCalled, "Should show tasks")
        XCTAssertEqual(mockView.lastTasks.count, 2, "Should display 2 tasks")
    }
    
    func testDidFailToLoadTasks_ShowsError() {
        // Given
        let error = NSError(domain: "TestError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Test error"])
        
        // When
        sut.didFailToLoadTasks(with: error)
        
        // Then
        XCTAssertTrue(mockView.hideLoadingCalled, "Should hide loading")
        XCTAssertTrue(mockView.showErrorCalled, "Should show error")
        XCTAssertNotNil(mockView.lastError, "Error message should not be nil")
    }
    
    // MARK: - Search Tests
    
    func testSearchTasks_WithEmptyQuery_ShowsAllTasks() {
        // Given
        let tasks = [
            Task(id: 1, title: "Task 1", description: nil, createdAt: Date(), isCompleted: false, userId: 1)
        ]
        sut.didLoadTasks(tasks)
        mockView.showTasksCalled = false
        
        // When
        sut.searchTasks(query: "")
        
        // Then
        XCTAssertTrue(mockView.showTasksCalled, "Should show tasks")
        XCTAssertFalse(mockInteractor.searchTasksCalled, "Should not call interactor search")
    }
    
    func testSearchTasks_WithQuery_CallsInteractor() {
        // When
        sut.searchTasks(query: "test")
        
        // Then
        XCTAssertTrue(mockInteractor.searchTasksCalled, "Should call interactor search")
    }
    
    // MARK: - Toggle Completion Tests
    
    func testToggleTaskCompletion_CallsInteractor() {
        // Given
        let tasks = [
            Task(id: 1, title: "Task 1", description: nil, createdAt: Date(), isCompleted: false, userId: 1)
        ]
        sut.didLoadTasks(tasks)
        
        // When
        sut.toggleTaskCompletion(at: 0)
        
        // Then
        XCTAssertTrue(mockInteractor.toggleCompletionCalled, "Should call toggle completion")
    }
    
    // MARK: - Delete Task Tests
    
    func testDeleteTask_CallsInteractor() {
        // Given
        let tasks = [
            Task(id: 1, title: "Task 1", description: nil, createdAt: Date(), isCompleted: false, userId: 1)
        ]
        sut.didLoadTasks(tasks)
        
        // When
        sut.deleteTask(at: 0)
        
        // Then
        XCTAssertTrue(mockInteractor.deleteTaskCalled, "Should call delete task")
    }
    
    // MARK: - Navigation Tests
    
    func testDidSelectTask_NavigatesToDetail() {
        // Given
        let task = Task(id: 1, title: "Task 1", description: nil, createdAt: Date(), isCompleted: false, userId: 1)
        sut.didLoadTasks([task])
        
        // When
        sut.didSelectTask(at: 0)
        
        // Then
        XCTAssertTrue(mockRouter.navigateToTaskDetailCalled, "Should navigate to detail")
        XCTAssertEqual(mockRouter.lastTask?.id, task.id, "Should pass correct task")
    }
    
    func testDidTapAddTask_NavigatesToDetailWithNilTask() {
        // When
        sut.didTapAddTask()
        
        // Then
        XCTAssertTrue(mockRouter.navigateToTaskDetailCalled, "Should navigate to detail")
        XCTAssertNil(mockRouter.lastTask, "Should pass nil task for new task")
    }
}
