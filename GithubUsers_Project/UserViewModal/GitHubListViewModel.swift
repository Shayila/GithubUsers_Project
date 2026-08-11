//
//  UserViewModal.swift
//  GithubUsers_Project
//
//  Created by Shayila Kamaal on 16/07/26.
//
import SwiftUI
import Combine
import SwiftData

@MainActor
class GitHubListViewModel : ObservableObject {
    @Published private(set) var repoList : [GitHubRepository] = [GitHubRepository]()
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var errorMessage = ""
    @Published var isFailed = false
    
    var pageNumber = 1
    private(set) var store = Set<AnyCancellable>()
    private var useCase: FetchRepositoriesUseCase
    
    init(useCase : FetchRepositoriesUseCase){
        self.useCase = useCase
        
        $searchText.debounce(for: .seconds(0.5), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] item in
                self?.fetchLatestList()
            }.store(in: &store)
    }
    
    
    
    
    func fetchLatestList(pageNum : Int = 1){
        guard !isLoading else { return }
        
        isLoading = true
        
        self.pageNumber = pageNum
        useCase.execute(page: pageNum, searchText: searchText).sink(receiveCompletion: handleCompletion(_:)) {[weak self] repositories in
            self?.handleSuccess(repositories)
        }.store(in: &store)
       
    }
    
    func checkIfItsToLoadMore(id  : Int) async {
        if id > 0 && repoList.last?.id == id {
            pageNumber += 1
            fetchLatestList(pageNum: pageNumber)
        }
    }
    
    func resetErrorMessage() {
    isFailed = false
    errorMessage = ""
    }
    
    
    //MARK: - API Helper Methods
    private func ManageParams() -> [String : Any] {
        
        var param =  ["page":"\(pageNumber)","sort":"stars","per_page" : "20","order" : "desc"]
        if !searchText.isEmpty {
            param["q"] = "\(searchText)"
        }
        return param
    }
    
    private func handleCompletion(_ completion : Subscribers.Completion<APIError>) {
        isLoading = false
        
        if case .failure(let error) = completion {
            handleFailure(error: error)
        }
    }
    
    private func handleFailure(error : Error) {
        isLoading = false
        isFailed = true
        errorMessage = error.localizedDescription
        print(error.localizedDescription)
    }
    
    private func handleSuccess(_ repositories : [GitHubRepository]){
        self.repoList = repositories
    }
    
    
}

//TODO: - Junk Data
extension GitHubListViewModel {
    func setDumpData(){
        let response = formTempModel()
        self.repoList = response
    }

}
