//
//  TransactionStore.swift
//  TransactionFlow
//
//  Created by Phu Nguyen Van (BTS-DCT-IDO) on 16/6/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class TransactionStore {
    private(set) var loadState: Loadable<[Transaction]> = .idle
    
    var transactions: [Transaction] {
        loadState.value ?? []
    }
    
    private(set) var appliedFilter: TransactionFilter = .empty
    
    private let repository: TransactionRepository
    
    init(repository: TransactionRepository) {
        self.repository = repository
    }
    
    func load() {
        loadState = .loading
        let items = repository.fetchAll()
        loadState = .loaded(items)
    }
    
    func loadAsync() async {
        loadState = .loading
        
        do {
            let items = try await repository.fetchAllAsync()
            loadState = .loaded(items)
        } catch {
            loadState = .failed(error.localizedDescription)
        }
    }
    
    func add(amount: Double, note: String?, category: TransactionCategory, createdAt: Date) throws {
        let transaction = Transaction(id: UUID().uuidString, amount: amount, note: note, category: category, createdAt: createdAt)
        
        try repository.save(transaction)
        load()
    }
    
    func delete(id: String) {
        repository.delete(id: id)
        load()
    }

    func update(_ transaction: Transaction) throws {
        try repository.update(transaction)
        load()
    }

    func transaction(id: String) -> Transaction? {
        transactions.first { $0.id == id }
    }
    
    var displayedTransactions: [Transaction] {
        TransactionFiltering.apply(appliedFilter, to: transactions)
    }
    
    var isEmpty: Bool {
        transactions.isEmpty
    }
    
    var isFilterActive: Bool {
        appliedFilter.isActive
    }
    
    var filterBadgeCount: Int {
        appliedFilter.totalFilter
    }

    func applyFilter(_ filter: TransactionFilter) {
        appliedFilter = filter
    }
    
    func clearFilter() {
        appliedFilter = .empty
    }

}

extension TransactionStore {
    static func previewSeeded() -> TransactionStore {
        let repository = InMemoryTransactionRepository()
        let store = TransactionStore(repository: repository)
        let samples: [(Double, String?, TransactionCategory, TimeInterval)] = [
            (850_000, "Đi chợ", .food, -41000),
            (2_500_000, "Chuyển tiền", .transport, -12000),
            (120_000, nil, .bill, -2000),
            (450_000, "Mua sắm", .shopping, -1000),
        ]
        for sample in samples {
            let transaction = Transaction(
                id: UUID().uuidString,
                amount: sample.0,
                note: sample.1,
                category: sample.2,
                createdAt: Date().addingTimeInterval(sample.3)
            )
            try? repository.save(transaction)
        }
        store.loadState = .loaded(repository.fetchAll())
        return store
    }

    static func previewEmpty() -> TransactionStore {
        let store = TransactionStore(repository: InMemoryTransactionRepository())
        store.loadState = .loaded([])
        return store
    }

    static func previewLoading() -> TransactionStore {
        let store = TransactionStore(repository: InMemoryTransactionRepository())
        store.loadState = .loading
        return store
    }
}
