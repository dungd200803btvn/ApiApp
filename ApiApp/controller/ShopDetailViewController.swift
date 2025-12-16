//
//  ShopDetailViewController.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/16.
//

import UIKit
import SafariServices
import RealmSwift

class ShopDetailViewController: UIViewController {
    
    @IBOutlet weak var shopName: UILabel!
    @IBOutlet weak var address: UILabel!
    @IBOutlet var openTime: UILabel!
    @IBOutlet weak var closeTime: UILabel!
    @IBOutlet weak var hasPark: UILabel!
    @IBOutlet weak var isPetFriendly: UILabel!
    @IBOutlet weak var favoriteButton: UIButton!
    
    var shop: ApiResponse.Result.Shop?
    var favoriteShop: FavoriteShop?
    var realm = try! Realm()
    
    @IBAction func tapClose(_ sender: UIButton) {
        dismiss(animated: true)
    }
    
    @IBAction func goToCoupon(_ sender: UIButton) {
        if let shop {
            let urlString: String
            if shop.coupon_urls.sp == "" {
                urlString = shop.coupon_urls.pc
            } else {
                urlString = shop.coupon_urls.sp
            }
            let url = URL(string: urlString)!
            let safariViewController = SFSafariViewController(url: url)
            safariViewController.modalPresentationStyle = .pageSheet
            present(safariViewController, animated: true)
        }
        
        if let favoriteShop{
            let url = URL(string: favoriteShop.couponURL)!
            let safariViewController = SFSafariViewController(url: url)
            safariViewController.modalPresentationStyle = .pageSheet
            present(safariViewController, animated: true)
        }
    }
    
    @IBAction func tapFavoriteButton(_ sender: UIButton) {
        if let shop{
            let isFav = isFavorite(shopId: shop.id)
            if isFav{
                //remove
                if let object = realm.object(ofType: FavoriteShop.self, forPrimaryKey: shop.id){
                    try! realm.write{
                        realm.delete(object)
                    }
                }
                favoriteButton.setImage(
                    UIImage(systemName: "star"),
                    for: .normal
                )
                
            }else{
                // ⭐ add
                try! realm.write {
                    let favorite = FavoriteShop()
                    favorite.id = shop.id
                    favorite.name = shop.name
                    favorite.address = shop.address
                    favorite.logoImageURL = shop.logo_image
                    favorite.open = shop.open
                    favorite.close = shop.close
                    favorite.pet = shop.pet
                    favorite.parking = shop.parking
                    favorite.couponURL = shop.coupon_urls.sp.isEmpty
                    ? shop.coupon_urls.pc
                    : shop.coupon_urls.sp
                    realm.add(favorite)
                }
                
                favoriteButton.setImage(
                    UIImage(systemName: "star.fill"),
                    for: .normal
                )
            }
            return
        }
        //  trường hợp mở từ Favorite screen
        if let favoriteShop {
            try! realm.write {
                realm.delete(favoriteShop)
            }
            favoriteButton.setImage(
                UIImage(systemName: "star"),
                for: .normal
            )
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    func isFavorite(shopId: String) -> Bool {
        return realm.object(
            ofType: FavoriteShop.self,
            forPrimaryKey: shopId
        ) != nil
    }
    
    func setupUI() {
        var shopId: String?
        if let shop {
            shopId = shop.id
            shopName.text = "店舗名: \(shop.name)"
            address.text = "住所: \(shop.address)"
            openTime.text = "営業時間: \(shop.open)"
            closeTime.text = "定休日: \(shop.close)"
            hasPark.text = "駐車場: \(shop.parking)"
            isPetFriendly.text = "ペット: \(shop.pet)"
        }
        
        if let favoriteShop {
            shopId = favoriteShop.id
            shopName.text = "店舗名: \(favoriteShop.name)"
            address.text = "住所: \(favoriteShop.address)"
            openTime.text = "営業時間: \(favoriteShop.open)"
            closeTime.text = "定休日: \(favoriteShop.close)"
            hasPark.text = "駐車場: \(favoriteShop.parking)"
            isPetFriendly.text = "ペット: \(favoriteShop.pet)"
        }
        if let id = shopId{
            var isFav = isFavorite(shopId: id)
            let starImageName = isFav ? "star.fill" : "star"
            let starImage = UIImage(systemName: starImageName)?.withRenderingMode(.alwaysOriginal)
            favoriteButton.setImage(starImage, for: .normal)
        }
    }
}
