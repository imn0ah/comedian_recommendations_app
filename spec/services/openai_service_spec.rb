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
  end
end
