//
//  SelectedCurrency.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 04/12/2026.
//

import SwiftUI

struct SelectedCurrency: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var topCurrency: Currency
    @Binding var bottomCurrency: Currency
    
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
                
                IconGrid(currency: $topCurrency)
    
                // text
                Text ("Select the curreny you would like to convert to:")
                    .fontWeight(.bold)
                    .padding(.top)
                
                // currency icons
                
                IconGrid(currency: $bottomCurrency)
   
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
            .foregroundStyle(.black)
        }
    }
}

#Preview {
    @Previewable @State var topCurrency: Currency = .silverPiece
    @Previewable @State var bottomCurrency: Currency = .goldPiece
    SelectedCurrency(topCurrency: $topCurrency, bottomCurrency: $bottomCurrency)
}
