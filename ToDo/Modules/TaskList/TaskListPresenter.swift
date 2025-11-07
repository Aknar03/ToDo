import Foundation

final class TaskListPresenter: TaskListPresenterProtocol {
    
    weak var view: TaskListViewProtocol?
    var interactor: TaskListInteractorInputProtocol?
    var router: TaskListRouterProtocol?
    
    private var tasks: [Task] = []
    
    // MARK: - View Events
    
    func viewDidLoad() {
        view?.showLoading()
        interactor?.loadTasks()
    }
    
    func refreshTasks() {
        view?.showLoading()
        interactor?.loadTasks()
    }
    
    func searchTasks(query: String) {
        if query.isEmpty {
            view?.showTasks(tasks)
        } else {
            interactor?.searchTasks(query: query)
        }
    }
    
    func toggleTaskCompletion(at index: Int) {
        guard index < tasks.count else { return }
        let task = tasks[index]
        interactor?.toggleTaskCompletion(taskId: task.id)
    }
    
    func deleteTask(at index: Int) {
        guard index < tasks.count else { return }
        let task = tasks[index]
        interactor?.deleteTask(taskId: task.id)
    }
    
    func didSelectTask(at index: Int) {
        guard index < tasks.count else { return }
        let task = tasks[index]
        router?.navigateToTaskDetail(with: task, from: view!)
    }
    
    func didTapAddTask() {
        router?.navigateToTaskDetail(with: nil, from: view!)
    }
}

// MARK: - Interactor Output

extension TaskListPresenter: TaskListInteractorOutputProtocol {
    
    func didLoadTasks(_ tasks: [Task]) {
        self.tasks = tasks
        view?.hideLoading()
        view?.showTasks(tasks)
    }
    
    func didFailToLoadTasks(with error: Error) {
        view?.hideLoading()
        view?.showError(error.localizedDescription)
    }
    
    func didToggleTaskCompletion() {
        // Обновляем список задач
        interactor?.loadTasks()
    }
    
    func didDeleteTask() {
        // Обновляем список задач
        interactor?.loadTasks()
    }
    
    func didSearchTasks(_ tasks: [Task]) {
        view?.showTasks(tasks)
    }
}
