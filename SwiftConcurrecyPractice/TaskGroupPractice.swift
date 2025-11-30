//
//  TaskGroupPractice.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 30/11/25.
//

import SwiftUI
import Combine

class TaskGroupPracticeDataProvider {
    
    
    func fetchImageWithAsyncLet() async throws -> [UIImage] {
        async let image1 = fetchImage(url: "https://picsum.photos/200")
        async let image2 = fetchImage(url: "https://picsum.photos/200")
        async let image3 = fetchImage(url: "https://picsum.photos/200")
        
        
        let (result1,result2,result3) = await (try image1,try image2,try image3)
        
        let image: [UIImage] = [result1,result2,result3]
    
        return image
    }
    
    func fetchImagesWithTaskGroup() async throws -> [UIImage] {
        
        let urlsStrings = [
            "https://picsum.photos/200",
            "https://picsum.photos/200"
            ,"https://picsum.photos/200"
            ,"https://picsum.photos/200",
            "https://picsum.photos/200"
        ]
       
        return try await withThrowingTaskGroup(of:UIImage.self) { group in
            
            var images:[UIImage] = []
            
            images.reserveCapacity(urlsStrings.count)
            
            for urlString in urlsStrings {
                group.addTask {
                    try await self.fetchImage(url: urlString)
                }
            }
            
            for try await image in group {
                images.append(image)
            }
            return images
        }
    }
    
    
   private func fetchImage(url:String) async throws -> UIImage {
        guard let url = URL(string: url) else {
            throw URLError(.badURL)
        }
        do {
           let (data,_) = try await
            URLSession.shared.data(for: URLRequest(url: url), delegate: nil)
            if let image = UIImage(data: data) {
                return image
            }
            else {
                throw URLError(.badURL)
            }
        } catch  {
            throw error
        }
    }
}

class TaskGroupPracticeViewModel:ObservableObject {
    
    @Published var images:[UIImage] = []
    let manager = TaskGroupPracticeDataProvider()
    
    func fetchImages() async {
        if let  images = try? await self.manager.fetchImagesWithTaskGroup() {
            self.images.append(contentsOf: images)
        }
    }
    
}

struct TaskGroupPractice: View {
    
    @StateObject private var viewModel = TaskGroupPracticeViewModel()
    
    let column = [GridItem(.flexible()), GridItem(.flexible())]
    let url = URL(string: "https://picsum.photos/200")!
    
    var body: some View {
        NavigationStack {
            
            ScrollView {
                LazyVGrid(columns: column) {
                    ForEach(viewModel.images,id: \.self) { image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                    }
                }
            }
            .navigationTitle("Async Let Practice")
            .task {
                await viewModel.fetchImages()
            }
        }
    }
}

#Preview {
    TaskGroupPractice()
}
