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
    @Published var gitHublist : GitHubList?
    @Published var repoList : [Repository] = [Repository]()
    
    private(set) var store = Set<AnyCancellable>()
    @Published var isLoading = false
    @Published var searchText = ""
    
    var pageNumber = 1
    private(set) var offlineModel : OfflineModel?
    
    @Published var errorMessage = ""
    @Published var isFailed = false
    
    init(){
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
        
        let userManager = UserRequestManager()
        
        let webService = WebServiceManager(delegate: userManager)
        do {
           
            try webService.serviceCall(requestType: ManageParams()).receive(on: RunLoop.main).sink (receiveCompletion: handleCompletion) { [weak self] response in
                self?.handleSuccess(response)
            }.store(in: &store)
        }
        catch {
            handleFailure(error: error)
        }
    }
    
    func checkIfItsToLoadMore(id  : Int) async {
            if id > 0 && repoList.last?.id! == id {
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
        offlineModefetch()
    }
    
    private func handleSuccess(_ gitHub : GitHubList){
        var result = [Repository]()
        
        gitHublist = gitHub
        if pageNumber == 1 {
            result = Constant.removeDuplicates(from: gitHub.items)
            flushOutDB()
            saveDataToDB(list: result)
        }
        else {
            let oldList = repoList
            let newResult = Constant.removeDuplicates(from: oldList, and: gitHub.items)
            result = oldList + newResult
            
            saveDataToDB(list: newResult)
        }
        
        repoList = result
    }
    
    
    
    //MARK: -  Offline Methods
    func setModelContext(_ context: ModelContext) {
        self.offlineModel = OfflineModel(context: context)
    }
    
    func saveDataToDB(list : [Repository]) {
        DispatchQueue.main.async {
            self.offlineModel?.saveRepositories(list: list)}
    }
    
    func flushOutDB(){
        self.offlineModel?.deleteAllRows()
    }
    
    func offlineModefetch() {
        guard let repositories = self.offlineModel?.fetchRepositories() else {return}
        DispatchQueue.main.async {
            self.repoList = repositories
        }
    }
}

//TODO: - Junk Data
extension GitHubListViewModel {
    func setDumpData(){
        let response = formTempModel()
        self.gitHublist = response
        self.repoList = response.items
    }

}
