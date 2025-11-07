import Foundation
import UIKit

final class TaskListRouter: TaskListRouterProtocol {
    
    // MARK: - Create Module
    
    static func createModule() -> UIViewController {
        let view = TaskListViewController()
        let presenter = TaskListPresenter()
        let interactor = TaskListInteractor()
        let router = TaskListRouter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        
        let navigationController = UINavigationController(rootViewController: view)
        return navigationController
    }
    
    // MARK: - Navigation
    
    func navigateToTaskDetail(with task: Task?, from view: TaskListViewProtocol) {
        let taskDetailVC = TaskDetailRouter.createModule(with: task)
        
        if let viewController = view as? UIViewController {
            viewController.navigationController?.pushViewController(taskDetailVC, animated: true)
        }
    }
}
