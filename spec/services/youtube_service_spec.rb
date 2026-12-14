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
        it "YouTube APIの検索結果が0件の場合は空の動画配列と検索結果URLを返すこと" do
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return('{"items":[]}')

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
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
                    "videos" => [],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => false,
                    "error" => "動画の取得に失敗しました"
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => false,
                    "error" => "動画の取得に失敗しました"
                }
            ])
        end

        it "芸人名と選択したジャンルを検索条件として渡せること" do
            allow(response).to receive(:body).and_return('{"items":[]}')

            expect(Net::HTTP).to receive(:get_response).with(satisfy { |uri|
                query_params =URI.decode_www_form(uri.query).to_h
                query_params["q"] == "千鳥 漫才"
            }).and_return(response)

            expect(Net::HTTP).to receive(:get_response).with(satisfy { |uri|
                query_params = URI.decode_www_form(uri.query).to_h
                query_params["q"] == "かまいたち 漫才"
            }).and_return(response)

            service.search(recommendations:, genre:)
        end

        it "ジャンルがこだわらないの場合は芸人名とネタを検索条件として渡せること" do
            allow(response).to receive(:body).and_return('{"items":[]}')

            expect(Net::HTTP).to receive(:get_response).with(satisfy { |uri|
                query_params = URI.decode_www_form(uri.query).to_h
                query_params["q"] == "千鳥 ネタ"
            }).and_return(response)

            expect(Net::HTTP).to receive(:get_response).with(satisfy { |uri|
                query_params = URI.decode_www_form(uri.query).to_h
                query_params["q"] == "かまいたち ネタ"
            }).and_return(response)

            service.search(recommendations:, genre: "こだわらない")
        end

        it "動画タイトル・動画URL・チャンネル情報・サムネイルURLが取得できること" do
            response_data = {
                "items" => [
                    {
                        "id" => {
                            videoId: "test_video_1"
                        },
                        "snippet" => {
                            title: "千鳥の漫才",
                            channelTitle: "test_channel_title",
                            "thumbnails" => {
                                "medium" => {
                                    url: "https://i.ytimg.com/vi/test_video_1/mqdefault.jpg"
                                }
                            }
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_2"
                        },
                        "snippet" => {
                            title: "かまいたちの漫才",
                            channelTitle: "test_channel_title_2",
                            "thumbnails" => {
                                "medium" => {
                                    url: "https://i.ytimg.com/vi/test_video_2/mqdefault.jpg"
                                }
                            }
                        }
                    }

                ]
            }
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return(response_data.to_json)

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_1",
                            "title" => "千鳥の漫才",
                            "channel_title" => "test_channel_title",
                            "thumbnail_url" => "https://i.ytimg.com/vi/test_video_1/mqdefault.jpg"
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_2",
                            "title" => "かまいたちの漫才",
                            "channel_title" => "test_channel_title_2",
                            "thumbnail_url" => "https://i.ytimg.com/vi/test_video_2/mqdefault.jpg"

                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                }
            ])
        end

        it "芸人名が含まれない動画の除外" do
            response_data = {
                "items" => [
                    {
                        "id" => {
                            videoId: "test_video_1"
                        },
                        "snippet" => {
                            title: "千鳥の漫才",
                            channelTitle: "test_channel_title"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_2"
                        },
                        "snippet" => {
                            title: "かまいたちの漫才",
                            channelTitle: "test_channel_title_2"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_3"
                        },
                        "snippet" => {
                            title: "ナイツの漫才",
                            channelTitle: "test_channel_title_3"
                        }
                    }

                ]
            }
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return(response_data.to_json)

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_1",
                            "title" => "千鳥の漫才",
                            "channel_title" => "test_channel_title",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_2",
                            "title" => "かまいたちの漫才",
                            "channel_title" => "test_channel_title_2",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                }
            ])
        end

        it "睡眠用・作業用・BGMを含む動画を除外できること" do
            response_data = {
                "items" => [
                    {
                        "id" => {
                            videoId: "test_video_1"
                        },
                        "snippet" => {
                            title: "千鳥の漫才",
                            channelTitle: "test_channel_title"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_2"
                        },
                        "snippet" => {
                            title: "かまいたちの漫才",
                            channelTitle: "test_channel_title_2"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_3"
                        },
                        "snippet" => {
                            title: "千鳥の漫才睡眠用",
                            channelTitle: "test_channel_title_3"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_4"
                        },
                        "snippet" => {
                            title: "千鳥の漫才作業用",
                            channelTitle: "test_channel_title_4"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_5"
                        },
                        "snippet" => {
                            title: "千鳥の漫才BGM",
                            channelTitle: "test_channel_title_5"
                        }
                    }
                ]
            }
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return(response_data.to_json)

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_1",
                            "title" => "千鳥の漫才",
                            "channel_title" => "test_channel_title",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_2",
                            "title" => "かまいたちの漫才",
                            "channel_title" => "test_channel_title_2",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                }
            ])
        end

        it "選択したジャンルを含む動画の優先" do
            response_data = {
                "items" => [
                    {
                        "id" => {
                            videoId: "test_video_1"
                        },
                        "snippet" => {
                            title: "千鳥のコント",
                            channelTitle: "test_channel_title"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_2"
                        },
                        "snippet" => {
                            title: "千鳥の漫才",
                            channelTitle: "test_channel_title_2"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_3"
                        },
                        "snippet" => {
                            title: "かまいたちのコント",
                            channelTitle: "test_channel_title_3"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_4"
                        },
                        "snippet" => {
                            title: "かまいたちの漫才",
                            channelTitle: "test_channel_title_4"
                        }
                    }

                ]
            }
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return(response_data.to_json)

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_2",
                            "title" => "千鳥の漫才",
                            "channel_title" => "test_channel_title_2",
                            "thumbnail_url" => nil
                        },
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_1",
                            "title" => "千鳥のコント",
                            "channel_title" => "test_channel_title",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_4",
                            "title" => "かまいたちの漫才",
                            "channel_title" => "test_channel_title_4",
                            "thumbnail_url" => nil
                        },
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_3",
                            "title" => "かまいたちのコント",
                            "channel_title" => "test_channel_title_3",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                }
            ])
        end

        it "ジャンルをこだわらない場合は選定後の動画の取得順を維持できること" do
            response_data = {
                "items" => [
                    {
                        "id" => {
                            videoId: "test_video_1"
                        },
                        "snippet" => {
                            title: "千鳥のコント",
                            channelTitle: "test_channel_title"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_2"
                        },
                        "snippet" => {
                            title: "千鳥の漫才",
                            channelTitle: "test_channel_title_2"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_5"
                        },
                        "snippet" => {
                            title: "千鳥のこだわらないネタ",
                            channelTitle: "test_channel_title_5"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_3"
                        },
                        "snippet" => {
                            title: "かまいたちのコント",
                            channelTitle: "test_channel_title_3"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_4"
                        },
                        "snippet" => {
                            title: "かまいたちの漫才",
                            channelTitle: "test_channel_title_4"
                        }
                    }
                ]
            }
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return(response_data.to_json)

            expect(service.search(
                recommendations: recommendations,
                genre: "こだわらない"
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_1",
                            "title" => "千鳥のコント",
                            "channel_title" => "test_channel_title",
                            "thumbnail_url" => nil
                        },
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_2",
                            "title" => "千鳥の漫才",
                            "channel_title" => "test_channel_title_2",
                            "thumbnail_url" => nil
                        },
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_5",
                            "title" => "千鳥のこだわらないネタ",
                            "channel_title" => "test_channel_title_5",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E3%83%8D%E3%82%BF",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_3",
                            "title" => "かまいたちのコント",
                            "channel_title" => "test_channel_title_3",
                            "thumbnail_url" => nil
                        },
                        {
                            "url" => "https://www.youtube.com/watch?v=test_video_4",
                            "title" => "かまいたちの漫才",
                            "channel_title" => "test_channel_title_4",
                            "thumbnail_url" => nil
                        }
                    ],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E3%83%8D%E3%82%BF",
                    "success" => true,
                    "error" => nil
                }
            ])
        end

        it "取得した動画が全て除外された場合のフォールバック" do
            response_data = {
                "items" => [
                    {
                        "id" => {
                            videoId: "test_video_1"
                        },
                        "snippet" => {
                            title: "ナイツの漫才",
                            channelTitle: "test_channel_title"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_2"
                        },
                        "snippet" => {
                            title: "千鳥の漫才 睡眠用",
                            channelTitle: "test_channel_title_2"
                        }
                    },
                    {
                        "id" => {
                            videoId: "test_video_3"
                        },
                        "snippet" => {
                            title: "かまいたちの漫才 BGM",
                            channelTitle: "test_channel_title_3"
                        }
                    }
                ]
            }
            allow(Net::HTTP).to receive(:get_response).and_return(response)
            allow(response).to receive(:body).and_return(response_data.to_json)

            expect(service.search(
                recommendations: recommendations,
                genre: genre
            )).to eq([
                {
                    "name" => "千鳥",
                    "reason" => "推薦理由1",
                    "videos" => [],
                    "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                },
                {
                    "name" => "かまいたち",
                    "reason" => "推薦理由2",
                    "videos" => [],
                    "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
                    "success" => true,
                    "error" => nil
                }
            ])
        end

        it "接続タイムアウトが発生した場合にエラー情報を返すこと" do
        allow(Net::HTTP).to receive(:get_response).and_raise(Net::OpenTimeout)

        expect(service.search(
            recommendations: recommendations,
            genre: genre
        )).to eq([
            {
            "name" => "千鳥",
            "reason" => "推薦理由1",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            },
            {
            "name" => "かまいたち",
            "reason" => "推薦理由2",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            }
        ])
        end

        it "読み取りタイムアウトが発生した場合にエラー情報を返すこと" do
        allow(Net::HTTP).to receive(:get_response).and_raise(Net::ReadTimeout)

        expect(service.search(
            recommendations: recommendations,
            genre: genre
        )).to eq([
            {
            "name" => "千鳥",
            "reason" => "推薦理由1",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            },
            {
            "name" => "かまいたち",
            "reason" => "推薦理由2",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            }
        ])
        end

        it "不正なJSONが返された場合にエラー情報を返すこと" do
        allow(Net::HTTP).to receive(:get_response).and_return(response)
        allow(response).to receive(:body).and_return("invalid json")

        expect(service.search(
            recommendations: recommendations,
            genre: genre
        )).to eq([
            {
            "name" => "千鳥",
            "reason" => "推薦理由1",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            },
            {
            "name" => "かまいたち",
            "reason" => "推薦理由2",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            }
        ])
        end

        it "一部の芸人で例外が発生しても他の芸人の処理を継続できること" do
        allow(Net::HTTP).to receive(:get_response) do |uri|
            query = URI.decode_www_form(uri.query).to_h["q"]

            if query == "千鳥 漫才"
            raise Net::OpenTimeout
            else
            response
            end
        end

        allow(response).to receive(:body).and_return({ "items" => [] }.to_json)

        expect(service.search(
            recommendations: recommendations,
            genre: genre
        )).to eq([
            {
            "name" => "千鳥",
            "reason" => "推薦理由1",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E5%8D%83%E9%B3%A5+%E6%BC%AB%E6%89%8D",
            "success" => false,
            "error" => "動画の取得に失敗しました"
            },
            {
            "name" => "かまいたち",
            "reason" => "推薦理由2",
            "videos" => [],
            "search_url" => "https://www.youtube.com/results?search_query=%E3%81%8B%E3%81%BE%E3%81%84%E3%81%9F%E3%81%A1+%E6%BC%AB%E6%89%8D",
            "success" => true,
            "error" => nil
            }
        ])
        end
    end
end
