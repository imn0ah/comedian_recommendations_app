class RecommendationsController < ApplicationController
  def new
  end

  def create
    if params[:mood].blank? || params[:genre].blank? || params[:style].blank? || params[:popularity].blank?
      @error = "すべての条件を選択してください"
      return render :new
    end

    service = OpenaiService.new

    response = service.generate(
      mood: params[:mood],
      genre: params[:genre],
      style: params[:style],
      popularity: params[:popularity]
    )

    if response[:success]
      @recommendations = response[:response]
      youtube_service = YoutubeService.new
      videos_result = youtube_service.search(
        recommendations: @recommendations["recommendations"],
        genre: params[:genre]
      )
      @recommendations["recommendations"] = videos_result
    else
      @error = response[:error]
      render :new
    end
  end
end
