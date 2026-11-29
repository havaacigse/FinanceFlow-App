//
//  SaglikDurumuTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

struct SaglikDurumuTests {

    @Test(arguments: [
        (100, SaglikDurumu.saglikli),
        (70, SaglikDurumu.saglikli),
        (69, SaglikDurumu.dikkatli),
        (40, SaglikDurumu.dikkatli),
        (39, SaglikDurumu.tehlikeli),
        (0, SaglikDurumu.tehlikeli),
    ])
    func fromSkorUsesSingleThresholdDefinition(skor: Int, expected: SaglikDurumu) {
        #expect(SaglikDurumu.from(skor: skor) == expected)
    }
}
