//
//  IconGrid.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 05/12/2026.
//

import SwiftUI

struct IconGrid: View {
    @Binding var currency: Currency
    
    var body: some View {
        
        LazyVGrid(columns: [GridItem(),GridItem(),GridItem()]) {
            ForEach(Currency.allCases, id: \.id){ currency in
                
                if self.currency == currency {
                    CurrencyIcon(
                        currencyImage: currency.image,
                        currencyName: currency.name
                    )
                    .shadow(color: .black,radius: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(lineWidth: 3)
                            .opacity(0.5)
                    )
                    
                }else{
                    CurrencyIcon(
                        currencyImage: currency.image,
                        currencyName: currency.name
                    ).onTapGesture {
                        self.currency = currency
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var currency: Currency = .silverPeice
    IconGrid(currency: $currency)
}
