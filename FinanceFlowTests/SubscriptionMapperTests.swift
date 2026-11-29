//
//  SubscriptionMapperTests.swift
//  FinanceFlowTests
//

import Foundation
import FirebaseFirestore
import Testing
@testable import FinanceFlow

struct SubscriptionMapperTests {

    @Test
    func toDomainThrowsOnInvalidDocumentID() {
        let mapper = SubscriptionMapper()
        let data: [String: Any] = [
            "name": "Netflix",
            "priceMinor": 9999,
            "paymentDate": Timestamp(date: Date()),
            "category": "Eğlence"
        ]

        #expect(throws: SubscriptionMapperError.self) {
            try mapper.toDomain(documentID: "not-a-valid-uuid", data: data)
        }
    }

    @Test
    func toDomainSucceedsOnValidDocumentID() throws {
        let mapper = SubscriptionMapper()
        let validID = UUID()
        let data: [String: Any] = [
            "name": "Netflix",
            "priceMinor": 9999,
            "paymentDate": Timestamp(date: Date()),
            "category": "Eğlence"
        ]

        let subscription = try mapper.toDomain(documentID: validID.uuidString, data: data)

        #expect(subscription.id == validID)
    }
}
