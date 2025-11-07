import Foundation
import CoreData

// MARK: - Task Model (для презентации)

struct Task {
    let id: Int64
    var title: String
    var description: String?
    var createdAt: Date
    var isCompleted: Bool
    var userId: Int64
}

// MARK: - CoreData Service Protocol

protocol CoreDataServiceProtocol {
    func saveTodos(_ todos: [TodoModel], completion: @escaping (Result<Void, Error>) -> Void)
    func fetchTasks(completion: @escaping (Result<[Task], Error>) -> Void)
    func createTask(title: String, description: String?, completion: @escaping (Result<Task, Error>) -> Void)
    func updateTask(_ task: Task, completion: @escaping (Result<Void, Error>) -> Void)
    func deleteTask(id: Int64, completion: @escaping (Result<Void, Error>) -> Void)
    func toggleTaskCompletion(id: Int64, completion: @escaping (Result<Void, Error>) -> Void)
    func searchTasks(query: String, completion: @escaping (Result<[Task], Error>) -> Void)
    func isFirstLaunch() -> Bool
    func setFirstLaunchCompleted()
}

// MARK: - CoreData Service

final class CoreDataService: CoreDataServiceProtocol {
    
    private let coreDataStack = CoreDataStack.shared
    private let firstLaunchKey = "hasLaunchedBefore"
    
    // MARK: - First Launch
    
    func isFirstLaunch() -> Bool {
        return !UserDefaults.standard.bool(forKey: firstLaunchKey)
    }
    
    func setFirstLaunchCompleted() {
        UserDefaults.standard.set(true, forKey: firstLaunchKey)
    }
    
    // MARK: - Save Todos from API
    
    func saveTodos(_ todos: [TodoModel], completion: @escaping (Result<Void, Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform { [weak self] in
            guard let self = self else { return }
            
            // Очищаем старые данные (опционально)
            let fetchRequest: NSFetchRequest<NSFetchRequestResult> = TaskEntity.fetchRequest()
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            do {
                try context.execute(deleteRequest)
                
                // Сохраняем новые задачи
                for todo in todos {
                    let taskEntity = TaskEntity(context: context)
                    taskEntity.id = Int64(todo.id)
                    taskEntity.title = todo.todo
                    taskEntity.taskDescription = nil
                    taskEntity.createdAt = Date()
                    taskEntity.isCompleted = todo.completed
                    taskEntity.userId = Int64(todo.userId)
                }
                
                try context.save()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Fetch Tasks
    
    func fetchTasks(completion: @escaping (Result<[Task], Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            let fetchRequest: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
            
            do {
                let taskEntities = try context.fetch(fetchRequest)
                let tasks = taskEntities.map { self.convertToTask($0) }
                
                DispatchQueue.main.async {
                    completion(.success(tasks))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Create Task
    
    func createTask(title: String, description: String?, completion: @escaping (Result<Task, Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            // Генерируем уникальный ID
            let newId = Int64(Date().timeIntervalSince1970 * 1000)
            
            let taskEntity = TaskEntity(context: context)
            taskEntity.id = newId
            taskEntity.title = title
            taskEntity.taskDescription = description
            taskEntity.createdAt = Date()
            taskEntity.isCompleted = false
            taskEntity.userId = 1
            
            do {
                try context.save()
                let task = self.convertToTask(taskEntity)
                
                DispatchQueue.main.async {
                    completion(.success(task))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Update Task
    
    func updateTask(_ task: Task, completion: @escaping (Result<Void, Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            let fetchRequest: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "id == %d", task.id)
            
            do {
                let results = try context.fetch(fetchRequest)
                if let taskEntity = results.first {
                    taskEntity.title = task.title
                    taskEntity.taskDescription = task.description
                    taskEntity.isCompleted = task.isCompleted
                    
                    try context.save()
                    
                    DispatchQueue.main.async {
                        completion(.success(()))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Delete Task
    
    func deleteTask(id: Int64, completion: @escaping (Result<Void, Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            let fetchRequest: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "id == %d", id)
            
            do {
                let results = try context.fetch(fetchRequest)
                if let taskEntity = results.first {
                    context.delete(taskEntity)
                    try context.save()
                    
                    DispatchQueue.main.async {
                        completion(.success(()))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Toggle Completion
    
    func toggleTaskCompletion(id: Int64, completion: @escaping (Result<Void, Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            let fetchRequest: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "id == %d", id)
            
            do {
                let results = try context.fetch(fetchRequest)
                if let taskEntity = results.first {
                    taskEntity.isCompleted.toggle()
                    try context.save()
                    
                    DispatchQueue.main.async {
                        completion(.success(()))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Search Tasks
    
    func searchTasks(query: String, completion: @escaping (Result<[Task], Error>) -> Void) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            let fetchRequest: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            
            if !query.isEmpty {
                fetchRequest.predicate = NSPredicate(
                    format: "title CONTAINS[cd] %@ OR taskDescription CONTAINS[cd] %@",
                    query, query
                )
            }
            
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
            
            do {
                let taskEntities = try context.fetch(fetchRequest)
                let tasks = taskEntities.map { self.convertToTask($0) }
                
                DispatchQueue.main.async {
                    completion(.success(tasks))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Helper
    
    private func convertToTask(_ entity: TaskEntity) -> Task {
        return Task(
            id: entity.id,
            title: entity.title ?? "",
            description: entity.taskDescription,
            createdAt: entity.createdAt ?? Date(),
            isCompleted: entity.isCompleted,
            userId: entity.userId
        )
    }
}
