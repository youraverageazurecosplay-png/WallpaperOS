import Foundation

final class WallpaperDownloadManager {
    func download(from url: URL, title: String?, store: WallpaperStore, completion: @escaping (Result<WallpaperAsset, Error>) -> Void) {
        let task = URLSession.shared.downloadTask(with: url) { tempURL, _, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let tempURL else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "WallperMacOS", code: -1, userInfo: [NSLocalizedDescriptionKey: "Download finished without a file."])))
                }
                return
            }

            do {
                let asset = try store.registerDownloadedVideo(tempFileURL: tempURL, remoteURL: url, preferredTitle: title)
                DispatchQueue.main.async {
                    completion(.success(asset))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
        task.resume()
    }
}
