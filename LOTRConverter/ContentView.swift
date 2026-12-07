//
//  ContentView.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 01/12/2026.
//

import SwiftUI

struct ContentView: View {
    @State var showExchangeInfo = false
    @FocusState var leftTyping 
    @FocusState var rightTyping
    
    
    var body: some View {
        //full screen view
        ZStack {
            //background image view
            Image(.background)
                .resizable()
                .ignoresSafeArea()
            
            //screen view content
            VStack{
                // prancing image view
                Image(.prancingpony)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                // currency exchange text
                Text("Currency Exchange")
                    .font(.largeTitle)
                    .foregroundStyle(.white)
                
                // Conversion section
                CurrencyConversionSection(
                    leftTyping: $leftTyping,
                    rightTyping: $rightTyping
                )
                
                Spacer()
                //info sympol
                
                HStack{
                    Spacer()
                    Button{
                        showExchangeInfo.toggle()
                        
                    } label: {
                        Image(systemName: "info.circle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                    }
                    .padding(.trailing)
                    .sheet(isPresented: $showExchangeInfo) {
                        ExchangeInfo()
                    }
                    
                }//end inf button
                
                
            }
        }
        .onTapGesture {
            leftTyping = false
            rightTyping = false
        }
        
        
    }
}

#Preview {
    ContentView()
}
