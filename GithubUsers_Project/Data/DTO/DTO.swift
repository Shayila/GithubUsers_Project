//
//  DTO.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 06/08/26.
//
import Foundation

//TODO: - Local DB to GitHub Model
extension RepositoryEntity {
    var toDomain : GitHubRepository {
        GitHubRepository(id: id, nodeID: nodeID, name: name, fullName: fullName, itemPrivate: itemPrivate, owner: owner.toDomain, htmlUrl: htmlUrl, gitDescription: gitDescription, createdAt: createdAt, updatedAt: updatedAt, gitUrl: gitUrl, language: language, topics: topics, visibility: visibility, forks: forks, openIssues: openIssues, watchers: watchers, defaultBranch: defaultBranch, score: score, forkUrl: forkUrl)
    }
    
}

extension OwnerEntity {
    var toDomain : GitHubOwner {
        GitHubOwner(id: id, avatar: avatar, viewType: viewType, url: url, loginName: loginName, type: type)
    }
}


//TODO: - GitHub Model to Local DB
extension GitHubOwner {
    var toLocal : OwnerEntity {
        OwnerEntity(id: id, avatar: avatar, viewType: viewType, url: url, loginName: loginName, type: type)
    }
}

extension GitHubRepository {
    var toLocal : RepositoryEntity {
        RepositoryEntity(id: id, nodeID: nodeID, name: name, fullName: fullName, itemPrivate: itemPrivate, owner: owner.toLocal, htmlUrl: htmlUrl, gitDescription: gitDescription, createdAt: createdAt, updatedAt: updatedAt, gitUrl: gitUrl, language: language, topics: topics, visibility: visibility, forks: forks, openIssues: openIssues, watchers: watchers, defaultBranch: defaultBranch, score: score, forkUrl: forkUrl)
    }
}


//TODO: - Privew Data 
extension Repository {
    func toDomain() -> GitHubRepository {
        GitHubRepository(id: id ?? 0, nodeID: nodeID ?? "", name: name ?? "", fullName: fullName ?? "", itemPrivate: itemPrivate ?? false, owner: owner.toDomain(), htmlUrl: htmlUrl ?? "", gitDescription: gitDescription ?? "", createdAt: createdAt ?? "", updatedAt: updatedAt ?? "", gitUrl: gitUrl ?? "", language: language ?? "", topics: topics ?? [String](), visibility: visibility ?? "", forks: forks ?? 0, openIssues: openIssues ?? 0, watchers: watchers ?? 0, defaultBranch: defaultBranch ?? "", score: score ?? 0.0, forkUrl: forkUrl ?? "")
    }
}

extension Owner {
    func toDomain() -> GitHubOwner{
        GitHubOwner(id: id ?? 0, avatar: avatar ?? "", viewType: viewType ?? "", url: url ?? "", loginName: loginName ?? "", type: type ?? "")
    }
}
