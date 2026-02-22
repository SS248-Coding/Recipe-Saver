//
//  ContentView.swift
//  Recipe Saver
//
//  Created by Subash on 02/01/2026.
//

import SwiftUI
internal import Combine
import FirebaseDatabase

struct Recipe: Hashable {
    //var id: ObjectIdentifier
    var cusine: String
    var title: String
    var ingredients: [String]
    var instructions: [String]
    //var image: String
}


struct Key: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var image: String
    var recipes: [Recipe]
}

var ids: [String:Int] = [
    "Indian":0,
    "Japanese":1,
    "Chinese":2,
    "French":3,
]

class GameSettings: ObservableObject {
    @Published var keysPublished: [Key] = [
        Key( name: "Indian", image: "https://www.rewardsnetwork.com/wp-content/uploads/2016/12/IndianFood_Main.jpg", recipes: []),
        Key( name: "Japanese", image: "https://byfood.b-cdn.net/api/public/assets/58418/content?optimizer=image", recipes: []),
        Key( name: "Chinese", image: "https://www.iroamly.com/images/sichuan-cuisine.webp", recipes: []),
        Key( name: "French", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT4m6968bUzDqoStvmPXd7T56bXztl-NABSUw&s", recipes: []),
        Key( name: "Thai", image: "https://www.expique.com/wp-content/uploads/2021/02/Thai-food-2.jpg", recipes: []),
        Key( name: "Mexican", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTMkouHac5zvTW-kyypsLfTTPhNNYQ5T7GY_Q&s", recipes: []),
        Key( name: "Spanish", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRRZYUpDsHaa9h9DdFMF-CnE2CC46eTAuKlWQ&s", recipes: [])
        
    ]
}




var selectedCusine = ""

struct ViewRecipes: View {
    private let database = Database.database().reference()
    
    @State private var recipeS: [Recipe] = []
    @State private var stuff: [Recipe] = []
    
    

    var body: some View {
        VStack {
            NavigationStack {
                VStack(alignment: .leading) {
                    Text("Recipes")
                        .font(.largeTitle)
                        .bold()
                        .padding()
                    
                    
                    
                    List(stuff, id: \.self) { index in
                        NavigationLink(index.title) {
                            ViewRecipe(recipe: index)
                        }
                    }
                    .onAppear {
                        observeRecipes()
                    }
                    
                    
                }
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
                stuff = temp
                print(stuff)
            }
        }
    }


}

struct HomePage: View {
    @EnvironmentObject var settings: GameSettings
    let columns = Array(repeating: GridItem(.flexible()), count: 2)
    let database = Database.database().reference()
    var body: some View {
    
      
        VStack {
            NavigationStack {
                VStack(alignment: .leading) {
                    Text("Cusines")
                        .font(.largeTitle)
                        .bold()
                        .padding()
                    
                    ScrollView {
                        
                        LazyVGrid(columns: columns) {
                            ForEach(settings.keysPublished) { key in
                                NavigationLink {
                                    
                                    List(key.recipes, id: \.self) { r in
                                        NavigationLink(r.title) {
                                            ViewRecipe(recipe: r)
                                        }
                                    }
                                    
                                    .navigationTitle(key.name)
                                    .navigationBarTitleDisplayMode(.large)
                                } label: {
                                    ZStack {
                                        AsyncImage(url: URL(string: key.image)) { phase in
                                            switch phase {
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 175, height: 125)
                                                    .clipped()
                                                    .overlay(Color.black.opacity(0.35))
                                            case .failure(_):
                                                Color.green
                                            case .empty:
                                                ProgressView()
                                            @unknown default:
                                                Color.blue
                                            }
                                        }
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        
                                        Text(key.name)
                                            .font(.title)
                                            .foregroundStyle(.white)
                                            .bold()
                                    }
                                }
                                .padding(8)
                            }
                            
                        }
                    }.padding(8)
                        .onAppear() {
                            observeRecipes()
                        }
                }
            }
        }
        
        
    }
    
    func observeRecipes() {
        database.child(ID).observe(.value) { snapshot, _ in
            var temp: [Recipe] = []
            
            var cusine = ""
            var recipee = Recipe(cusine: "", title: "", ingredients: [], instructions: [])

            for child in snapshot.children {
                guard
                    let snap = child as? DataSnapshot,
                    let value = snap.value as? [String: Any],
                    let title = value["Title"] as? String,
                    let ingredients = value["Ingedients"] as? [String],
                    let instructions = value["Instructions"] as? [String],
                    let cusinee = value["Cusine"] as? String
                else {
                    print("FAIL")
                    continue
                }

                
                
                recipee = Recipe(cusine: cusine, title: title, ingredients: ingredients, instructions: instructions)
                
                cusine = cusinee

                
                
                
            }

            DispatchQueue.main.async {
            
               let index = ids[cusine]
                settings.keysPublished[index!].recipes.removeAll()
                settings.keysPublished[index!].recipes.append(recipee)
            }
        }
    }
    
    
}

struct ContentView: View {
    @StateObject private var settings = GameSettings()

    var body: some View {
        //NavigationStack {
            TabView {
                HomePage()
                    .tabItem {
                        Label("Cuisines", systemImage: "flag.fill")
                    }

                RecipeCreator()
                    .tabItem {
                        Label("Add Recipe", systemImage: "folder.badge.plus")
                    }

                Test()
                    .tabItem {
                        Label("Recipes", systemImage: "list.bullet")
                    }
            }
        //}
        .environmentObject(settings)
        //.tableStyle(.inset)
    }
}



#Preview {
    ContentView()
}
