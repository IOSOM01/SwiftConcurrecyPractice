//
//  DoCatchTryPracticeSet.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 27/11/25.
//

import SwiftUI
import Combine

//do-catch
//try
//throw

class DoCatchTryPracticeDataManager {
    let isActive:Bool = false
    
    
    
    func getTitle() -> (title:String?,error:Error?){
        if isActive {
            return ("NEW TEXT!",nil)
        }
        else {
            return (nil,URLError(.badURL))
        }
    }
    
    func getTitle2() -> Result<String,Error> {
        if isActive {
            return .success("NEW TEXT!")
        }
        else {
            return .failure(URLError(.appTransportSecurityRequiresSecureConnection))
        }
    }
    
    func getTitle3() throws -> String {
        if isActive {
            return "NEW TEXT!"
        }
        else {
            throw URLError(.appTransportSecurityRequiresSecureConnection)
        }
    }
    
    func getTitle4() throws -> String {
        if isActive {
            return "FINAL TEXT!"
        }
        else {
            throw URLError(.appTransportSecurityRequiresSecureConnection)
        }
    }
}

class DoCatchTryPracticeViewModel:ObservableObject {
    
    @Published var text:String = "Starting text."
    
    let manager = DoCatchTryPracticeDataManager()
    
    func fetchTitle() {
//        let newTitle = manager.getTitle()
//        
//        if let newTitle = newTitle.title {
//            self.text = newTitle
//        }
//        else if let error = newTitle.error {
//            self.text = error.localizedDescription
//        }
        
//        let result = manager.getTitle2()
//        
//        switch result {
//        case .success(let newTitle):
//            self.text = newTitle
//        case .failure(let failure):
//            self.text = failure.localizedDescription
        
        do {
            let newTitle = try manager.getTitle3()
            self.text = newTitle
        } catch let error {
            self.text = error.localizedDescription
        }
    }
        
    }
    


struct DoCatchTryPracticeSet: View {
    
    @StateObject private var viewModel = DoCatchTryPracticeViewModel()
    
    var body: some View {
        Text(viewModel.text)
            .frame(width: 300, height: 300)
            .background(Color.blue)
            .onTapGesture {
                viewModel.fetchTitle()
            }
    }
}

#Preview {
    DoCatchTryPracticeSet()
}
