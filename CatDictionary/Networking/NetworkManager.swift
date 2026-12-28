//
//  NetworkManager.swift
//  CatDictionary
//
//  Created by Jayden Jang on 2023/05/12.
//

import Foundation
import Alamofire

//MARK: - Networking
final class NetworkManager {

    enum NetworkErr : Error {
        case notAllowedStatusCode(statusCode: Int)
        case unknown(err : Error)
        
        var info : String {
            switch self {
            case .notAllowedStatusCode(let code):
                return "허용되지 않는 상태코드 입니다 : \(code)"
            default: return self.localizedDescription
            }
        }
    }
    
    static let shared = NetworkManager()
    
    let interceptors = Interceptor(interceptors: [BaseInterceptor()])
    var session: Session
    
    private init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [DemoURLProtocol.self]
        session = Session(configuration: configuration, interceptor: interceptors)
    }
    
    func fetchMainCatList(completion: @escaping (_ : CatExploreRes?, Error?) -> Void) {
        session.request(Router.search(limit: 21))
            .responseDecodable(of: CatExploreRes.self) { res in
                
                // 상태코드가 200이 아닐경우 에러처리
                guard res.response?.statusCode == 200 else {
                    completion(nil, NetworkErr.notAllowedStatusCode(statusCode: res.response?.statusCode ?? 00))
                    return
                }
                switch res.result {
                case .success(let value):
                    // 성공적인 응답 처리
                    completion(value, nil)
                case .failure(let error):
                    // 에러 처리
                    let err = NetworkErr.unknown(err: error)
                    completion(nil, err)
                }
        }
    }
    
    func fetchCategoty(completion: @escaping (_ : CategoryRes?, Error?) -> Void) {
        session.request(Router.category)
            .responseDecodable(of: CategoryRes.self) { res in
            
                // 상태코드가 200이 아닐경우 에러처리
                guard res.response?.statusCode == 200 else {
                    completion(nil, NetworkErr.notAllowedStatusCode(statusCode: res.response?.statusCode ?? 00))
                    return
                }
                
                // Result 분기처리
                switch res.result {
                case .success(let value):
                    // 성공적인 응답 처리
                    completion(value, nil)
                case .failure(let error):
                    // 에러 처리
                    let err = NetworkErr.unknown(err: error)
                    completion(nil, err)
                }
        }
    }
    
    func fetchStarList(completion: @escaping (_ : StarListRes?, Error?) -> Void) {
        session.request(Router.starList)
            .responseDecodable(of: StarListRes.self) { res in
                
                // 상태코드가 200이 아닐경우 에러처리
                guard res.response?.statusCode == 200 else {
                    completion(nil, NetworkErr.notAllowedStatusCode(statusCode: res.response?.statusCode ?? 00))
                    return
                }
                
                // Result 분기처리
                switch res.result {
                case .success(let value):
                    // 성공적인 응답 처리
                    completion(value, nil)
                case .failure(let error):
                    // 에러 처리
                    let err = NetworkErr.unknown(err: error)
                    completion(nil, err)
                }
        }
    }
}


// Key-free sample transport. Only this session uses the fixture protocol;
// all HTTP(S) requests made through it are handled locally, including errors.
final class DemoURLProtocol: URLProtocol {
    static let imageScheme = "catdictionary-demo"

    override class func canInit(with request: URLRequest) -> Bool {
        guard let scheme = request.url?.scheme?.lowercased() else { return false }
        return scheme == "http" || scheme == "https"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }

        let (status, body) = Self.fixture(for: request)
        do {
            let data = try JSONSerialization.data(withJSONObject: body)
            guard let response = HTTPURLResponse(
                url: url, statusCode: status, httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": "application/json"]
            ) else {
                client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
                return
            }
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}

    static func fixture(for request: URLRequest) -> (Int, Any) {
        guard let url = request.url,
              url.host == "api.thecatapi.com",
              request.httpMethod == "GET" else {
            return (405, ["error": "Demo mode: read-only"])
        }
        switch url.path {
        case "/v1/images/search":
            let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
            let limit = query?.first(where: { $0.name == "limit" })?.value
            let requested = limit.flatMap { Int($0) } ?? 21
            let count = max(0, min(requested, 21))
            return (200, (0..<count).map { index in
                ["id": "demo-\(index + 1)", "url": "\(imageScheme)://cat/\(index + 1)"]
            })
        case "/v1/categories":
            return (200, [
                ["id": 1, "name": "Boxes"],
                ["id": 2, "name": "Sleep"],
                ["id": 3, "name": "Play"]
            ] as [[String: Any]])
        case "/v1/favourites":
            return (200, [
                ["id": 1, "created_at": "2023-05-17T00:00:00Z",
                 "image": ["id": "demo-1", "url": "\(imageScheme)://cat/1"]]
            ] as [[String: Any]])
        default:
            return (404, ["error": "Demo fixture not found"])
        }
    }
}
