//
//  CurrencyIocn.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 04/12/2026.
//

import SwiftUI

struct CurrencyIcon: View {
    let currencyImage: ImageResource
    let currencyName: String
    
    
    var body: some View {
        ZStack(alignment: .bottom){
            Image(currencyImage)
                .resizable()
                .scaledToFit()
            
            
            Text(currencyName)
                .font(.caption)
                .padding(3)
                .frame(maxWidth: .infinity)
                .background(.brown.opacity(0.75))
            
        }
        .padding(3)
        .frame(width: 100,height: 100)
        .background(.brown)
        .clipShape(.rect(cornerRadius: 25))
        .overlay{
            RoundedRectangle(cornerRadius: 25)
                .strokeBorder(.clear, lineWidth: 0)
                
        }
        
        
    }
}

#Preview {
    CurrencyIcon(currencyImage: .goldpenny, currencyName: "Gold Penny")
}
