class RecommendationsController < ApplicationController
  def new
  end

  def create
    service = OpenaiService.new
    @recommendations = service.generate(
      mood: params[:mood],
      genre: params[:genre],
      style: params[:style],
      popularity: params[:popularity]
    )
  end
end
