//
//  CurrencyAmountView.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 07/12/2026.
//

import SwiftUI
import TipKit

struct CurrencyAmountView: View {
    @Binding var amount: String
    @FocusState.Binding var isTyping : Bool
    //@Binding var showSelectCurrency : Bool
    //@Binding var currency: Currency
    let currencyImage: ImageResource
    let currencyName: String
    let currencyTip: CurrencyTip
    var textFeildAligment: TextAlignment = .leading
    var onCurrencyTap:() -> Void
    
    var body: some View {
        VStack{
            HStack{
                Image(currencyImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 33)
                Text(currencyName)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(.bottom,-5)
            .onTapGesture {
                //showSelectCurrency.toggle()
                onCurrencyTap()
                currencyTip.invalidate(reason: .actionPerformed)
            }
            .popoverTip(currencyTip,arrowEdge: .bottom)
            
            // Text feild
            TextField("Amount", text: $amount)
                .textFieldStyle(.roundedBorder)
                .focused($isTyping)
                .multilineTextAlignment(textFeildAligment)
                .keyboardType(.decimalPad)
            
            
        }//end right converion section
        
    }
}

//#Preview {
//    CurrencyAmountView()
//}
