require 'rails_helper'

RSpec.describe "Recommendations", type: :request do
  describe "GET /recommendations/new" do
    it "returns http success" do
      get new_recommendation_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /recommendations" do
    context "すべての条件が選択されている場合" do
      it "選択した推薦条件がOpenaiServiceに正しく渡される" do
        recommendation_query = {
          mood: "思いっきり笑いたい",
          genre: "漫才",
          style: "テンポが良い",
          popularity: "有名"
        }

        openai_service = instance_double(OpenaiService)
        allow(OpenaiService).to receive(:new).and_return(openai_service)
        expect(openai_service).to receive(:generate).with(recommendation_query).and_return({
          success: false,
          response: nil,
          error: "AIにエラーが生じました"
        })

        post recommendations_path, params: recommendation_query
      end

      it "こだわらないを選択した場合も推薦条件が正しく渡される" do
        recommendation_query = {
          mood: "こだわらない",
          genre: "こだわらない",
          style: "こだわらない",
          popularity: "こだわらない"
        }

        openai_service = instance_double(OpenaiService)
        allow(OpenaiService).to receive(:new).and_return(openai_service)
        expect(openai_service).to receive(:generate).with(recommendation_query).and_return({
          success: false,
          response: nil,
          error: "AIにエラーが生じました"
        })

        post recommendations_path, params: recommendation_query
      end
    end

    context "条件が未選択の場合" do
      it "気分が未選択の場合はエラーが表示される" do
        recommendation_query = {
          genre: "漫才",
          style: "テンポが良い",
          popularity: "有名"
        }

        expect(OpenaiService).not_to receive(:new)
        post recommendations_path, params: recommendation_query
        expect(response.body).to include("すべての条件を選択してください")
      end

      it "ジャンルが未選択の場合はエラーが表示される" do
        recommendation_query = {
          mood: "思いっきり笑いたい",
          style: "テンポが良い",
          popularity: "有名"
        }

        expect(OpenaiService).not_to receive(:new)
        post recommendations_path, params: recommendation_query
        expect(response.body).to include("すべての条件を選択してください")
      end

      it "スタイルが未選択の場合はエラーが表示される" do
        recommendation_query = {
          mood: "思いっきり笑いたい",
          genre: "漫才",
          popularity: "有名"
        }

        expect(OpenaiService).not_to receive(:new)
        post recommendations_path, params: recommendation_query
        expect(response.body).to include("すべての条件を選択してください")
      end

      it "知名度が未選択の場合はエラーが表示される" do
        recommendation_query = {
          mood: "思いっきり笑いたい",
          genre: "漫才",
          style: "テンポが良い"
        }

        expect(OpenaiService).not_to receive(:new)
        post recommendations_path, params: recommendation_query
        expect(response.body).to include("すべての条件を選択してください")
      end

      it "すべての条件を選択していない場合はエラーが表示される" do
        recommendation_query = {}

        expect(OpenaiService).not_to receive(:new)
        post recommendations_path, params: recommendation_query
        expect(response.body).to include("すべての条件を選択してください")
      end
    end

    context "推薦結果の取得に成功した場合" do
      let(:recommendation_query) do
        {
          mood: "思いっきり笑いたい",
          genre: "漫才",
          style: "テンポが良い",
          popularity: "有名"
        }
      end

      let(:openai_response) do
        {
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
      end

      let(:youtube_response) do
        [
          {
            "name" => "千鳥",
            "reason" => "推薦理由1",
            "videos" => [
              {
                "title" => "千鳥の漫才",
                "url" => "https://www.youtube.com/watch?v=test123",
                "channel_title" => "テストチャンネル",
                "thumbnail_url" => "https://example.com/thumbnail.jpg"
              }
            ],
            "search_url" => "https://www.youtube.com/results?" + URI.encode_www_form(search_query: "千鳥 漫才"),
            "success" => true,
            "error" => nil
          },
          {
            "name" => "かまいたち",
            "reason" => "推薦理由2",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?" + URI.encode_www_form(search_query: "かまいたち 漫才"),
            "success" => true,
            "error" => nil
          },
          {
            "name" => "サンドウィッチマン",
            "reason" => "推薦理由3",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?" + URI.encode_www_form(search_query: "サンドウィッチマン 漫才"),
            "success" => false,
            "error" => "動画の取得に失敗しました"
          }
        ]
      end

      before do
        openai_service = instance_double(OpenaiService)
        allow(OpenaiService).to receive(:new).and_return(openai_service)
        allow(openai_service).to receive(:generate).and_return(openai_response)

        youtube_service = instance_double(YoutubeService)
        allow(YoutubeService).to receive(:new).and_return(youtube_service)
        allow(youtube_service).to receive(:search).and_return(youtube_response)
      end

      it "推薦された芸人3組の名前が表示される" do
        post recommendations_path, params: recommendation_query

        expect(response.body).to include("千鳥", "かまいたち", "サンドウィッチマン")
      end

      it "各芸人の推薦理由が表示される" do
        post recommendations_path, params: recommendation_query

        expect(response.body).to include("推薦理由1", "推薦理由2", "推薦理由3")
      end

      it "芸人のYouTube動画のリンクが表示される" do
        post recommendations_path, params: recommendation_query

        doc = Nokogiri::HTML(response.body)
        expect(doc.css('a[href="https://www.youtube.com/watch?v=test123"]')).not_to be_empty
      end

      it "芸人のYouTube動画が見つからなかった場合にフォールバックリンクが表示される" do
        post recommendations_path, params: recommendation_query

        search_url = "https://www.youtube.com/results?" + URI.encode_www_form(search_query: "かまいたち 漫才")
        doc = Nokogiri::HTML(response.body)
        link = doc.at_css("a[href='#{search_url}']")

        expect(link).not_to be_nil
        expect(link.text).to eq("YouTubeで動画を探す")
      end

      it "YouTube APIエラー時にエラーメッセージとフォールバックリンクが表示される" do
        post recommendations_path, params: recommendation_query

        search_url = "https://www.youtube.com/results?" + URI.encode_www_form(search_query: "サンドウィッチマン 漫才")
        doc = Nokogiri::HTML(response.body)
        link = doc.at_css("a[href='#{search_url}']")

        expect(link).not_to be_nil
        expect(link.text).to eq("YouTubeで動画を探す")
        expect(response.body).to include("動画の取得に失敗しました")
      end
    end

    context "OpenAI APIでエラーが発生した場合" do
      let(:recommendation_query) do
        {
            mood: "思いっきり笑いたい",
            genre: "漫才",
            style: "テンポが良い",
            popularity: "有名"
        }
      end

      let(:openai_response) do
        {
          success: false,
          response: nil,
          error: "AIにエラーが生じました"
        }
      end

      before do
        openai_service = instance_double(OpenaiService)
        allow(OpenaiService).to receive(:new).and_return(openai_service)
        allow(openai_service).to receive(:generate).and_return(openai_response)
      end

      it "OpenAI APIエラー時にエラーメッセージが表示される" do
        post recommendations_path, params: recommendation_query

        expect(response.body).to include("AIにエラーが生じました")
        expect(response.body).to include("この条件でおすすめを探す")
      end
    end
  end
end
