Rack::Attack.throttle("recommendations/ip", limit: 5, period: 1.day) do |req|
    if req.path.match?(/\A\/recommendations(\.[^\/]+)?\/?\z/) && req.post?
        req.ip
    end
end
