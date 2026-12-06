//
//  ContentView.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 01/12/2026.
//

import SwiftUI

struct ContentView: View {
    @State var showExchangeInfo = false
    @State var showSelectCurrency = false
    @State var leftAmount = ""
    @State var rightAmount = ""
    @State var leftCurrency: Currency = .silverPiece
    @State var rightCurrency: Currency = .goldPiece
    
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
                
                // Convesion section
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
                        }
                        
                        // Text feild
                        TextField("Amount", text: $leftAmount)
                            .textFieldStyle(.roundedBorder)
                        
                        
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
                        }
                        // Text feid
                        TextField("Amount", text: $rightAmount)
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.trailing)
                        
                    }//end right converion section
                    
                }
                .padding()
                .padding(.horizontal,8)
                .background(.black.opacity(0.5))
                .clipShape(.capsule)
                .sheet(isPresented: $showSelectCurrency) {
                    SelectedCurrency(
                        topCurrency: $leftCurrency,
                        bottomCurrency: $rightCurrency
                    )
                }
                
                // end conversion section
                
                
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
        
        
    }
}

#Preview {
    ContentView()
}
