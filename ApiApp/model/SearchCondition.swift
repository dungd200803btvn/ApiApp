//
//  SearchCondition.swift
//  ApiApp
//
//  Created by LE CHI DUNG on 2025/12/15.
//

import RealmSwift

class SearchCondition: Object {

    @Persisted(primaryKey: true)
    var id: Int = 0   // luôn dùng 1 record duy nhất

    @Persisted
    var keyword: String = ""

    @Persisted
    var hasParking: Bool = false

    @Persisted
    var isPetFriendly: Bool = false

    @Persisted
    var hasLunch: Bool = false

    @Persisted
    var hasDrink: Bool = false
}

