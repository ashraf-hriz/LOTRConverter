//
//  CurrencyConversionSection.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 06/12/2026.
//

import SwiftUI
import TipKit

struct CurrencyConversionSection: View {
    
    @State var showSelectCurrency = false
    @State var leftAmount = ""
    @State var rightAmount = ""
    @FocusState.Binding var leftTyping : Bool
    @FocusState.Binding var rightTyping : Bool
    @State var leftCurrency: Currency = .silverPiece
    @State var rightCurrency: Currency = .goldPiece
    
    let currencyTip = CurrencyTip()
    
    var body: some View {
        HStack{
            
            CurrencyAmountView(
                amount: $leftAmount,
                isTyping: $leftTyping,
                //currency: $leftCurrency,
                currencyImage: leftCurrency.image,
                currencyName: leftCurrency.name,
                currencyTip: currencyTip,
                onCurrencyTap: {
                    showSelectCurrency.toggle()
                }
            )
            .onChange(of: leftAmount){
                if leftTyping {
                    rightAmount = leftCurrency
                        .convert(leftAmount, to: rightCurrency)
                }
            }
            // equal sympol
            Image(systemName: "equal")
                .font(.largeTitle)
                .foregroundStyle(.white)
                .symbolEffect(.pulse)
            
            //right conversion section
            CurrencyAmountView(
                amount: $rightAmount,
                isTyping: $rightTyping,
                currencyImage: rightCurrency.image,
                currencyName: rightCurrency.name,
                currencyTip: currencyTip,
                textFeildAligment: .trailing,
                onCurrencyTap: {
                    showSelectCurrency.toggle()
                }
            )
            .onChange(of: rightAmount){
                if rightTyping {
                    leftAmount = rightCurrency
                        .convert(rightAmount, to: leftCurrency)
                }
            }
            
            
            
        }
        .task {
            try? Tips.configure()
        }
        .padding()
        .padding(.horizontal,8)
        .background(.black.opacity(0.5))
        .clipShape(.capsule)
        .onChange(of: leftCurrency){
            leftAmount = rightCurrency.convert(rightAmount, to: leftCurrency)
        }
        .onChange(of: rightCurrency) {
            rightAmount = leftCurrency.convert(leftAmount, to: rightCurrency)
        }
        .sheet(isPresented: $showSelectCurrency) {
            SelectedCurrency(
                topCurrency: $leftCurrency,
                bottomCurrency: $rightCurrency
            )
        }
        
    }
}

#Preview {
    @Previewable @FocusState var leftTyping: Bool
    @Previewable @FocusState var rightTyping: Bool
    CurrencyConversionSection(
        leftTyping: $leftTyping,
        rightTyping: $rightTyping
    )
}
