//
//  Swipeable Recipe View.swift
//  Recipe Saver
//
//  Created by Subash on 22/02/2026.
//

import SwiftUI
import FirebaseDatabase


struct SwipeableView: View {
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


struct Test: View {
    @State private var tabData = [
        Recipe(cusine: "Indian", title: "Curry", ingredients: ["Curry", "Bowl"], instructions: ["1. Put Curry in bowl", "2. Eat curry", "3. Wash bowl", "4. Put in dishwasher"]),
        Recipe(cusine: "Indian", title: "Curry2", ingredients: ["Curry", "Bowl"], instructions: ["1. Put Curry in bowl", "2. Eat curry", "3. Wash bowl", "4. Put in dishwasher"])
    ]

    @State private var selectedTab = 0
    
    var database = Database.database().reference()

    var body: some View {

        VStack {
            TabView(selection: $selectedTab) {
                
                ForEach(tabData, id: \.self) { tabItem in
                    SwipeableView(recipe: tabItem)
                        .tabItem {
                            Label("Add Recipe", systemImage: "folder.badge.plus")
                        }
                }
            }.tabViewStyle(.page(indexDisplayMode: .always))
                .onAppear {
                    observeRecipes()
                }
        }

    }
    
    func observeRecipes() {
        database.child(ID).observe(.value) { snapshot, _ in
            var temp: [Recipe] = []

            for child in snapshot.children {
                guard
                    let snap = child as? DataSnapshot,
                    let value = snap.value as? [String: Any],
                    let title = value["Title"] as? String,
                    let ingredients = value["Ingedients"] as? [String],
                    let instructions = value["Instructions"] as? [String],
                    let cusine = value["Cusine"] as? String
                else {
                    print("FAIL")
                    continue
                }

                
                
                temp.append(Recipe(cusine: cusine, title: title, ingredients: ingredients, instructions: instructions))
            }

            DispatchQueue.main.async {
                tabData = temp
            }
        }
    }
}

#Preview {
   Test()
}
