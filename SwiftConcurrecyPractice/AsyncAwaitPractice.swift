//
//  AsyncAwaitPractice.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 29/11/25.
//

import SwiftUI
import Combine

class AsyncAwaitPracticeViewModel:ObservableObject {
    @Published var dataArray:[String] = []
    
    func addTitle1(){
        //There is main thread work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: { [weak self] in
            self?.dataArray.append("Title1 :-\(Thread.current)")
        })
    }
    
    func addTitle2(){
        //Title 2 added in background thread
        DispatchQueue.global().asyncAfter(deadline: .now() + 2, execute: { [weak self] in
            self?.dataArray.append("Title2 :-\(Thread.current)")
            
            //Title 3 added in main thread
            DispatchQueue.main.async {
                self?.dataArray.append("Title3 :-\(Thread.current)")
            }
        })
    }
    
    //Here we have seen this is not say means use await means this is on background thread. it might be possible.
    func addAuthor1() async {
        let author1 = "Author1 :\(Thread.current)"
        self.dataArray.append(author1)
        
        try? await Task.sleep(nanoseconds: 5_000_000_000)
        
        let author2 = "Author2 :\(Thread.current)"
        self.dataArray.append(author2)
    }
}

struct AsyncAwaitPractice: View {
    @StateObject private var viewModel:AsyncAwaitPracticeViewModel = AsyncAwaitPracticeViewModel()
    
    var body: some View {
        List {
            ForEach(viewModel.dataArray,id: \.self) { data in
                Text(data)
            }
        }
        .onAppear {
            Task {
                await viewModel.addAuthor1()
            }
//            viewModel.addTitle1()
//            viewModel.addTitle2()
        }
    }
}

#Preview {
    AsyncAwaitPractice()
}
