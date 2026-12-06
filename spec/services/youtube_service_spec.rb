require "rails_helper"

RSpec.describe YoutubeService do
    let(:service) { YoutubeService.new }
    let(:recommendations) do
        [
            { "name" => "千鳥", "reason" => "推薦理由1" },
            { "name" => "かまいたち", "reason" => "推薦理由2" }
        ]
    end
    let(:genre) { "漫才" }

    let(:response) do
        Net::HTTPOK.new("1.1", "200", "OK")
    end

    describe "search" do
        it "Youtube APIから動画の検索結果取得できること" do
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return('{"items":[]}')

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => []
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => []
                }
            ])
        end

        it "YouTube APIからエラーが返された場合は芸人名と推薦理由を維持し、動画情報を空の配列で返すこと" do
           error_response = Net::HTTPForbidden.new("1.1", "403", "Forbidden")
           allow(Net::HTTP).to receive(:get_response).and_return(error_response)
           expect(service.search(
            recommendations: recommendations,
            genre: genre)).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => []

                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => []

                }
            ])
        end
    end
end
