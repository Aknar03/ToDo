import Foundation
import UIKit

// MARK: - View Protocol

protocol TaskListViewProtocol: AnyObject {
    var presenter: TaskListPresenterProtocol? { get set }
    
    func showTasks(_ tasks: [Task])
    func showLoading()
    func hideLoading()
    func showError(_ message: String)
    func updateTask(at index: Int)
    func deleteTask(at index: Int)
}

// MARK: - Presenter Protocol

protocol TaskListPresenterProtocol: AnyObject {
    var view: TaskListViewProtocol? { get set }
    var interactor: TaskListInteractorInputProtocol? { get set }
    var router: TaskListRouterProtocol? { get set }
    
    func viewDidLoad()
    func refreshTasks()
    func searchTasks(query: String)
    func toggleTaskCompletion(at index: Int)
    func deleteTask(at index: Int)
    func didSelectTask(at index: Int)
    func didTapAddTask()
}

// MARK: - Interactor Input Protocol

protocol TaskListInteractorInputProtocol: AnyObject {
    var presenter: TaskListInteractorOutputProtocol? { get set }
    
    func loadTasks()
    func searchTasks(query: String)
    func toggleTaskCompletion(taskId: Int64)
    func deleteTask(taskId: Int64)
}

// MARK: - Interactor Output Protocol

protocol TaskListInteractorOutputProtocol: AnyObject {
    func didLoadTasks(_ tasks: [Task])
    func didFailToLoadTasks(with error: Error)
    func didToggleTaskCompletion()
    func didDeleteTask()
    func didSearchTasks(_ tasks: [Task])
}

// MARK: - Router Protocol

protocol TaskListRouterProtocol: AnyObject {
    static func createModule() -> UIViewController
    
    func navigateToTaskDetail(with task: Task?, from view: TaskListViewProtocol)
}
