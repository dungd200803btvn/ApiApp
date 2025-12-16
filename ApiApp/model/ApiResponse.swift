//
//  ApiResponse.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/11.
//
import RealmSwift
struct ApiResponse: Decodable{
    var results: Result
    struct Result:Decodable{
        var shop: [Shop]
        struct Shop: Decodable{
            var id: String
            var name: String
            var logo_image: String
            var address:String
            var open: String       // 営業時間
            var close: String      // 定休日
            var parking: String    // 駐車場
            var pet: String        // ペット可
            var coupon_urls: CouponUrls
            struct CouponUrls: Decodable{
                var pc: String
                var sp: String
            }
            var isFavorite: Bool {
                if try! Realm().object(ofType: FavoriteShop.self, forPrimaryKey: self.id) != nil {
                    return true
                } else {
                    return false
                }
            }
        }
    }
}
