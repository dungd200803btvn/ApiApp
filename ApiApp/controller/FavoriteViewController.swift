//
//  FavoriteViewController.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/11.
//

import UIKit
import RealmSwift       // 追加
import AlamofireImage
import SafariServices
class FavoriteViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var statusLabel: UILabel!
    
    let realm = try! Realm()
    var favoriteArray :Results<FavoriteShop>!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        favoriteArray = realm.objects(FavoriteShop.self)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
        if favoriteArray.count == 0{
            statusLabel.text = "お気に入りはまだ登録されていません"
        }else{
            statusLabel.text = ""
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return favoriteArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ShopCell
        let favouriteShop = favoriteArray[indexPath.row]
        let url = URL(string: favouriteShop.logoImageURL)!
        cell.shopNameLabel.text = favouriteShop.name
        cell.addressLabel.text = favouriteShop.address
        cell.logoImageView.af.setImage(withURL: url)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        let vc = storyboard?.instantiateViewController(
                withIdentifier: "ShopDetailViewController"
            ) as! ShopDetailViewController
            vc.favoriteShop = favoriteArray[indexPath.row]
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
    }
    
    @IBAction func tapFavoriteButton(_ sender: UIButton) {
        let point = sender.convert(CGPoint.zero, to: tableView)
        let indexPath = tableView.indexPathForRow(at: point)!
        let favoriteShop = favoriteArray[indexPath.row]
        let alert = UIAlertController(title: favoriteShop.name, message: "この店舗をお気に入りから削除してもよろしいですか?", preferredStyle: .alert)
        let okAction = UIAlertAction(
            title: "OK",
            style: .default
            
        ){
            action in
            print("[\(favoriteShop.name)]を気に入りから削除します")
            try! self.realm.write{
                self.realm.delete(favoriteShop)
            }
            self.tableView.reloadData()
            if self.favoriteArray.count == 0 {
                self.statusLabel.text = "お気に入りはまだ登録されていません"
            } else {
                self.statusLabel.text = ""
            }
        }
        
        alert.addAction(okAction)
        let cancelAction = UIAlertAction(title: "キャンセル", style: .cancel)
        alert.addAction(cancelAction)
        present(alert, animated: true)
    }
}
