//
//  FailingTransactionRepository.swift
//  TransactionFlow
//
//  Created by Phu Nguyen Van (BTS-DCT-IDO) on 22/6/26.
//

final class FailingTransactionRepository: TransactionRepository {
    func fetchAll() -> [Transaction] {
        []
    }
    
    func fetchAllAsync() async throws -> [Transaction] {
        throw TransactionError.loadFailed
    }
    
    func save(_ transaction: Transaction) throws {
        
    }
    
    func update(_ transaction: Transaction) throws {
            
    }
    
    func delete(id: String) {
        
    }
    
    
}
