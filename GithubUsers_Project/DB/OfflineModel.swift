//
//  OfflineModel.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 17/07/26.
//

import Foundation
import SwiftUI
import SwiftData


final class OfflineModel {
    
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }    
    
    func saveRepositories(list : [RepositoryEntity]) {
        
        for repo in list {
            context.insert(repo)
        }
        
        do {
            try context.save()
        } catch {
            print("Failed to save:", error)
        }
    }
    
    func deleteAllRows() {
        do {
            try context.delete(model: RepositoryEntity.self)
            try context.delete(model: OwnerEntity.self)
        }
        catch {
            print("Error happened while deleting: \(error.localizedDescription)")
        }
    }
    
    func fetchRepositories() -> [RepositoryEntity]{
        var repositories = [RepositoryEntity]()
        
        let descriptor = FetchDescriptor<RepositoryEntity>()
        
        do {
            let result = try context.fetch(descriptor)
            
            repositories = result
        }
        catch {
            print("Error happen :\(error.localizedDescription)")
        }
        return repositories
    }
    
    
}



