//
//  ApiViewController.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/11.
//
import UIKit
import Alamofire        // 追加
import AlamofireImage
import RealmSwift// 追加
import SafariServices
class ApiViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var statusLabel: UILabel!
    
    let realm = try! Realm()
    var shopArray: [ApiResponse.Result.Shop] = []
    var apiKey: String = ""
    var isLoading = false
    var isLastLoad = false
    var searchCondition: SearchCondition?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        let filePath = Bundle.main.path(forResource: "ApiKey", ofType: "plist")
        let plist = NSDictionary(contentsOfFile: filePath!)!
        apiKey = plist["key"] as! String
        // RefreshControlの設定
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadSearchConditionAndSearch()
    }
    
    func loadSearchConditionAndSearch() {
        searchCondition = realm.object(ofType: SearchCondition.self, forPrimaryKey: 0)
        isLastLoad = false
        shopArray.removeAll()
        updateShopArray()
    }
    
    func updateShopArray(appendLoading: Bool = false){
        if isLoading{
            return
        }
        if appendLoading && isLastLoad{
            return
        }
        let startIndex = appendLoading ? shopArray.count + 1 : 1
        isLoading = true
        var parameters: [String: Any] = [
            "key": apiKey,
            "start": startIndex,
            "count": 20,
            "format": "json"
        ]

        guard let condition = searchCondition else {
            parameters["keyword"] = "ランチ"
            callAPI(parameters: parameters, appendLoading: appendLoading)
            return
        }
        parameters["keyword"] = "ランチ"
        if !condition.keyword.isEmpty {
            parameters["keyword"] = condition.keyword
        }
        if condition.hasParking { parameters["parking"] = 1 }
        if condition.isPetFriendly { parameters["pet"] = 1 }
        if condition.hasLunch { parameters["lunch"] = 1 }
        if condition.hasDrink { parameters["free_drink"] = 1 }
        callAPI(parameters: parameters, appendLoading: appendLoading)
    }
    
    func callAPI(parameters: [String: Any], appendLoading: Bool) {
        print("API params:", parameters)
        AF.request(
            "https://webservice.recruit.co.jp/hotpepper/gourmet/v1/",
            method: .get,
            parameters: parameters
        )
        .responseDecodable(of: ApiResponse.self) { response in
            
            self.isLoading = false
            self.tableView.refreshControl?.endRefreshing()
            
            switch response.result {
            case .success(let apiResponse):
                if appendLoading {
                    self.shopArray += apiResponse.results.shop
                } else {
                    self.shopArray = apiResponse.results.shop
                }
                
                self.isLastLoad = apiResponse.results.shop.isEmpty
                self.statusLabel.text = ""
            case .failure:
                self.shopArray = []
                self.isLastLoad = true
                self.statusLabel.text = "データの取得が失敗しました"
            }
            self.tableView.reloadData()
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return shopArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ShopCell
        let shop = shopArray[indexPath.row]
        let url = URL(string: shop.logo_image)!
        cell.logoImageView.af.setImage(withURL: url)
        cell.shopNameLabel.text = shop.name
        cell.addressLabel.text = shop.address
        let starImageName = shop.isFavorite ? "star.fill" : "star"
        let starImage = UIImage(systemName: starImageName)?.withRenderingMode(.alwaysOriginal)
        cell.favoriteButton.setImage(starImage, for: .normal)
        // 追加データの読み込みが必要か確認
        if shopArray.count - indexPath.row < 10 {
            self.updateShopArray(appendLoading: true)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        let vc = storyboard?.instantiateViewController(
                withIdentifier: "ShopDetailViewController"
            ) as! ShopDetailViewController
            vc.shop = shopArray[indexPath.row]
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)

    }
    
    @objc func refresh() {
        // shopArray再読み込み
        updateShopArray()
    }
    
    @IBAction func tapFavoriteButton(_ sender: UIButton) {
        let point = sender.convert(CGPoint.zero, to: tableView)
        let indexPath = tableView.indexPathForRow(at: point)!
        let shop = shopArray[indexPath.row]
        if shop.isFavorite {
            print("「\(shop.name)」をお気に入りから削除します")
            try! realm.write {
                let favoriteShop = realm.object(ofType: FavoriteShop.self, forPrimaryKey: shop.id)!
                realm.delete(favoriteShop)
            }
        } else {
            print("「\(shop.name)」をお気に入りに追加します")
            try! realm.write {
                let favoriteShop = FavoriteShop()
                favoriteShop.id = shop.id
                favoriteShop.name = shop.name
                favoriteShop.address = shop.address
                favoriteShop.logoImageURL = shop.logo_image
                favoriteShop.close = shop.close
                favoriteShop.open = shop.open
                favoriteShop.pet = shop.pet
                favoriteShop.parking = shop.parking
                if shop.coupon_urls.sp == "" {
                    favoriteShop.couponURL = shop.coupon_urls.pc
                } else {
                    favoriteShop.couponURL = shop.coupon_urls.sp
                }
                realm.add(favoriteShop)
            }
        }
        tableView.reloadData()
    }
    
    
    @IBAction func goToSearchCondition(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(
                withIdentifier: "SearchConditionViewController"
            ) as! SearchConditionViewController

            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
    }
    
}
