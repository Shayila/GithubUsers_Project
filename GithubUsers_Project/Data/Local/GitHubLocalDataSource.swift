//
//  GitHubLocalDataSource.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 05/08/26.
//

import Foundation
import Combine
import SwiftUI

final class GithubLocalDataSource {
    
    private let offlineModel : OfflineModel
    
    init(offlineModel : OfflineModel)
    {
        self.offlineModel = offlineModel
    }
    
//    func saveRepositories(repositories : [GitHubRepository]) -> AnyPublisher<Void,APIError> {
//       let localList = repositories.map{$0.toLocal}
//       
//        return Future { promise in
//            self.offlineModel.saveRepositories(list: localList)
//            promise(.success(()))
//        }
//        .mapError { error in
//            return APIError.localDBError(error)
//        }
//        .eraseToAnyPublisher()
//        
//    }
    func saveRepositories(repositories : [GitHubRepository]){
       let localList = repositories.map{$0.toLocal}
    self.offlineModel.saveRepositories(list: localList)        
    }
    
    func fetchRepositories() -> AnyPublisher<[GitHubRepository],APIError> {
        
        Just(offlineModel.fetchRepositories().map{$0.toDomain}).setFailureType(to: APIError.self).eraseToAnyPublisher()
    }
    
    func deleteRepositories() {
        offlineModel.deleteAllRows()
    }
}
