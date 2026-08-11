//
//  ContentView.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 16/07/26.
//

import SwiftUI
import SwiftData


struct ContentView: View {
    @StateObject var userVM : GitHubListViewModel
    @State private var network = InternetManager()
    
    init(useCase : GitHubListViewModel) {
        _userVM = StateObject(wrappedValue: useCase)
    }
    
    var body: some View {
        let status = network.isAvailable ? "🟢" : "⛔️"
        NavigationStack {
            List {
                ForEach(userVM.repoList) { repo in
                    
                    NavigationLink {
                        RepoDetailView(repoDetail: repo)
                    }
                    label: {
                        repoAndUserDetailCell(repo: repo)
                    }
                    
                    .onAppear {
                        Task {
                            await userVM.checkIfItsToLoadMore(id: repo.id)
                        }
                    }
                }.padding(10)
            }

                                    
            .navigationTitle("Latest GitHub list\(status)")
            .navigationBarBackButtonHidden(true)
            
            .overlay{
                if userVM.isLoading && userVM.repoList.isEmpty{
                    ProgressView()
                }
            }
            .searchable(text: $userVM.searchText,placement: SearchFieldPlacement.navigationBarDrawer, prompt: "Search for repository..")
            .refreshable {
                userVM.fetchLatestList()
            }
        }
        .onAppear() {
            userVM.fetchLatestList()
        }
        .alert("Error", isPresented: $userVM.isFailed, actions: {
            Button("OK"){
                userVM.resetErrorMessage()
            }
        }, message: {
            Text(userVM.errorMessage)
        })
     
    }
    
    @ViewBuilder
    func repoAndUserDetailCell(repo : GitHubRepository) -> some View {
        
        HStack(spacing: 10) {
            
            let url = URL(string: repo.owner.avatar)
                AsyncImage(url: url) { image in
                    image.resizable()
                } placeholder: {
                    
                Image("ProfileImg").resizable()
                        .aspectRatio(contentMode: .fill)
                }.frame(width: 80,height: 120)
                    .cornerRadius(5)
            
            VStack(alignment: .leading,spacing: 10) {
                labelAndValueCell(label: "Name", value: repo.owner.loginName)
                labelAndValueCell(label: "Stars", value: "\(repo.score)" )
                labelAndValueCell(label: "Language", value: repo.language)
            }
        }
    }
    
    @ViewBuilder
    func labelAndValueCell(label : String, value : String) -> some View
    {
        HStack(spacing: 6) {
            Text("\(label):").font(.title3)
                .fontWeight(.medium)
            if label == "Stars"{
                Text(String(repeating: "⭐️", count: Int(value) ?? 0))
            }
            else {
                Text(value)
            }
        }
    }
}

#Preview {
    ContentView(useCase: makePreviewContent())
}

func makePreviewContent() -> GitHubListViewModel{
    var viewModel : GitHubListViewModel
    let remoteDataSource = GitHubRemoteDataSource()
    
    let container = try! ModelContainer(for: RepositoryEntity.self,OwnerEntity.self)
    let context = ModelContext(container)
    let offlineModel = OfflineModel(context: context)
    let localDataSource = GithubLocalDataSource(offlineModel: offlineModel)
    
    let repository = GitHubRepositoryImpl(remoteDataSource: remoteDataSource, localDataSource: localDataSource)
    
    let fetchUseCase = FetchRepositoriesUseCase(repository: repository)
    viewModel = GitHubListViewModel(useCase: fetchUseCase)
    
    return viewModel
}
