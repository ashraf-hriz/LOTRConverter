//
//  ExchangeRate.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 04/12/2026.
//

import SwiftUI

struct ExchangeRate: View {
    
    let leftImage : ImageResource
    let rightImage : ImageResource
    let text : String
    
    var body: some View{
        HStack{
            // left currency image
            Image(leftImage)
                .resizable()
                .scaledToFit()
                .frame(height: 33)
            
            // exchange rate text
            Text(text)
            
            //right currency text
            Image(rightImage)
                .resizable()
                .scaledToFit()
                .frame(height: 33)
            
        }
    }
}

#Preview{
    ExchangeRate(leftImage: .goldpiece, rightImage: .goldpenny ,
                 text:"1 Gold Piece = 4 Gold Pennies")
}
