//
//  CurrencyEnum.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 04/12/2026.
//

import SwiftUI


// CaseIterable allows us to access all enum cases as a collection and iterate over them.

// Identifiable allows each enum case to have a unique identity by providing an id property.

enum Currency: Double, CaseIterable, Identifiable {
    // the value after = is called raw value
    case copperPenny = 6400
    case silverPenny = 64
    case silverPeice = 16
    case goldPenny = 4
    case goldPeice = 1
    
    // Computed Properties
    
    // identity for each case computed property
    //var id: Double { rawValue }
    var id: Currency { self }
    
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
