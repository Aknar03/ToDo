import Foundation

final class TaskDetailPresenter: TaskDetailPresenterProtocol {
    
    weak var view: TaskDetailViewProtocol?
    var interactor: TaskDetailInteractorInputProtocol?
    var router: TaskDetailRouterProtocol?
    
    // MARK: - View Events
    
    func viewDidLoad() {
        if let task = interactor?.task {
            view?.displayTask(task)
        }
    }
    
    func saveTask(title: String, description: String?) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            view?.showError("Название задачи не может быть пустым")
            return
        }
        
        interactor?.saveTask(title: title, description: description)
    }
    
    func didTapClose() {
        router?.dismissView(from: view!)
    }
}

// MARK: - Interactor Output

extension TaskDetailPresenter: TaskDetailInteractorOutputProtocol {
    
    func didSaveTask() {
        view?.showSaveSuccess()
        router?.dismissView(from: view!)
    }
    
    func didFailToSaveTask(with error: Error) {
        view?.showError("Не удалось сохранить задачу: \(error.localizedDescription)")
    }
}
