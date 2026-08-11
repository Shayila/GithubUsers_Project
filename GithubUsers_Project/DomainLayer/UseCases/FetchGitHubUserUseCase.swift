//
//  FetchGitHubUserUseCase.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 04/08/26.
//


import Foundation
import Combine

final class FetchRepositoriesUseCase {
   private let repository : GitHubRepositoryProtocol
    
    init(repository : GitHubRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(page: Int,searchText : String) -> AnyPublisher<[GitHubRepository],APIError>{
        
        return repository.fetchRepositories(page: page, searchText: searchText)        
    }
}
