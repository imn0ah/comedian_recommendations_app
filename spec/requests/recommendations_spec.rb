require 'rails_helper'

RSpec.describe "Recommendations", type: :request do
  describe "GET /recommendations/new" do
    it "returns http success" do
      get new_recommendation_path
      expect(response).to have_http_status(:success)
    end
  end
end
