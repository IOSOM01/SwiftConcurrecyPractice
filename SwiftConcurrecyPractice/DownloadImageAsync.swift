//
//  DownloadImageAsync.swift
//  SwiftConcurrecyPractice
//
//  Created by OM BHAGWAN on 28/11/25.
//

import SwiftUI
import Combine

enum DownloadImageAsyncError: Error {
    case invalidURL
    case dataFetchFailed
}


class DownloadImageAsyncDataLoader {
    func dowloadWithEscaping(completionHandler: @escaping (_ image:UIImage?,_ error:DownloadImageAsyncError?) -> ()) {
        guard let url = URL(string: "https://picsum.photos/200") else {
            completionHandler(nil,DownloadImageAsyncError.invalidURL)
            return
        }
        
        let urlRequest:URLRequest = URLRequest(url: url)
        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            
            guard let data = data,let image = UIImage(data: data) else {
                completionHandler(nil,DownloadImageAsyncError.dataFetchFailed)
                return
            }
            
            completionHandler(image,nil)
            
        }.resume()
    }
    
    func downloadWithAsync() async throws -> UIImage? {
        do {
            let (data,_) = try await URLSession.shared.data(from: URL(string: "https://picsum.photos/200")!)
            let imageData = data
            let image = UIImage(data: imageData)
            return image
        } catch  {
            throw error
        }
    }
}

class DownloadImageAsyncViewModel :ObservableObject{
    @Published var image: UIImage?  = nil
    
    let loader = DownloadImageAsyncDataLoader()
    
    
    func fetchImagewithClosure() {
    
        loader.dowloadWithEscaping { [weak self] (image, error) in
            guard let self else {return}
            if let image = image {
                self.image = image
            }
        }
    }
    
    func fetchImageWithAsyncAwait() async {
        let image = try? await loader.downloadWithAsync()
        self.image = image
    }
}

struct DownloadImageAsync: View {
    
    @StateObject private var viewModel = DownloadImageAsyncViewModel()
    
    var body: some View {
        ZStack {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                
            }
        }
        .onAppear {
            //viewModel.fetchImage()
            Task {
                await viewModel.fetchImageWithAsyncAwait()
            }
        }
        
        
    }
}

#Preview {
    DownloadImageAsync()
}
