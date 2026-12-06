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
    case silverPiece = 16
    case goldPenny = 4
    case goldPiece = 1
    
    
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
        case .silverPiece:
                .silverpiece
        case .goldPenny:
                .goldpenny
        case .goldPiece:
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
        case .silverPiece:
            "Silver Peice"
        case .goldPenny:
            "Gold Penny"
        case .goldPiece:
            "Gold Peice"
        }
    }
    
    // convert function
    // "to" and "_" are argument labels used when calling a function.
    // The underscore (_) indicates that no argument label is required.
    // Parameter names are used to access the arguments inside the function body.
    
    func convert(_ amountString: String,to currency: Currency) -> String {
        // Use guard to return an empty string if conversion to Double fails.
        guard let doubleAmount = Double(amountString) else{
            return ""
        }
        // leftCurrency.convert(100,rightCurrency) if left is silverPiece and want to convert amount 100 of silver pieces to GoldPenny
        // silverPiece.convert(100,to: goldPenny)
        let convertedAmount = (doubleAmount / self.rawValue) * currency.rawValue
        
        //format to two decimal 2.33333 => 2.33
        
        let intConvertedAmount = Int(convertedAmount)
        
        if Double(intConvertedAmount) == convertedAmount {
            return String(intConvertedAmount)
        }
        
        return String(format:"%.2f",convertedAmount)
    }
}
