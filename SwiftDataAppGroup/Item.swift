//
//  Item.swift
//  SwiftDataAppGroup
//
//  Created by Gene Bogdanovich on 08.07.2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
