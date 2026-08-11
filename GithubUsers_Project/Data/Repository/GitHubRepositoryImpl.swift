//
//  GitHubRepositoryImpl.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 05/08/26.
//

import Foundation
import Combine

final class GitHubRepositoryImpl : GitHubRepositoryProtocol {
    private let remoteDataSource: GitHubRemoteDataSource
    private let localDataSource : GithubLocalDataSource
    
    private var gitHubList : [GitHubRepository] = [GitHubRepository]()
    
    init(remoteDataSource : GitHubRemoteDataSource, localDataSource : GithubLocalDataSource) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
    }
    
    func fetchRepositories(page: Int, searchText: String) ->  AnyPublisher<[GitHubRepository], APIError>{
        
        remoteDataSource.callAPI(page: page, with: searchText)
        .map({
           [weak self] list in
            
            let repositories = list.items.map{$0.toDomain()}
            
            guard let self else {
                return repositories
            }

            self.handleSuccess(repositories, pageNumber: page)
            return self.gitHubList
        })
        .handleEvents(receiveOutput: { [weak self] repositories in
            
            guard let self else { return }
            // Save to local
            self.localDataSource.deleteRepositories()
            self.localDataSource.saveRepositories(repositories: repositories)
        })
        .catch({[weak self] error in
            
            guard let self else { return Fail<[GitHubRepository],APIError>(error: APIError.imperateError(error)).eraseToAnyPublisher() }//Just([GitHubRepository]()).setFailureType(to: APIError.self).eraseToAnyPublisher()
            
            return self.localDataSource.fetchRepositories()
        })
        .eraseToAnyPublisher()        
    }
    
    private func handleSuccess(_ gitHub : [GitHubRepository], pageNumber : Int){
               
        if pageNumber == 1 {
            gitHubList = Constant.removeDuplicates(from: gitHub)
        }
        else {
            gitHubList = Constant.removeDuplicates(from: gitHubList + gitHub)
        }
        
    }
    
    
}
