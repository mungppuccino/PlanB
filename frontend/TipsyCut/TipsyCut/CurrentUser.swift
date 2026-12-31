import Foundation

/// 로그인한 계정의 식별자(이메일). 로그인/회원가입 성공 시 UserDefaults "userId" 에 저장됩니다.
/// 로그인 전에는 빈 문자열이라, 서버가 "사용자 정보를 찾을 수 없어요"로 거절합니다.
/// (예전처럼 고정 ID 로 몰래 저장되지 않습니다.)
enum CurrentUser {
    static var id: String {
        UserDefaults.standard.string(forKey: "userId") ?? ""
    }
    static var isLoggedIn: Bool { !id.isEmpty }

    /// 로그아웃할 때 호출
    static func clear() {
        UserDefaults.standard.removeObject(forKey: "userId")
    }
}//
//  CurrentUser.swift
//  TipsyCut
//
//  Created by 김주영 on 11/17/26.
//

