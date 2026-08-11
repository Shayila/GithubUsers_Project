//
//  GithubUsers_ProjectApp.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 16/07/26.
//

import SwiftUI
import SwiftData

@main
struct GithubUsers_ProjectApp: App {
   // @StateObject var path = NavigationManager()
    
    private let viewModel : GitHubListViewModel
    
    init(){
        let remoteDataSource = GitHubRemoteDataSource()
        
        let container = try! ModelContainer(for: RepositoryEntity.self,OwnerEntity.self)
        let context = ModelContext(container)
        let offlineModel = OfflineModel(context: context)
        let localDataSource = GithubLocalDataSource(offlineModel: offlineModel)
        
        let repository = GitHubRepositoryImpl(remoteDataSource: remoteDataSource, localDataSource: localDataSource)
        
        let fetchUseCase = FetchRepositoriesUseCase(repository: repository)
        self.viewModel = GitHubListViewModel(useCase: fetchUseCase)
        
    }
    var body: some Scene {
        WindowGroup {
            ContentView(useCase: viewModel)
                
        }
    }
}
