require "rails_helper"

RSpec.describe "ユーザー認証", type: :system do
    it "ユーザ登録後にログアウトし、再度ログインできる" do
        visit new_user_registration_path
        fill_in "メールアドレス", with: "test@example.com"
        fill_in "パスワード", with: "password123"
        fill_in "パスワード（確認用）", with: "password123"
        click_button "新規登録"

        expect(page).to have_content(I18n.t("devise.registrations.signed_up"))
        expect(page).to have_button("ログアウト")

        click_button "ログアウト"
        expect(page).to have_content(I18n.t("devise.sessions.signed_out"))
        expect(page).not_to have_button("ログアウト")

        visit new_user_session_path
        fill_in "メールアドレス", with: "test@example.com"
        fill_in "パスワード", with: "password123"
        click_button "ログイン"
        expect(page).to have_button("ログアウト")
    end
end


RSpec.describe "投稿機能", type: :system do
    it "ログインしたユーザーが投稿を作成し、編集できる" do
        user = FactoryBot.create(:user)
        visit new_user_session_path
        fill_in "メールアドレス", with: user.email
        fill_in "パスワード", with: user.password
        click_button "ログイン"

        click_link "みんなのおすすめ"
        click_link "おすすめ投稿をする"
        fill_in "芸人名orコンビ名", with: "千鳥"
        fill_in "おすすめ理由", with: "漫才もトークも面白い"
        click_button "投稿する"

        expect(page).to have_content("投稿しました")
        expect(page).to have_content("千鳥")
        expect(page).to have_content("漫才もトークも面白い")

        click_link "マイページ"
        click_link "編集する"
        fill_in "おすすめ理由", with: "司会も上手"
        click_button "変更を保存する"

        expect(page).to have_content("編集しました")
        expect(page).to have_content("司会も上手")
        expect(page).not_to have_content("漫才もトークも面白い")
    end
end
