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
  end
end
