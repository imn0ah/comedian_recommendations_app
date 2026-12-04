require "rails_helper"

RSpec.describe OpenaiService do
    let(:service) { OpenaiService.new }
    let(:response) { double("OpenAI Response", output_text: response_data.to_json) }
    let(:responses) { double("Responses") }
    let(:client) { double("OpenAI Client", responses: responses) }
    let(:response_data) do
            {
                "recommendations" => [
                    { "name" => "千鳥", "reason" => "推薦理由１" },
                    { "name" => "博多華丸・大吉", "reason" => "推薦理由２" },
                    { "name" => "野生爆弾", "reason" => "推薦理由3" }
                ]
            }
    end
    let(:conditions) do
        {
            mood: "思いっきり笑いたい",
            genre: "漫才",
            style: "共感できる",
            popularity: "有名"
        }
    end

  before do
    allow(OpenAI::Client).to receive(:new).and_return(client)
  end

  describe "#generate" do
    it "OpenAI APIから取得した情報をhash型で入手すること" do
      allow(responses).to receive(:create).and_return(response)

      expect(service.generate(**conditions)).to eq({
        success: true,
        response: response_data,
        error: nil
      })
    end

    it "リクエストの値を正常に渡せる" do
        expect(responses).to receive(:create).with(
            hash_including(
                input: include(
                    "気分：#{conditions[:mood]}",
                    "ジャンル：#{conditions[:genre]}",
                    "スタイル：#{conditions[:style]}",
                    "知名度：#{conditions[:popularity]}"
                )
            )
        ).and_return(response)

        service.generate(**conditions)
    end

    it "APIエラーが発生した場合にエラー情報を含むHashを返すこと" do
      error = OpenAI::Errors::APIError.new(
        url: "https://api.openai.com/v1/responses",
        message: "APIエラーが発生しました"
        )

      allow(responses).to receive(:create).and_raise(error)

      expect(service.generate(**conditions)).to eq({
        success: false,
        response: nil,
        error: "AIにエラーが生じました"
      })
    end

    it "推薦結果が３組ではない場合にエラー情報を返すこと" do
        invalid_response_data = response_data["recommendations"]
        invalid_response_data.pop

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "推薦結果のnameが空の場合にエラー情報を返すこと" do
        recommendations = response_data["recommendations"]
        recommendation = recommendations[0]
        recommendation["name"] = ""


        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "推薦結果のreasonが空の場合にエラー情報を返すこと" do
        recommendations = response_data["recommendations"]
        recommendation = recommendations[0]
        recommendation["reason"] = ""

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "推薦結果のnameがString型ではない場合にエラー情報を返すこと" do
        recommendations = response_data["recommendations"]
        recommendation = recommendations[0]
        recommendation["name"] = 123


        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "推薦結果のreasonがString型ではない場合にエラー情報を返すこと" do
        recommendations = response_data["recommendations"]
        recommendation = recommendations[0]
        recommendation["reason"] = 123

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "推薦結果全体がHash型ではない場合にエラーを返すこと" do
        allow(response).to receive(:output_text).and_return(response_data["recommendations"].to_json)

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "recommendationsがArray型ではない場合にエラー情報を返すこと" do
        response_data["recommendations"] = "推薦理由"

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "配列内の要素がHash型ではない場合にエラー情報を返すこと" do
        recommendations = response_data["recommendations"]
        recommendations[0] = "芸人１"

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "output_textが空の場合にエラー情報を返す" do
        allow(response).to receive(:output_text).and_return("")

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "おすすめの取得に失敗しました"
        })
    end

    it "不正なJSONが返された場合にエラーを返す" do
        allow(response).to receive(:output_text).and_return("こんにちは")

        allow(responses).to receive(:create).and_return(response)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "芸人情報の取得に失敗しました"
        })
    end

    it "APIへの接続に失敗した場合エラ情報を返すこと" do
        error = OpenAI::Errors::APIConnectionError.new(
            url: "https://api.openai.com/v1/responses",
            message: "AIにエラーが生じました"
        )

        allow(responses).to receive(:create).and_raise(error)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "AIにエラーが生じました"
        })
    end

    it "APIのタイムアウトが発生した場合にエラー情報を返すこと" do
        error = OpenAI::Errors::APITimeoutError.new(
            url: "https://api.openai.com/v1/responses",
            message: "AIにエラーが生じました"
        )

        allow(responses).to receive(:create).and_raise(error)
        expect(service.generate(**conditions)).to eq({
            success: false,
            response: nil,
            error: "AIにエラーが生じました"
        })
    end
  end
end
