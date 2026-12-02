class OpenaiService
    def initialize
        @client = OpenAI::Client.new
    end

    def generate(mood:, genre:, style:, popularity:)
            response = @client.responses.create(
            model: "gpt-4.1-mini",
            input: <<~PROMPT,
                あなたはテレビ局でバラエティ番組を担当するプロデューサー兼ディレクターです。
                以下の条件に当てはまる芸人（ピン芸人コンビ問わない、実在する芸人のみを推薦の対象とし、架空の芸人は推薦しない）を
                ３組推薦し、各芸人毎におすすめ理由も教えて。
                芸人の検索条件は以下の内容
                気分：#{mood} ジャンル：#{genre} スタイル：#{style} 知名度：#{popularity}
            PROMPT

                text: {
                    format: {
                        type: "json_schema",
                        name: "comedian_information",
                        strict: true,
                        schema: { type: "object",
                            properties: {
                                recommendations: {
                                    type: "array",
                                    minItems: 3,
                                    maxItems: 3,
                                    items: { type: "object",
                                        properties: {
                                            name: { type: "string" },
                                            reason: { type: "string" }
                                        },
                                        required: [ "name", "reason" ],
                                        additionalProperties: false
                                    }
                                }
                            },
                            required: [ "recommendations" ],
                            additionalProperties: false
                        }
                    }
                }
            )
            output_text = response.output_text
            if output_text.blank?
                Rails.logger.error("テキストの取得に失敗")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            parsed_response = JSON.parse(output_text)
            if !parsed_response.is_a?(Hash)
                Rails.logger.error("推薦結果がHash形式ではありません")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            recommendations = parsed_response["recommendations"]
            if !recommendations.is_a?(Array)
                Rails.logger.error("recommendationsがArray形式ではありません")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            if recommendations.size != 3
                Rails.logger.error("recommendations配列の要素数が３ではありません")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            result = recommendations.all? do |recommendation|
                recommendation.is_a?(Hash)
            end

            if !result
                Rails.logger.error("recommendationの各要素がHashではありません")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            valid_names = recommendations.all? do |recommendation|
                recommendation["name"].is_a?(String) && recommendation["name"].present?
            end

            if !valid_names
                Rails.logger.error("recommendationのnameが正常ではありません")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            valid_reasons = recommendations.all? do |recommendation|
                recommendation["reason"].is_a?(String) && recommendation["reason"].present?
            end

            if !valid_reasons
                Rails.logger.error("recommendationのreasonが正常ではありません")
                return {
                    success: false,
                    response: nil,
                    error: "おすすめの取得に失敗しました"
                }
            end

            {
                success: true,
                response: parsed_response,
                error: nil
            }

    rescue OpenAI::Errors::APIError => e
                Rails.logger.error("OpenAI APIエラー: #{e.class}")
                {
                    success: false,
                    response: nil,
                    error: "AIにエラーが生じました"
                }

    rescue JSON::ParserError => e
                Rails.logger.error("JSONの変換エラー: #{e.class}")
                {
                    success: false,
                    response: nil,
                    error: "芸人情報の取得に失敗しました"
                }
    end
end
