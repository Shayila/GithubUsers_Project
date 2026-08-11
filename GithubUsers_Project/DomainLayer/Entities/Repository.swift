//
//  GitHubUser.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 04/08/26.
//

//MARK: - Repository Model
struct GitHubRepository : Identifiable, Hashable {
    var id : Int
    var nodeID: String
    var name: String
    var fullName: String
    var itemPrivate: Bool
    var owner: GitHubOwner
    var htmlUrl : String
    var gitDescription : String
    var createdAt : String
    var updatedAt : String
    var gitUrl : String
    var language : String
    var topics : [String]
    var visibility : String
    var forks : Int
    var openIssues : Int
    var watchers : Int
    var defaultBranch : String
    var score : Double
    var forkUrl : String
        
}





