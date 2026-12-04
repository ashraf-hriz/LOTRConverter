//
//  CurrencyEnum.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 04/12/2026.
//

import SwiftUI

enum Currency: Double{
    // the value after = is called raw value
    case copperPenny = 6400
    case silverPenny = 64
    case silverPeice = 16
    case goldPenny = 4
    case goldPeice = 1
    
    // Computed Properties
    
    // currency image computed property
    var image : ImageResource {
        // 'slef' keyword in swift like to 'this' keyword in dart
        switch self {
        case .copperPenny:
                .copperpenny
        case .silverPenny:
                .silverpenny
        case .silverPeice:
                .silverpiece
        case .goldPenny:
                .goldpenny
        case .goldPeice:
                .goldpiece
        }
    }
    
    // currency name computed property
    var name : String {
        switch self {
        case .copperPenny:
            "Copper Penny"
        case .silverPenny:
            "Silver Penny"
        case .silverPeice:
            "Silver Peice"
        case .goldPenny:
            "Gold Penny"
        case .goldPeice:
            "Gold Peice"
        }
    }
}
