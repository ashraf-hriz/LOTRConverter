//
//  CurrencyTip.swift
//  LOTRConverter
//
//  Created by Ashraf Heriz on 07/12/2026.
//

import TipKit

struct CurrencyTip : Tip {
    let title: Text = Text("Change Currency")
    
    let message: Text? = Text("You can tap the left or right currency to bring up the select currency screen.")
    
    let image: Image? = Image(systemName: "hand.tap.fill")
    
}
