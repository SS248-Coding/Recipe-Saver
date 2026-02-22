//
//  DUMMY.swift
//  Recipe Saver
//
//  Created by Subash on 03/01/2026.
//

import SwiftUI
import FirebaseDatabase

struct DUMMY: View {
    private var database = Database.database().reference()
    
    var arr: [String] = []
    
    @State private var status = "1"
    
    var body: some View {
        Text(status)
        Button("Add") {
            observeRecipes()
            //addEntry(Recipe(title: "Curry", ingredients: ["Curry", "Bowl"], instructions: ["1. Put Curry in bowl", "2. Eat curry", "3. Wash bowl", "4. Put in dishwasher"]))
        }
    }
    
    func observeRecipes() {
           database.child("recipesTest").observe(.value) { snapshot in
               //var temp: [Recipe] = []

               for child in snapshot.children {
                   
                   if let snap = child as? DataSnapshot,
                      let value = snap.value as? String {
                       print("Working")
                       status = value
                   } else {
                       print("-Fail")
                       
                       status = "2"
                   }
                   if let snap = child as? DataSnapshot {
                       print(snap.value)
                   }
//                      let ingredients = value["Ingredients"] as? [String],
//                      let instructions = value["Instructions"] as? [String] {
//
//                       let recipe = Recipe(
//                           id: snap.key,
//                           title: title,
//                           ingredients: ingredients,
//                           instructions: instructions
//                       )
//                       temp.append(recipe)
//                   }
               }

//               DispatchQueue.main.async {
//                   self.recipes = temp
//               }
           }
       }
    
    func addEntry(_ recipe: Recipe) {
        database.child("recipe").observeSingleEvent(of: .value) { snap in
            guard let value = snap.value as?  [String:Any] else {
                print("Fail")
                return
            }
            print("Inst: \(value["Instructions"])")
            guard let arr = value["Instructions"] as? [String] else {
                print("Failing")
                return
            }
            print(arr[0])
            
        }
        let object: [String:Any] = [
            "Title": recipe.title,
            "Ingedients": recipe.ingredients,
            "Instructions": recipe.instructions,
        ]
        database.child("recipe2").setValue(object)
//        database.child("something2").setValue("Test")
//        database.child("something2").setValue("Test3")
//       
//        database.child("something2").child("Test").setValue("Test2")
//        database.child("something2").child("Test").setValue(["username": "Test"])
    }
}

#Preview {
    DUMMY()
}
