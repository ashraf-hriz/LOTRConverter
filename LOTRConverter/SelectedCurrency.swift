//
//  SelectedCurrency.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 04/12/2026.
//

import SwiftUI

struct SelectedCurrency: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack{
            // Parchment background image
            
            Image(.parchment)
                .resizable()
                .ignoresSafeArea()
                .background(.brown)
            
            VStack{
                // text
                
                Text ("Select the curreny you are starting with:")
                    .fontWeight(.bold)
                
                
                // currency icons
                LazyVGrid(columns: [GridItem(),GridItem(),GridItem()]) {
                    ForEach(0..<5, id: \.self){ _ in
                        CurrencyIcon(
                            currencyImage: .copperpenny,
                            currencyName: "Copper Penny"
                        )
                    }
                }
                
                
                
                
                
                // text
                Text ("Select the curreny you would like to convert to:")
                    .fontWeight(.bold)
                
                // currency icons
                
                LazyVGrid(columns: [GridItem(),GridItem(),GridItem()]) {
                    ForEach(0..<5, id: \.self){ _ in
                        CurrencyIcon(
                            currencyImage: .copperpenny,
                            currencyName: "Copper Penny"
                        )
                    }
                }
                
                
            
                //Done button
                Button("Done"){
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(.brown.mix(with: .black, by: 0.2))
                .font(.largeTitle)
                .padding()
                .foregroundStyle(.white)
                
                // done button
            }
            .padding()
            .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    SelectedCurrency()
}
