//
//  RecipeCreator.swift
//  Recipe Saver
//
//  Created by Subash on 02/01/2026.
//

import SwiftUI
import FirebaseDatabase
import PhotosUI
import FirebaseStorage

var recipes: [Recipe] = []

var ID = "SubashRecipes2"

struct RecipeCreator: View {
    @State private var title: String = ""
    @State private var ingredient: String = ""
    @State private var cusine: String = "Indian"
    @State private var ingredients: [String] = []
    @EnvironmentObject var settings: GameSettings
    @State private var instruction: String = ""
    @State private var instructions: [String] = []
    private var database = Database.database().reference()
    
    private var storage = Storage.storage().reference()
    
    @State private var selectedItem: PhotosPickerItem? = nil
        @State private var selectedImageData: Data? = nil
        
    
    func addEntry(_ recipe: Recipe) {
//        database.child(ID).observeSingleEvent(of: .value) { snap in
//            guard let value = snap.value as?  [String:Any] else {
//                print("Fail")
//                return
//            }
//            print("Inst: \(value["Instructions"])")
//            guard let arr = value["Instructions"] as? [String] else {
//                print("Failing")
//                return
//            }
//            print(arr[0])
//            
//        }
        let object: [String:Any] = [
            "Title": recipe.title,
            "Ingedients": recipe.ingredients,
            "Instructions": recipe.instructions,
            "Cusine" : recipe.cusine
        ]
        database.child(ID).child(recipe.title).setValue(object)
//        database.child("something2").setValue("Test")
//        database.child("something2").setValue("Test3")
//
//        database.child("something2").child("Test").setValue("Test2")
//        database.child("something2").child("Test").setValue(["username": "Test"])
    }
    var body: some View {
       
        VStack {
            ScrollView {
                HStack {
                    Text("Recipe Creator")
                        .font(.largeTitle)
                        .bold()
                        .padding([.leading, .trailing, .top])
                    Spacer()
                }
                VStack(alignment: .leading) {
                    
                    
                    TextField("Enter Recipe Name", text: $title)
                        .padding([.leading, .trailing])
                        .textFieldStyle(.roundedBorder)
                        .font(.title)
                    GroupBox {
                        ZStack {
                            
                            List(ingredients, id: \.self) { item in
                                Text(item)
                                    .frame(height: 5)
                                
                                
                            }.frame(height: 100)
                                .foregroundStyle(.secondary)
                                .listStyle(.plain)
                                .padding(8)
                            
                            Text("Ingredients will appear here")
                                .opacity(ingredients.isEmpty ? 1 : 0)
                            
                            
                            
                            
                        }
                        
                        
                        
                        HStack {
                            TextField("Enter Ingredient and quantity", text: $ingredient)
                            
                            Button("+") {
                                ingredients.append(ingredient)
                                ingredient = ""
                            }.font(.title)
                            
                        }.padding()
                    }.clipShape(RoundedRectangle(cornerRadius: 50))
                        .padding(10)
                    
                    GroupBox {
                        ZStack {
                            
                            List(instructions, id: \.self) { item in
                                Text(item)
                                //.frame(height: 5)
                                    .lineLimit(999)
                                
                                
                            }.frame(height: 100)
                                .foregroundStyle(.secondary)
                                .listStyle(.plain)
                                .padding(8)
                            
                            Text("Instructions will appear here ")
                                .opacity(instructions.isEmpty ? 1 : 0)
                                .lineLimit(5)
                            
                            
                            
                            
                            
                            
                            
                        }
                        
                        
                        
                        
                        HStack {
                            TextField("Enter Instruction", text: $instruction,  axis: .vertical)
                                .lineLimit(3)
                                .frame(height: 50)
                            //TextField("Instruction", text: $ingredient)
                            
                            Button("+") {
                                instructions.append("\(instructions.count + 1). " + instruction)
                                instruction = ""
                            }.font(.title)
                            
                        }.padding()
                    }.clipShape(RoundedRectangle(cornerRadius: 50))
                        .padding(10)
                    Text("- Please note that the instuctions must be put in in the order that they are done in -")
                    
                        .lineLimit(5)
                        .font(.footnote)
                        .padding(8)
                    
                    HStack {
                        Text("Select Cusine:")
                            .padding(.all, 16)
                        Menu(cusine) {
                            ForEach(settings.keysPublished, id: \.self) { fruit in
                                Button(fruit.name, action: {
                                    cusine = fruit.name
                                })
                            }
                        }.padding(.all, 16)
                            .foregroundStyle(Color.white)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.black))
                            .frame(width: 150)
                    }.padding(8)
                    
                    GroupBox {
                        PhotosPicker(
                            selection: $selectedItem,
                            matching: .images,
                            photoLibrary: .shared()) {
                                Text("Select a photo")
                            }
                            .onChange(of: selectedItem, { newItem, _ in
                                Task {
                                    // Retrieve selected asset in the form of Data
                                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                        selectedImageData = data
                                    }
                                    
                                    
                                }
                            })
                        
                        
                        if let selectedImageData,
                           let uiImage = UIImage(data: selectedImageData) {
                            if let uiImageData = uiImage.pngData() {
                                //                            storage.putData(uiImageData, metadata: nil) { _, error in
                                //                                guard error == nil else {
                                //                                    print("Fail")
                                //                                    return
                                //                                }
                                //                            }
                            }
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 250, height: 250)
                        }
                    }.padding()
                    Button("Sumbit") {
                        
                        let recipe = Recipe(cusine: cusine, title: title, ingredients: ingredients, instructions: instructions)
                        Task {
                            recipes.append(recipe)
                            addEntry(recipe)
                        }
                        
                        instructions.removeAll()
                        ingredients.removeAll()
                        ingredient = ""
                        instruction = ""
                        
                        Task {
                            let index = ids[cusine]
                            print(index)
                            settings.keysPublished[index!].recipes.append(recipe)
                            print(settings.keysPublished[index!])
                        }
                        
                    }.padding()
                }
            }
            
            Spacer()
        }
        
        
       
        
    }
}

#Preview {
    RecipeCreator()
        .environmentObject(GameSettings())
}
