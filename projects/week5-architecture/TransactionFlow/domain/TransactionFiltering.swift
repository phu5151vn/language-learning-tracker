//
//  TransactionFiltering.swift
//  TransactionFlow
//
//  Created by Phu Nguyen Van (BTS-DCT-IDO) on 16/6/26.
//

import Foundation

enum TransactionFiltering {
    static func apply(_ filter: TransactionFilter, to transactions: [Transaction]) -> [Transaction] {
        var result = transactions.sorted { $0.createdAt > $1.createdAt }
        if let category = filter.category {
            result = result.filter { $0.category == category }
        }
        if let from = filter.fromDate {
            result = result.filter {
                Calendar.current.startOfDay(for: $0.createdAt)
                    >= Calendar.current.startOfDay(for: from)
            }
        }
        if let to = filter.toDate {
            result = result.filter {
                Calendar.current.startOfDay(for: $0.createdAt)
                    <= Calendar.current.startOfDay(for: to)
            }
        }
        return result
    }
}
