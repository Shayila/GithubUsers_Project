//
//  GitHubRepository.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 04/08/26.
//
import Foundation
import Combine

protocol GitHubRepositoryProtocol {
    func fetchRepositories(page : Int, searchText: String) -> AnyPublisher<[GitHubRepository], APIError>
}
