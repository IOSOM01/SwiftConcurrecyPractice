//
//  TaskPractice.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 29/11/25.
//

import SwiftUI
import Combine

class TaskPracticeViewModel: ObservableObject {
    
    @Published var image: UIImage? = nil
    @Published var image2: UIImage? = nil
    
    func fetchImage() async {
        try? await Task.sleep(nanoseconds: 5_000_000_000)
        do {
            let (data,_) = try await URLSession.shared.data(from: URL(string: "https://picsum.photos/1000")!)
            
            await MainActor.run {
                print("Image fetched!")
            }
            
            self.image = UIImage(data: data)
        } catch  {
            print(error.localizedDescription)
        }
    }
    
    func fetchImage2() async {
        
        do {
            let (data,_) = try await URLSession.shared.data(from: URL(string: "https://picsum.photos/1000")!)
            self.image2 = UIImage(data: data)
        } catch  {
            print(error.localizedDescription)
        }
    }
    
}

struct TaskPracticeHomeView :View {
    var body: some View {
        NavigationStack {
            ZStack {
                NavigationLink("CLICK ME! 😃") {
                    TaskPractice()
                }
            }
        }
    }
}

struct TaskPractice: View {
    
    @StateObject private var viewModel: TaskPracticeViewModel = TaskPracticeViewModel()
    
  //  @State private var fetchTask:Task<() ,Never>? = nil
    
    var body: some View {
        
        VStack(spacing:40) {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200,height: 200)
            }
            
            if let image = viewModel.image2 {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200,height: 200)
            }
        }
        .task {
            print("Hello on async task")
            await viewModel.fetchImage()
        }
//        .onDisappear {
//            fetchTask?.cancel()
//        }
        .onAppear {
            print("Hello on Appear")
//
//            Task {
//                print(Thread.isMainThread)
//                print(Thread.current.threadPriority)
//                await viewModel.fetchImage2()
//            }
            
            //Priority ->25
//            Task(priority:.userInitiated) {
//                try? await Task.sleep(nanoseconds: 2_000_000_000)
//                print("USER_INTIATED: \(Thread.current) : \(Task.currentPriority.rawValue)")
//            }
//            
//            //Priority ->25
//            Task(priority:.high) {
//                print("HIGH: \(Thread.current) : \(Task.currentPriority.rawValue)")
//            }
//            
//            //Priority ->21
//            Task(priority:.medium) {
//                print("MEDIUM: \(Thread.current) : \(Task.currentPriority.rawValue)")
//            }
//            //Priority ->17
//            Task(priority:.low) {
//                print("LOW: \(Thread.current) : \(Task.currentPriority.rawValue)")
//            }
//            //Priority ->17
//            Task(priority:.utility) {
//                print("UTILITY: \(Thread.current) : \(Task.currentPriority.rawValue)")
//            }
//            //Priority ->9
//            Task(priority:.background) {
//                print("BACKGROUND: \(Thread.current) : \(Task.currentPriority)")
//            }
//            
        }
    }
}

#Preview {
    TaskPractice()
}
