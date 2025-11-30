//
//  AsyncLetPracticeSet.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 30/11/25.
//

import SwiftUI

struct AsyncLetPracticeSet: View {
    
    @State private var images:[UIImage] = []
    
    let column = [GridItem(.flexible()), GridItem(.flexible())]
    let url = URL(string: "https://picsum.photos/200")!
    
    var body: some View {
        NavigationStack {
            
            ScrollView {
                LazyVGrid(columns: column) {
                    ForEach(images,id: \.self) { image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                    }
                }
            }
            .navigationTitle("Async Let Practice")
            .onAppear {
                Task {
                    do {
                        
                        async let fetchImag1 = fetchImage()
                        async let fetchImag2 = fetchImage()
                        async let fetchImag3 = fetchImage()
                        async let fetchImag4 = fetchImage()
                        async let fetchImag5 = fetchImage()
                        
                        let (image1,image2,image3,image4,image5) = await (try fetchImag1,try fetchImag2,try fetchImag3,try fetchImag4,try fetchImag5)
                        
                        self.images.append(contentsOf: [image1,image2,image3,image4,image5])
                        
//                        
//                        let image1 = try await fetchImage()
//                        self.images.append(image1)
//                        
//                        let image2 = try await fetchImage()
//                        self.images.append(image2)
//                        
//                        let image3 = try await fetchImage()
//                        self.images.append(image3)
//                        
//                        let image4 = try await fetchImage()
//                        self.images.append(image4)
//                        
//                        let image5 = try await fetchImage()
//                        self.images.append(image5)
                        
                    }
                    catch {
                        
                    }
                }
            }
 
        }
    }
    
    func fetchImage() async throws -> UIImage {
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

#Preview {
    AsyncLetPracticeSet()
}
