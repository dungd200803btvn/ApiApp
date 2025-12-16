//
//  FavoriteShop.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/11.
//

import RealmSwift

class FavoriteShop: Object {
    // 店舗id
    @Persisted(primaryKey: true) var id = ""
    // 店舗名
    @Persisted var name = ""
    
    @Persisted var address = ""
    // 店舗画像URL
    @Persisted var logoImageURL = ""
    // クーポン画面URL
    @Persisted var couponURL = ""
    @Persisted var open = ""
    @Persisted var close = ""
    @Persisted var parking = ""
    @Persisted var pet = ""
}
