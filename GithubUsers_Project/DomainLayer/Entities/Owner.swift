//
//  Owner.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 04/08/26.
//

//MARK: - Owner Info Model
struct GitHubOwner : Identifiable, Hashable {
    var id : Int
    var avatar : String
    var viewType : String
    var url : String
    var loginName : String
    var type : String        
}


