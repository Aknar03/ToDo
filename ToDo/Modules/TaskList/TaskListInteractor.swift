import Foundation

final class TaskListInteractor: TaskListInteractorInputProtocol {
    
    weak var presenter: TaskListInteractorOutputProtocol?
    
    private let networkService: NetworkServiceProtocol
    private let coreDataService: CoreDataServiceProtocol
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared,
         coreDataService: CoreDataServiceProtocol = CoreDataService()) {
        self.networkService = networkService
        self.coreDataService = coreDataService
    }
    
    // MARK: - Load Tasks
    
    func loadTasks() {
        // Проверяем, первый ли это запуск
        if coreDataService.isFirstLaunch() {
            // Загружаем данные из API
            loadTasksFromAPI()
        } else {
            // Загружаем из CoreData
            loadTasksFromCoreData()
        }
    }
    
    private func loadTasksFromAPI() {
        // Используем GCD для фоновой загрузки
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            self.networkService.fetchTodos { [weak self] result in
                guard let self = self else { return }
                
                switch result {
                case .success(let todos):
                    // Сохраняем в CoreData
                    self.coreDataService.saveTodos(todos) { saveResult in
                        switch saveResult {
                        case .success:
                            self.coreDataService.setFirstLaunchCompleted()
                            self.loadTasksFromCoreData()
                        case .failure(let error):
                            DispatchQueue.main.async {
                                self.presenter?.didFailToLoadTasks(with: error)
                            }
                        }
                    }
                    
                case .failure(let error):
                    DispatchQueue.main.async {
                        self.presenter?.didFailToLoadTasks(with: error)
                    }
                }
            }
        }
    }
    
    private func loadTasksFromCoreData() {
        coreDataService.fetchTasks { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let tasks):
                self.presenter?.didLoadTasks(tasks)
            case .failure(let error):
                self.presenter?.didFailToLoadTasks(with: error)
            }
        }
    }
    
    // MARK: - Search Tasks
    
    func searchTasks(query: String) {
        coreDataService.searchTasks(query: query) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let tasks):
                self.presenter?.didSearchTasks(tasks)
            case .failure(let error):
                self.presenter?.didFailToLoadTasks(with: error)
            }
        }
    }
    
    // MARK: - Toggle Completion
    
    func toggleTaskCompletion(taskId: Int64) {
        coreDataService.toggleTaskCompletion(id: taskId) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.presenter?.didToggleTaskCompletion()
            case .failure(let error):
                self.presenter?.didFailToLoadTasks(with: error)
            }
        }
    }
    
    // MARK: - Delete Task
    
    func deleteTask(taskId: Int64) {
        coreDataService.deleteTask(id: taskId) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.presenter?.didDeleteTask()
            case .failure(let error):
                self.presenter?.didFailToLoadTasks(with: error)
            }
        }
    }
}
