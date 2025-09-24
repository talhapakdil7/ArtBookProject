//
//  ViewController.swift
//  ArtBookProject
//
//  Created by Talha Pakdil on 24.09.2025.
//

import UIKit
internal import CoreData

class ViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
  
    var nameArray = [String]()
    var idArray = [UUID]()
    var selectedPainting = ""
    var selectedPaintingID : UUID?

    
    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        tableView.delegate = self
        tableView.dataSource = self
    
        
        navigationController?.navigationBar.topItem?.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.add, target: self, action: #selector(addButtonClicked))
        
        getData()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(getData), name: NSNotification.Name.init(rawValue: "newPaintingAdded"), object: nil)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return idArray.count
         
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.textLabel?.text = nameArray[indexPath.row]
        return cell
        
    }
    
   @objc func getData(){
       self.nameArray.removeAll()
       self.idArray.removeAll()
        let appdelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appdelegate.persistentContainer.viewContext
        
        
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Paintings")
        
        fetchRequest.returnsObjectsAsFaults = false
        
        do{
        
            let results = try context.fetch(fetchRequest)
            
         for result in results as! [NSManagedObject]{
                
             if let name = result.value(forKey: "name") as? String{
                 
                 self.nameArray.append(name)
             }
             
             if let id = result.value(forKey: "id") as? UUID{
                 self.idArray.append(id)
             }
             
             self.tableView.reloadData()
            }
            
            
            
        }
        catch {
            print("error")
        }
        
    }
    
    

     @objc func addButtonClicked(){
       selectedPainting = ""
       performSegue(withIdentifier: "toDetailsVC", sender: nil)
       
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedPainting = nameArray[indexPath.row]
        selectedPaintingID = idArray[indexPath.row]
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toDetailsVC"{
            let destinationVC = segue.destination as! DetailsVC
            destinationVC.chosenPainting = selectedPainting
            destinationVC.chosenPaintingid = selectedPaintingID
            
        }
    }
    

    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        
        if editingStyle == .delete{
            
            let appdelegate = UIApplication.shared.delegate as! AppDelegate
            
            let context = appdelegate.persistentContainer.viewContext
            
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Paintings")
            
            let idString = idArray[indexPath.row].uuidString
            
            fetchRequest.predicate = NSPredicate(format: "id = %@", idString)
            
            
            do{
                
               let results = try context.fetch(fetchRequest)
                
                if results.count > 0{
                    
                    for result in results as! [NSManagedObject]{
                        
                        if let id = result.value(forKey: "id") as? UUID{
                            if id == idArray[indexPath.row]
                            {
                                context.delete(result)
                                nameArray.remove(at: indexPath.row)
                                idArray.remove(at: indexPath.row)
                                self.tableView.reloadData()
                                
                                do{
                                    
                                    try context.save()
                                }
                                catch{
                                    print("ERORR")
                                }
                                break
                            
                            }
                        }
                    
                        
                        
                    }
                    
                    
                }
               
                
            }
            catch{
                
                print("error")
            }
            
           
            
            
            
            
        }
        
    }
    
    
}

