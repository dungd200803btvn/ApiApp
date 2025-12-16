//
//  SearchConditionViewController.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/15.
//
import UIKit
import RealmSwift

class SearchConditionViewController: UIViewController {
    
    @IBOutlet weak var keywordTextField: UITextField!
    
    @IBOutlet weak var parkingSwitch: UISwitch!
    
    @IBOutlet weak var petSwitch: UISwitch!
    
    @IBOutlet weak var lunchSwitch: UISwitch!
    
    @IBOutlet weak var freeDrinkSwitch: UISwitch!
    let realm = try! Realm()
    override func viewDidLoad() {
        super.viewDidLoad()
        loadSearchCondition()
    }
    
    func loadSearchCondition() {
        if let condition = realm.object(ofType: SearchCondition.self, forPrimaryKey: 0) {
            keywordTextField.text = condition.keyword
            parkingSwitch.isOn = condition.hasParking
            petSwitch.isOn = condition.isPetFriendly
            lunchSwitch.isOn = condition.hasLunch
            freeDrinkSwitch.isOn = condition.hasDrink
        }
    }

    @IBAction func tapSearchButton(_ sender: UIButton) {
        let condition = SearchCondition()
            condition.id = 0
            condition.keyword = keywordTextField.text ?? ""
            condition.hasParking = parkingSwitch.isOn
            condition.isPetFriendly = petSwitch.isOn
            condition.hasLunch = lunchSwitch.isOn
            condition.hasDrink = freeDrinkSwitch.isOn
            try! realm.write {
                realm.add(condition, update: .modified)
            }
        dismiss(animated: true)
    }
}
