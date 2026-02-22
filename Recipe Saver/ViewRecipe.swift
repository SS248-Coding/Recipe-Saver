//
//  ViewRecipe.swift
//  Recipe Saver
//
//  Created by Subash on 03/01/2026.
//

import SwiftUI

struct ViewRecipe: View {
    @EnvironmentObject var settings: GameSettings
    
    @State var recipe: Recipe
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack {
                    Text(recipe.title)
                        .font(.largeTitle)
                        .bold()
                        .underline()
                        .padding()
                    Spacer()
                    
                    
                }
                
                Text("Ingredients")
                    .padding(.top, 2)
                    .padding([.leading, .trailing])
                    .bold()
                    .font(.headline)
                
                List(recipe.ingredients, id: \.self) { ingredient in
                    Text(ingredient)
                }.frame(height: 300)
                
                Text("Instructions")
                    .padding(.top, 2)
                    .padding([.leading, .trailing])
                    .bold()
                    .font(.headline)
                
                List(recipe.instructions, id: \.self) { ingredient in
                    Text(ingredient)
                }.frame(height: 600)
                Spacer()
            }
        }
        
    }
}

#Preview {
    ViewRecipe(recipe: Recipe(cusine: "Indian", title: "Curry", ingredients: ["Curry", "Bowl"], instructions: ["1. Put Curry in bowl", "2. Eat curry", "3. Wash bowl", "4. Put in dishwasher"]))
}
