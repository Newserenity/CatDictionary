//
//  Base.swift
//  CatDictionary
//
//  Created by Jayden Jang on 2023/05/12.
//

import Foundation
import Alamofire

final class BaseInterceptor: RequestInterceptor {

    // complition 을 호출하지않으면 함수가 멈춰버림
    func adapt(_ urlRequest: URLRequest, for session: Session, completion: @escaping (Result<URLRequest, Error>) -> Void) {
        var req = urlRequest
        req.headers.add(name: "Content-Type", value: "application/json")
        
        completion(.success(req))
    }
}
