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
                return nil
            end
            JSON.parse(output_text)

    rescue OpenAI::Errors::APIError => e
                Rails.logger.error("OpenAI APIエラー: #{e.class}")
                nil
    rescue JSON::ParserError => e
                Rails.logger.error("JSONの変換エラー: #{e.class}")
                nil
    end
end
