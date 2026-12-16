require "rails_helper"

RSpec.describe "AIおすすめ機能", type: :system do
    it "未ログインユーザーが条件を選択し、AIのおすすめ結果を確認できる" do
        openai_service = instance_double(OpenaiService)
        openai_response = {
            success: true,
            response: {
                "recommendations" => [
                    {
                        "name" => "千鳥",
                        "reason" => "推薦理由1"
                    },
                    {
                        "name" => "かまいたち",
                        "reason" => "推薦理由2"
                    },
                    {
                        "name" => "サンドウィッチマン",
                        "reason" => "推薦理由3"
                    }
                ]
            },
            error: nil
        }

        allow(openai_service).to receive(:generate).and_return(openai_response)
        allow(OpenaiService).to receive(:new).and_return(openai_service)

        youtube_service = instance_double(YoutubeService)
        youtube_response = openai_response[:response]["recommendations"].map do |recommendation|
        recommendation.merge(
            "videos" => [
            {
                "title" => "#{recommendation['name']}の漫才",
                "url" => "https://www.youtube.com/watch?v=test",
                "channel_title" => "テストチャンネル",
                "thumbnail_url" => "https://example.com/thumbnail.jpg"
            }
            ],
            "search_url" => "https://www.youtube.com/results?search_query=test",
            "success" => true,
            "error" => nil
        )
        end

        allow(youtube_service).to receive(:search).and_return(youtube_response)
        allow(YoutubeService).to receive(:new).and_return(youtube_service)

        visit root_path
        within ".home-hero" do
            click_link "AIおすすめ"
        end

        choose "思いっきり笑いたい", allow_label_click: true
        choose "漫才", allow_label_click: true
        choose "テンポが良い", allow_label_click: true
        choose "有名", allow_label_click: true
        click_button "この条件でおすすめを探す"

        expect(page).to have_content("あなたにおすすめの芸人はこちら！！")

        expect(page).to have_content("千鳥")
        expect(page).to have_content("かまいたち")
        expect(page).to have_content("サンドウィッチマン")

        expect(page).to have_content("推薦理由1")
        expect(page).to have_content("推薦理由2")
        expect(page).to have_content("推薦理由3")

        expect(page).to have_link("千鳥の漫才")
        expect(page).to have_link("かまいたちの漫才")
        expect(page).to have_link("サンドウィッチマンの漫才")

        expect(page).to have_link("もっと千鳥の動画を探す")
        expect(page).to have_link("もっとかまいたちの動画を探す")
        expect(page).to have_link("もっとサンドウィッチマンの動画を探す")
    end
end
