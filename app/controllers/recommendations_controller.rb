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

    response = service.generate(
      mood: params[:mood],
      genre: params[:genre],
      style: params[:style],
      popularity: params[:popularity]
    )

    if response[:success]
      @recommendations = response[:response]
    else
      @error = response[:error]
      render :new
    end
  end
end
