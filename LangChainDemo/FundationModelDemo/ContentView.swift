//
//  ContentView.swift
//  FundationModelDemo
//
//  Created by bsorrentino on 14/03/24.
//

import SwiftUI


struct ContentView: View {
    
    @State var openai_api_key: String = ""
    @State var input:String = "perform a test call"
    @State var progress: String = ""
    
    var body: some View {
        VStack(alignment: .center) {
            
            TextField(text: $openai_api_key,
                      label: { Label("OPENAI API KEY", systemImage: "bolt.fill") })
            Divider()
            
            TextField(text: $input,
                      label: { Label("PROMPT", systemImage: "bolt.fill") })

            Button( action: executeAgent, label: {
                Label("EXECUTE", systemImage: "bolt.fill")
            })
            Divider()
            Text( progress )
        }
        .padding()
    }
    
    @MainActor
    func setProgress( _ msg: String ) {
        progress = msg
    }
    
    func executeAgent() {
        
    }
    
}

#Preview {
    ContentView()
}
