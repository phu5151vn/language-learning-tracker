//
//  Loadable.swift
//  TransactionFlow
//
//  Created by Phu Nguyen Van (BTS-DCT-IDO) on 16/6/26.
//

import Foundation

enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}

extension Loadable {
    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }
    
    var value: Value? {
        if case .loaded(let value) = self {
            return value
        }
        return nil
    }
}
