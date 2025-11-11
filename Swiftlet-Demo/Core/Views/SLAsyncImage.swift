//
//  SLAsyncImage.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/11.
//

import SwiftUI
import JavaScriptCore

class SLAsyncImage: SwiftletView {
    static var name: String = "asyncimage"

    let id = UUID().uuidString

    var props: [String: JSValue?]

    var children: [SwiftletView]

    required init(props: [String: JSValue?], children: [SwiftletView]) {
        self.props = props
        self.children = children
    }

    func render() -> AnyView {
        guard let url = props["url"], url?.isString == true, let url = url?.toString() else {
            return AnyView(
                Image(systemName: "multiply.square.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
            )
        }
        
        let semaphore = DispatchSemaphore(value: 0)
        WidgetImageLoader.shareLoader.downLoadImage(imageUrl: url, completion: {_ in
            semaphore.signal()
        })
        semaphore.wait()
        return AnyView(
//            AsyncImage(url: url) { image in
//                image
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 60, height: 60)
//            } placeholder: {
//                ProgressView()
//                    .frame(width: 60, height: 60)
//            }
            Image(uiImage: WidgetImageLoader.shareLoader.getImage(url, UIImage()))
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(16)
                        .frame(width: 44, height: 44)
        )
    }

}


enum WidgetError: Error {
    case netError //网络请求出错
    case dataError //数据解析错误
}


/*
 
 由于不支持异步加载图片
 所以暂时在网络请求好之后，直接下载好全部图片
 使用NSCache暂存图片
 */
class WidgetImageLoader {
    
    static var shareLoader = WidgetImageLoader()
    private var cache = NSCache<NSURL, UIImage>()
    
    /// 下载单张图片
    /// - Parameters:
    ///   - imageUrl: 图片URL
    ///   - completion: 成功的回调
    func downLoadImage(imageUrl: String?, completion: @escaping (Result<UIImage, WidgetError>) -> Void) {
        if let imageUrl = imageUrl {
            if let cacheImage  = self.cache.object(forKey: NSURL(string: imageUrl)!) {
                completion(.success(cacheImage))
            } else {
                URLSession.shared.dataTask(with: URL(string: imageUrl)!) { (data, response, error) in
                    if let data = data,
                       let image = UIImage(data: data) {
                        self.cache.setObject(image, forKey: NSURL(string: imageUrl)!)
                        completion(.success(image))
                    } else {
                        completion(.failure(WidgetError.netError))
                    }
                }.resume()
            }
        } else {
            completion(.failure(WidgetError.dataError))
        }
    }
    
    /// 批量下载图片
    /// - Parameters:
    ///   - imageAry: 图片数组集合
    ///   - placeHolder: 占位图，可传可不传
    ///   - completion: 成功回调
    func downLoadImage(imageAry:[String], placeHolder:UIImage?, completion: @escaping (Result<[UIImage], WidgetError>) -> Void) {
        let group:DispatchGroup = DispatchGroup()
        var array = [UIImage]()
        for image in imageAry {
            group.enter()
            self.downLoadImage(imageUrl: image) { result in
                let image : UIImage
                if case .success(let response) = result {
                    image = response
                } else {
                    image = placeHolder ?? UIImage()
                }
                array.append(image)
                group.leave()
            }
        }
        group.notify(queue: DispatchQueue.main) {
            completion(.success(array))
        }
    }
    
    /// 获取image
    /// - Parameters:
    ///   - imageUrl: 图片地址
    ///   - placeHolderImage: 占位图，请尽量传入
    /// - Returns: 返回结果
    func getImage(_ imageUrl:String, _ placeHolderImage:UIImage?) -> UIImage {
        if let cacheImage  = self.cache.object(forKey: NSURL(string: imageUrl)!) {
            return cacheImage
        } else {
            if let cacheImag = placeHolderImage {
                return cacheImag
            } else {
                return UIImage()
            }
        }
    }
}
