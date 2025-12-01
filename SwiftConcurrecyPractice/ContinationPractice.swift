//
//  ContinationPractice.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 01/12/25.
//

import SwiftUI
import Combine

class ContinationPracticeViewNetworkManager {
    func getData(url:URL) async throws -> Data {
        do {
            let (data,_) = try await
            URLSession.shared.data(for: URLRequest(url: url), delegate: nil)
            return data
        }
        catch {
            throw error
        }
    }
    
    func getData2(url:URL) async throws -> Data {
        
       return try await withCheckedThrowingContinuation { continuation in
           URLSession.shared.dataTask(with: URLRequest(url: url)) { data, response, error in
               if let data = data {
                   continuation.resume(returning: data)
               }
               else if let error = error {
                   continuation.resume(throwing: error)
               }
               else {
                   continuation.resume(throwing: URLError(.badURL))
               }
           }.resume()
        }
    }
    
//    func getHeartImageFromDatabase(completionHandler: @escaping (_ image:UIImage) -> ()) {
//       
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 10){
//            completionHandler(UIImage(systemName: "heart.fill")!)
//        }
//    }
    
    func getHeartImageFromDatabase() async -> UIImage {
        
        return await withCheckedContinuation { continuos in
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                continuos.resume(returning: UIImage(systemName: "heart.fill")!)
            }
        }
    }
    
}


class ContinationPracticeViewModel :ObservableObject {
    
    @Published var image: UIImage? = nil
    let newtowkManager = ContinationPracticeViewNetworkManager()
    
    func getImage() async  {
        guard let url = URL(string: "https://picsum.photos/200") else {return}
        
        do {
            let data =  try await newtowkManager.getData2(url: url)
            if let image = UIImage(data: data) {
                await MainActor.run {
                    self.image = image
                }
            }
        } catch  {
            print(error)
        }
    }
    
    func getHeartaImage() async {
//        newtowkManager.getHeartImageFromDatabase { [weak self] image in
//            self?.image = image
//        }
        let image = await newtowkManager.getHeartImageFromDatabase()
        self.image = image
    }
    
}

struct ContinationPractice: View {
    
    @StateObject private var viewModel = ContinationPracticeViewModel()
    
    var body: some View {
        
        ZStack {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200,height: 200)
            }
        }
        .task {
            await viewModel.getHeartaImage()
        }
//        .onAppear {
//            viewModel.getHeartaImage()
//        }
    }
}

#Preview {
    ContinationPractice()
}
