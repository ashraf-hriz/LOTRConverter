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
    @FocusState var leftTyping
    @FocusState var rightTyping
    @State var leftCurrency: Currency = .silverPiece
    @State var rightCurrency: Currency = .goldPiece
    
    let currencyTip = CurrencyTip()
    
    var body: some View {
        HStack{
            // left conversion section
            VStack{
                HStack{
                    Image(leftCurrency.image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 33)
                    Text(leftCurrency.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                .padding(.bottom,-5)
                .onTapGesture {
                    showSelectCurrency.toggle()
                    currencyTip.invalidate(reason: .actionPerformed)
                }
                .popoverTip(currencyTip,arrowEdge: .bottom)
                
                // Text feild
                TextField("Amount", text: $leftAmount)
                    .textFieldStyle(.roundedBorder)
                    .focused($leftTyping)
                    .onChange(of: leftAmount) {
                        if leftTyping {
                            rightAmount = leftCurrency
                                .convert(leftAmount, to: rightCurrency)
                        }
                        
                    }
                
                
            }//end right converion section
            
            // equal sympol
            Image(systemName: "equal")
                .font(.largeTitle)
                .foregroundStyle(.white)
                .symbolEffect(.pulse)
            
            //right conversion section
            VStack{
                
                HStack{
                    Text(rightCurrency.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Image(rightCurrency.image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 33)
                    
                }
                .padding(.bottom,-5)
                .onTapGesture {
                    showSelectCurrency.toggle()
                    currencyTip.invalidate(reason: .actionPerformed)
                }
                .popoverTip(currencyTip,arrowEdge: .bottom)
                // Text feid
                TextField("Amount", text: $rightAmount)
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .focused($rightTyping)
                    .onChange(of: rightAmount){
                        if rightTyping {
                            leftAmount = rightCurrency
                                .convert(rightAmount, to: leftCurrency)
                            
                        }
                        
                    }
                
                
            }//end right converion section
            
        }
        .task {
            try? Tips.configure()
        }
        .padding()
        .padding(.horizontal,8)
        .background(.black.opacity(0.5))
        .clipShape(.capsule)
        .keyboardType(.decimalPad)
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
    CurrencyConversionSection()
}
