import Foundation
import UIKit

// MARK: - View Protocol

protocol TaskDetailViewProtocol: AnyObject {
    var presenter: TaskDetailPresenterProtocol? { get set }
    
    func displayTask(_ task: Task)
    func showSaveSuccess()
    func showError(_ message: String)
}

// MARK: - Presenter Protocol

protocol TaskDetailPresenterProtocol: AnyObject {
    var view: TaskDetailViewProtocol? { get set }
    var interactor: TaskDetailInteractorInputProtocol? { get set }
    var router: TaskDetailRouterProtocol? { get set }
    
    func viewDidLoad()
    func saveTask(title: String, description: String?)
    func didTapClose()
}

// MARK: - Interactor Input Protocol

protocol TaskDetailInteractorInputProtocol: AnyObject {
    var presenter: TaskDetailInteractorOutputProtocol? { get set }
    var task: Task? { get set }
    
    func saveTask(title: String, description: String?)
}

// MARK: - Interactor Output Protocol

protocol TaskDetailInteractorOutputProtocol: AnyObject {
    func didSaveTask()
    func didFailToSaveTask(with error: Error)
}

// MARK: - Router Protocol

protocol TaskDetailRouterProtocol: AnyObject {
    static func createModule(with task: Task?) -> UIViewController
    
    func dismissView(from view: TaskDetailViewProtocol)
}
