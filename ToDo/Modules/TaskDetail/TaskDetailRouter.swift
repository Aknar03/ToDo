import Foundation
import UIKit

final class TaskDetailRouter: TaskDetailRouterProtocol {
    
    // MARK: - Create Module
    
    static func createModule(with task: Task?) -> UIViewController {
        let view = TaskDetailViewController()
        let presenter = TaskDetailPresenter()
        let interactor = TaskDetailInteractor()
        let router = TaskDetailRouter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        interactor.task = task
        
        return view
    }
    
    // MARK: - Navigation
    
    func dismissView(from view: TaskDetailViewProtocol) {
        if let viewController = view as? UIViewController {
            viewController.navigationController?.popViewController(animated: true)
        }
    }
}
