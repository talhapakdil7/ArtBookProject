//
//  DetailsVC.swift
//  ArtBookProject
//
//  Created by Talha Pakdil on 24.09.2025.
//

import UIKit
internal import CoreData

class DetailsVC: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    
    @IBOutlet weak var imageView: UIImageView!
    
    
    @IBOutlet weak var nameText: UITextField!
    
    
    @IBOutlet weak var artistText: UITextField!
    
    
    @IBOutlet weak var yearText: UITextField!
    
    
    @IBOutlet weak var saveButton: UIButton!
    
    
    
    var chosenPainting = ""
    var chosenPaintingid :UUID?
        
    
   
    override func viewDidLoad() {
        super.viewDidLoad()

        if chosenPainting != "" {
            
            saveButton.isHidden = true
            // code
            let idString = chosenPaintingid?.uuidString
          
            let appdelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appdelegate.persistentContainer.viewContext
            
            let fetchrequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Paintings")
            fetchrequest.returnsObjectsAsFaults = false
           
            
            //predicate yaptık suanda sadece eslesen kayıt gelıcek yanı fıltreledık
            fetchrequest.predicate = NSPredicate(format: "id == %@", idString!)
            
            do{
                
              let results = try context.fetch(fetchrequest)
                
                if (results.count != 0) {
                    
                    
                    for result in results as! [NSManagedObject] {
                        
                        if let name = result.value(forKey: "name") as? String{
                            
                            nameText.text = name
                            
                        }
                        if let artist = result.value(forKey: "artist") as? String{
                            
                            artistText.text = artist
                            
                        }
                        if let year = result.value(forKey: "year") as? Int{
                            yearText.text = String(year)
                        }
                            
                        if let imageData = result.value(forKey: "image") as? Data{
                            let image = UIImage(data: imageData)
                            imageView.image = image
                        }
                        
                        
                    }
                }
                
            }
            
            catch {
                print("error")
            }
            
            
             
        }
        
        else {
            saveButton.isHidden = false
            saveButton.isEnabled = false
            
        }
        
        //RECOGNİZERS
        
        //klavyeyı kapatmak ıcın recognizer olusturduk
        let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        //tum gorunume ekledık bu recognizerı
        view.addGestureRecognizer(gestureRecognizer)
        
        imageView.isUserInteractionEnabled = true
        let imagerecognizers = UITapGestureRecognizer(target: self, action: #selector(selectImage))
        imageView.addGestureRecognizer(imagerecognizers)
       
        
        
        
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    
    // fotograf secme
    @objc func selectImage() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        present(picker, animated: true, completion: nil)
        
    }
   // sectıkten sonra ne olacak
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        imageView.image = info[.originalImage] as? UIImage
        saveButton.isEnabled = true
        self.dismiss(animated: true, completion: nil)
    }
    
   
    
    @IBAction func saveButton(_ sender: Any) {
        
        let appdelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appdelegate.persistentContainer.viewContext
        
        
        let paintings = NSEntityDescription.insertNewObject(forEntityName: "Paintings", into: context)
        
        paintings.setValue(nameText.text, forKey: "name")
        paintings.setValue(artistText.text, forKey: "artist")
        
        
        if let year = Int(yearText.text ?? "0")  {
            
            paintings.setValue(year, forKey: "year")
        }
        
        paintings.setValue(UUID(), forKey: "id")
        
        
        let data = imageView.image!.jpegData(compressionQuality: 1.0)!
        
        paintings.setValue(data, forKey: "image")
        
        
        do {
            try context.save()
            
            print("succeed")
        }
        catch {
            print("error")
        }
        
        
        
        NotificationCenter.default.post(name: NSNotification.Name("newPaintingAdded"), object: nil)
        
        
        self.navigationController?.popViewController(animated: true)
        
    }
    

}
