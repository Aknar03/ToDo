import Foundation

final class TaskDetailInteractor: TaskDetailInteractorInputProtocol {
    
    weak var presenter: TaskDetailInteractorOutputProtocol?
    var task: Task?
    
    private let coreDataService: CoreDataServiceProtocol
    
    init(coreDataService: CoreDataServiceProtocol = CoreDataService()) {
        self.coreDataService = coreDataService
    }
    
    // MARK: - Save Task
    
    func saveTask(title: String, description: String?) {
        if let existingTask = task {
            // Обновляем существующую задачу
            var updatedTask = existingTask
            updatedTask.title = title
            updatedTask.description = description
            
            coreDataService.updateTask(updatedTask) { [weak self] result in
                switch result {
                case .success:
                    self?.presenter?.didSaveTask()
                case .failure(let error):
                    self?.presenter?.didFailToSaveTask(with: error)
                }
            }
        } else {
            // Создаем новую задачу
            coreDataService.createTask(title: title, description: description) { [weak self] result in
                switch result {
                case .success:
                    self?.presenter?.didSaveTask()
                case .failure(let error):
                    self?.presenter?.didFailToSaveTask(with: error)
                }
            }
        }
    }
}
