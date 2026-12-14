require "net/http"
require "json"

class YoutubeService
  def search(recommendations:, genre:)
    uri = URI("https://www.googleapis.com/youtube/v3/search")

    recommendations.map do |recommendation|
      search_query = if genre == "こだわらない"
        recommendation["name"] + " " + "ネタ"
      else
        recommendation["name"] + " " + genre
      end
      search_url = "https://www.youtube.com/results?" + URI.encode_www_form(search_query: search_query)
      uri.query = URI.encode_www_form(
        part: "snippet",
        q: search_query,
        type: "video",
        maxResults: 5,
        key: ENV["YOUTUBE_API_KEY"]
      )

      begin
        response = Net::HTTP.get_response(uri)

        if response.is_a?(Net::HTTPSuccess)
          parsed_response = JSON.parse(response.body)
          videos = parsed_response["items"]

          priority_videos = []
          other_videos = []

          videos.each do |video|
            video_id = video["id"]["videoId"]
            video_title = video["snippet"]["title"]
            next unless video_title.include?(recommendation["name"])
            next if video_title.include?("睡眠用") || video_title.include?("作業用") || video_title.include?("BGM")
            video_channel = video["snippet"]["channelTitle"]
            video_url = "https://www.youtube.com/watch?v=" + video_id
            video_thumbnail_url = video.dig("snippet", "thumbnails", "medium", "url")
            if genre != "こだわらない" && video_title.include?(genre)
              priority_videos << {
                "title" => video_title,
                "url" => video_url,
                "channel_title" => video_channel,
                "thumbnail_url" => video_thumbnail_url
              }
            else
              other_videos << {
                "title" => video_title,
                "url" => video_url,
                "channel_title" => video_channel,
                "thumbnail_url" => video_thumbnail_url
              }
            end
          end

          sorted_videos = priority_videos + other_videos

          recommendation.merge("videos" => sorted_videos, "search_url" => search_url, "success" => true, "error" => nil)
        else
          recommendation.merge("videos" => [], "search_url" => search_url, "success" => false, "error" => "動画の取得に失敗しました")
        end
      rescue Net::OpenTimeout, Net::ReadTimeout, JSON::ParserError
        recommendation.merge("videos"  => [], "search_url" => search_url, "success" => false, "error" => "動画の取得に失敗しました")
      end
    end
  end
end
