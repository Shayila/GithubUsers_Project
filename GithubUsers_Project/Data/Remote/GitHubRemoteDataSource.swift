//
//  GitHubRemoteDataSource.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 05/08/26.
//

import Foundation
import Combine
import SwiftUI

final class GitHubRemoteDataSource {
    
    private let webService : WebServiceManager<UserRequestManager>
    
    init(){
        let userManager = UserRequestManager()
        webService = WebServiceManager(delegate: userManager)
    }
    
    private func manageParams(pageNumber : Int,with searchText : String) -> [String : Any] {
        
        var param =  ["page":"\(pageNumber)","sort":"stars","per_page" : "20","order" : "desc"]
        if !searchText.isEmpty {
            param["q"] = "\(searchText)"
        }
        return param
    }
    
    func callAPI(page : Int,with searchText : String) -> AnyPublisher<GitHubList, APIError>{
        
        do {
            let publisher =  try webService.serviceCall(requestType: manageParams(pageNumber: page, with: searchText))
            return publisher
        }
        catch let error{
            return Fail(error: APIError.imperateError(error)).eraseToAnyPublisher()
        }
    }        
}
