Rack::Attack.throttle("recommendations/ip", limit: 5, period: 1.day) do |req|
    if req.path.match?(/\A\/recommendations(\.[^\/]+)?\/?\z/) && req.post?
        req.ip
    end
end

Rack::Attack.throttled_responder = lambda do |env|
    file_path = Rails.root.join("public", "429.html")
    content= File.read(file_path)
    [
      429,
      { "content-type" => "text/html; charset=utf-8" },
      [ content ]
    ]
end
