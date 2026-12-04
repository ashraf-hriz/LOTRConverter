//
//  TestView.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 02/12/2026.
//

import SwiftUI

struct TestView : View {
    
    private func extractedFunc(text :String, number: Int) -> VStack<some View> {
        
        return VStack{
            Button("Done"){
                print(text, number)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.extraLarge)
            .tint(.brown.mix(with: .black, by: 0.2))
            .font(.largeTitle)
            .padding()
            
            .foregroundStyle(.white)
        }
    }
    
    var body: some View{
        ZStack{
            
            Image(.parchment)
                .resizable()
                .ignoresSafeArea()
                .background(.brown)
            
            extractedFunc(text: "Hello", number: 1)
        }
        
        
        
    }
}

#Preview {
    TestView()
}

private struct DetailView: View {
    @State private var isSheetPresented = false
    @Environment(\.dismiss) private var dismiss // Applies to DetailView.
    
    var body: some View {
        Button("Show Sheet") {
            isSheetPresented = true
        }
        .sheet(isPresented: $isSheetPresented) {
            Button("Done") {
                dismiss() // Fails to dismiss the sheet.
            }
        }
    }
}
#Preview {
    DetailView()
}
